#!/usr/bin/env node
// Runs pinned view commands in a disposable data folder with the bare vm harness.

import {
  existsSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  readdirSync,
  rmSync,
  writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "../..");
const harnessPath = join(root, "Scripts/raycast-runtime/test.mjs");
const harnessModule = await import(pathToFileURL(harnessPath).href);
const { bootConfig, createHarness, preferenceDefault } = harnessModule;

function parseArguments(argv) {
  const options = {
    corpus: join(root, "compat/corpus.json"),
    extensions: "",
    output: "",
    settle: "1500",
  };
  for (let index = 0; index < argv.length; index += 1) {
    const flag = argv[index];
    if (!flag.startsWith("--")) throw new Error(`Unexpected argument: ${flag}`);
    const key = flag.slice(2);
    if (!(key in options)) throw new Error(`Unknown option: ${flag}`);
    const value = argv[index + 1];
    if (value === undefined) throw new Error(`Missing value for ${flag}`);
    options[key] = value;
    index += 1;
  }
  if (!options.extensions) throw new Error("--extensions is required");
  if (!options.output) throw new Error("--output is required");
  const settle = Number.parseInt(options.settle, 10);
  if (!Number.isInteger(settle) || settle < 0) throw new Error("--settle must be a non-negative integer");
  return {
    corpus: resolve(options.corpus),
    extensions: resolve(options.extensions),
    output: resolve(options.output),
    settle,
  };
}

function fail(message) {
  process.stderr.write(`compat-run: ${message}\n`);
  process.exit(1);
}

function concise(message) {
  const first = String(message ?? "").split("\n")[0].trim();
  return first.length <= 240 ? first : `${first.slice(0, 237)}...`;
}

function classify(message) {
  const lower = String(message ?? "").toLowerCase();
  if (lower.includes("timed out") || lower.includes("timeout")) return "timeout";
  if (
    lower.includes("not supported") ||
    lower.includes("unsupported") ||
    lower.includes("no local equivalent") ||
    lower.includes("no async stub") ||
    lower.includes("no sync stub")
  ) {
    return "unsupported-api";
  }
  if (lower.includes("missing preferences")) return "missing-required-preferences";
  if (lower.includes("cannot find module") || lower.includes("cannot find package")) {
    return "missing-module";
  }
  if (
    lower.includes("syntaxerror") ||
    lower.includes("referenceerror") ||
    lower.includes("typeerror") ||
    lower.includes("rangeerror")
  ) {
    return "javascript-error";
  }
  return "render-error";
}

function manifestAt(directory) {
  return JSON.parse(readFileSync(join(directory, "package.json"), "utf8"));
}

function findExtension(rootDirectory, entry) {
  if (!existsSync(rootDirectory)) return null;
  const direct = join(rootDirectory, entry.name);
  if (existsSync(join(direct, "package.json"))) {
    const manifest = manifestAt(direct);
    if (manifest.name === entry.name) return { directory: direct, manifest };
  }
  for (const child of readdirSync(rootDirectory, { withFileTypes: true })) {
    if (!child.isDirectory() || child.name.startsWith(".")) continue;
    const directory = join(rootDirectory, child.name);
    const manifestFile = join(directory, "package.json");
    if (!existsSync(manifestFile)) continue;
    try {
      const manifest = manifestAt(directory);
      if (manifest.name === entry.name) return { directory, manifest };
    } catch {
      // An unreadable build directory is reported by the missing-extension path below.
    }
  }
  return null;
}

async function runCommand({ directory, manifest, entry, commandName, dataRoot, settle }) {
  const command = (manifest.commands ?? []).find((candidate) => candidate.name === commandName);
  if (!command) {
    return {
      name: commandName,
      status: "skipped",
      rendered: false,
      root: null,
      category: "missing-command",
      reason: `command ${commandName} is not declared in package.json`,
    };
  }
  if ((command.mode ?? "view") !== "view") {
    return {
      name: commandName,
      status: "skipped",
      rendered: false,
      root: null,
      category: "not-a-view-command",
      reason: `command ${commandName} has mode ${command.mode}, not view`,
    };
  }
  const file = join(directory, `${command.name}.js`);
  if (!existsSync(file)) {
    return {
      name: commandName,
      status: "skipped",
      rendered: false,
      root: null,
      category: "missing-bundle",
      reason: `built command file ${command.name}.js is missing`,
    };
  }

  const runRoot = mkdtempSync(join(dataRoot, "run-"));
  const home = join(runRoot, "home");
  const temp = join(runRoot, "tmp");
  const support = join(runRoot, "support");
  const cwd = join(runRoot, "cwd");
  mkdirSync(home, { recursive: true });
  mkdirSync(temp, { recursive: true });
  mkdirSync(support, { recursive: true });
  mkdirSync(cwd, { recursive: true });

  const preferences = Object.fromEntries(
    [...(manifest.preferences ?? []), ...(command.preferences ?? [])].map((pref) => [
      pref.name,
      preferenceDefault(pref),
    ]),
  );
  Object.assign(preferences, entry.preferences ?? {});

  const harness = createHarness();
  let crashed = null;
  const captureCrash = (error) => {
    crashed ??= error instanceof Error ? `${error.name}: ${error.message}` : String(error ?? "unknown error");
  };
  process.on("uncaughtException", captureCrash);
  process.on("unhandledRejection", captureCrash);
  try {
    const base = bootConfig();
    harness.boot({
      ...base,
      node: {
        ...base.node,
        env: { ...base.node.env, HOME: home, TMPDIR: temp },
        homedir: home,
        tmpdir: temp,
        cwd,
      },
      environment: {
        ...base.environment,
        extensionName: manifest.name,
        commandName: command.name,
        commandMode: "view",
        assetsPath: join(directory, "assets"),
        supportPath: support,
      },
      preferences,
      caches: {},
    });
    harness.start("s1", readFileSync(file, "utf8"), file, directory, "view", {});
    await new Promise((resolvePromise) => setTimeout(resolvePromise, settle));

    const failures = crashed ? [...harness.state.failures, crashed] : harness.state.failures;
    if (failures.length > 0) {
      const message = failures.at(-1);
      return {
        name: commandName,
        status: "failed",
        rendered: false,
        root: null,
        category: classify(message),
        reason: concise(message),
      };
    }
    const tree = harness.state.trees.at(-1);
    if (tree) {
      const screens = (tree.children ?? []).filter((child) => child.type === "__screen");
      const active = screens.find((screen) => screen.props?.active === true) ?? screens.at(-1);
      const rootType =
        active?.children?.find((child) => child.type !== "#text")?.type ?? active?.type ?? "empty";
      return {
        name: commandName,
        status: "rendered",
        rendered: true,
        root: rootType,
        category: null,
        reason: null,
      };
    }
    if (harness.state.finished) {
      return {
        name: commandName,
        status: "failed",
        rendered: false,
        root: null,
        category: "finished-without-render",
        reason: "view command finished without rendering a screen",
      };
    }
    return {
      name: commandName,
      status: "timed-out",
      rendered: false,
      root: null,
      category: "timeout",
      reason: `no render or failure within ${settle} ms`,
    };
  } catch (error) {
    return {
      name: commandName,
      status: "failed",
      rendered: false,
      root: null,
      category: classify(error?.message ?? String(error)),
      reason: concise(error?.message ?? String(error)),
    };
  } finally {
    process.off("uncaughtException", captureCrash);
    process.off("unhandledRejection", captureCrash);
    try {
      harness.stop("s1");
    } catch {
      // A crashed runtime may already be unable to settle; the command result is already known.
    }
  }
}

async function main() {
  const options = parseArguments(process.argv.slice(2));
  const corpus = JSON.parse(readFileSync(options.corpus, "utf8"));
  if (corpus.schemaVersion !== 1 || !Array.isArray(corpus.extensions)) {
    fail("corpus must be schemaVersion 1 with an extensions array");
  }

  let ownsData = false;
  let dataRoot = process.env.LARCHCAST_COMPAT_DATA;
  if (!dataRoot) {
    dataRoot = mkdtempSync(join(tmpdir(), "larchcast-compat-data-"));
    ownsData = true;
  }
  mkdirSync(dataRoot, { recursive: true });

  const extensionResults = [];
  const extensions = { total: corpus.extensions.length, open: 0, failed: 0, skipped: 0 };
  const viewCommands = { total: 0, rendered: 0, failed: 0, timedOut: 0, skipped: 0 };

  try {
    for (const entry of corpus.extensions) {
      const found = findExtension(options.extensions, entry);
      let commandResults;
      if (!found) {
        process.stderr.write(`compat-run: missing built extension ${entry.name}\n`);
        commandResults = entry.viewCommands.map((name) => ({
          name,
          status: "skipped",
          rendered: false,
          root: null,
          category: "missing-extension",
          reason: `no built extension named ${entry.name} in ${options.extensions}`,
        }));
      } else {
        commandResults = [];
        for (const commandName of entry.viewCommands) {
          const result = await runCommand({
            directory: found.directory,
            manifest: found.manifest,
            entry,
            commandName,
            dataRoot,
            settle: options.settle,
          });
          commandResults.push(result);
          process.stderr.write(
            `compat-run: ${entry.name}/${commandName}: ${result.rendered ? "render" : result.status}\n`,
          );
        }
      }

      let status = "failed";
      if (commandResults.some((command) => command.rendered)) status = "open";
      else if (commandResults.every((command) => command.status === "skipped")) status = "skipped";
      extensions[status] += 1;
      for (const command of commandResults) {
        viewCommands.total += 1;
        if (command.status === "rendered") viewCommands.rendered += 1;
        else if (command.status === "failed") viewCommands.failed += 1;
        else if (command.status === "timed-out") viewCommands.timedOut += 1;
        else if (command.status === "skipped") viewCommands.skipped += 1;
      }

      extensionResults.push({
        id: entry.id,
        name: entry.name,
        title: entry.title,
        repository: entry.repository,
        path: entry.path,
        commit: entry.commit,
        license: entry.license,
        status,
        viewCommands: commandResults,
      });
    }

    const results = {
      schemaVersion: 1,
      corpus: "compat/corpus.json",
      runtime: {
        application: "Larchcast",
        base: "Tinycast v0.22.0",
        raycastAPI: "2.0.3",
        harness: "Scripts/raycast-runtime/test.mjs",
        node: process.version,
        platform: `${process.platform}-${process.arch}`,
      },
      summary: { extensions, viewCommands },
      extensions: extensionResults,
    };
    mkdirSync(dirname(options.output), { recursive: true });
    writeFileSync(options.output, `${JSON.stringify(results, null, 2)}\n`);
    process.stderr.write(
      `compat-run: ${extensions.open}/${extensions.total} extensions, ${viewCommands.rendered}/${viewCommands.total} view commands rendered\n`,
    );
  } finally {
    if (ownsData) rmSync(dataRoot, { recursive: true, force: true });
  }
}

main().then(
  () => process.exit(0),
  (error) => fail(error.message),
);
