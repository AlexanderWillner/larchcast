#!/usr/bin/env node
// Fetches, validates and builds pinned extension sources for the compatibility runner.

import { spawn, spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import { existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "../..");

function parseArguments(argv) {
  const options = { corpus: join(root, "compat/corpus.json"), out: "", work: "", repo: "", jobs: "2" };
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
  if (!options.out) throw new Error("--out is required");
  const jobs = Number.parseInt(options.jobs, 10);
  if (!Number.isInteger(jobs) || jobs < 1) throw new Error("--jobs must be a positive integer");
  return {
    corpus: resolve(options.corpus),
    out: resolve(options.out),
    work: resolve(options.work || join(options.out, ".work")),
    repo: options.repo ? resolve(options.repo) : "",
    jobs,
  };
}

function fail(message) {
  process.stderr.write(`compat-build: ${message}\n`);
  process.exit(1);
}

function run(command, args, cwd, extraEnv = {}) {
  const result = spawnSync(command, args, {
    cwd,
    stdio: ["ignore", "pipe", "pipe"],
    env: { ...process.env, CI: "1", NO_COLOR: "1", ...extraEnv },
    encoding: "utf8",
    maxBuffer: 64 * 1024 * 1024,
  });
  if (result.error) throw result.error;
  if (result.status !== 0) {
    const tail = `${result.stdout ?? ""}\n${result.stderr ?? ""}`
      .trim()
      .split("\n")
      .slice(-12)
      .join("\n");
    throw new Error(`${command} ${args.join(" ")} failed (${result.status})\n${tail}`);
  }
  return result.stdout ?? "";
}

function runAsync(command, args, cwd, extraEnv = {}) {
  return new Promise((resolvePromise, rejectPromise) => {
    const child = spawn(command, args, {
      cwd,
      stdio: ["ignore", "pipe", "pipe"],
      env: { ...process.env, CI: "1", NO_COLOR: "1", ...extraEnv },
    });
    let stdout = "";
    let stderr = "";
    child.stdout.on("data", (chunk) => {
      stdout += chunk;
    });
    child.stderr.on("data", (chunk) => {
      stderr += chunk;
    });
    child.on("error", rejectPromise);
    child.on("close", (status) => {
      if (status === 0) {
        resolvePromise(stdout);
        return;
      }
      const tail = `${stdout}\n${stderr}`
        .trim()
        .split("\n")
        .slice(-12)
        .join("\n");
      rejectPromise(new Error(`${command} ${args.join(" ")} failed (${status})\n${tail}`));
    });
  });
}

function slug(url) {
  return createHash("sha256").update(url).digest("hex").slice(0, 12);
}

function safeSegment(value, label) {
  if (!/^[A-Za-z0-9._-]+$/.test(value)) throw new Error(`${label} is not a safe path segment: ${value}`);
  return value;
}

function validateCorpus(corpus) {
  if (corpus.schemaVersion !== 1) throw new Error("corpus schemaVersion must be 1");
  if (!Array.isArray(corpus.extensions) || corpus.extensions.length === 0) {
    throw new Error("corpus.extensions must be a non-empty array");
  }
  const ids = new Set();
  for (const entry of corpus.extensions) {
    if (!/^[0-9a-f]{40}$/.test(entry.commit)) throw new Error(`${entry.id}: commit must be a 40-character SHA`);
    if (!entry.repository.startsWith("https://github.com/")) throw new Error(`${entry.id}: repository must be a GitHub URL`);
    if (entry.path.startsWith("/") || entry.path.split("/").includes("..")) {
      throw new Error(`${entry.id}: path must stay inside the repository`);
    }
    safeSegment(entry.name, "name");
    if (entry.license !== "MIT") throw new Error(`${entry.id}: license must be MIT`);
    if (!ids.add(entry.id)) throw new Error(`duplicate extension id: ${entry.id}`);
    if (!Array.isArray(entry.viewCommands) || entry.viewCommands.length === 0) {
      throw new Error(`${entry.id}: viewCommands must be a non-empty array`);
    }
    if (new Set(entry.viewCommands).size !== entry.viewCommands.length) {
      throw new Error(`${entry.id}: viewCommands contains duplicates`);
    }
  }
}

function checkoutRepository(repoUrl, commit, paths, work) {
  const destination = join(work, `source-${slug(repoUrl)}`);
  if (!existsSync(destination)) {
    mkdirSync(dirname(destination), { recursive: true });
    run("git", ["clone", "--filter=blob:none", "--no-checkout", repoUrl, destination], work);
  }
  const hasCommit = () => {
    const result = spawnSync(
      "git",
      ["-C", destination, "rev-parse", "--verify", "--quiet", `${commit}^{commit}`],
      { encoding: "utf8" },
    );
    return result.status === 0;
  };
  if (!hasCommit()) run("git", ["-C", destination, "fetch", "--depth", "1", "origin", commit], destination);
  if (!hasCommit()) throw new Error(`${repoUrl}: commit ${commit} is not available`);
  const actual = run("git", ["-C", destination, "rev-parse", "--verify", `${commit}^{commit}`]).trim();
  if (actual !== commit) throw new Error(`${repoUrl}: expected ${commit}, found ${actual}`);
  run("git", ["-C", destination, "sparse-checkout", "init", "--no-cone"], destination);
  const patterns = paths.map((path) => `/${path.replace(/^\/+|\/+$/g, "")}/\n`).join("");
  writeFileSync(join(destination, ".git/info/sparse-checkout"), patterns);
  run("git", ["-C", destination, "checkout", "--force", commit], destination);
  return destination;
}

function manifestAt(directory) {
  const file = join(directory, "package.json");
  if (!existsSync(file)) throw new Error(`missing package.json at ${directory}`);
  return JSON.parse(readFileSync(file, "utf8"));
}

function validateCommands(entry, directory) {
  const manifest = manifestAt(directory);
  if (manifest.name !== entry.name) {
    throw new Error(`${entry.id}: manifest name ${manifest.name} does not match corpus name ${entry.name}`);
  }
  if (manifest.license !== "MIT") {
    throw new Error(`${entry.id}: corpus expects MIT, manifest says ${manifest.license}`);
  }
  if (!Array.isArray(manifest.commands)) throw new Error(`${entry.id}: manifest has no commands`);
  const view = manifest.commands.filter((command) => (command.mode ?? "view") === "view").map((command) => command.name);
  if (JSON.stringify(entry.viewCommands) !== JSON.stringify(view)) {
    throw new Error(
      `${entry.id}: viewCommands do not match the pinned manifest\n  corpus: ${entry.viewCommands.join(", ")}\n  manifest: ${view.join(", ")}`,
    );
  }
  return manifest;
}

async function buildExtension(entry, source, out) {
  const sourceDir = join(source, entry.path);
  const manifest = validateCommands(entry, sourceDir);
  const markerFile = join(out, ".built", `${entry.name}.json`);
  const marker = { id: entry.id, commit: entry.commit, name: entry.name };
  if (existsSync(markerFile) && existsSync(join(out, entry.name, "package.json"))) {
    try {
      if (JSON.stringify(JSON.parse(readFileSync(markerFile, "utf8"))) === JSON.stringify(marker)) {
        return "cached";
      }
    } catch (error) {
      if (!(error instanceof SyntaxError)) throw error;
    }
  }

  if (existsSync(join(sourceDir, "swift")) || existsSync(join(sourceDir, "rust"))) {
    throw new Error(`${entry.id}: native helper directories are not supported by the default build; pick a pure JS/TS extension`);
  }
  let ray = join(sourceDir, "node_modules/.bin/ray");
  if (!existsSync(ray)) {
    await runAsync("npm", ["install", "--ignore-scripts", "--no-audit", "--no-fund"], sourceDir);
    ray = join(sourceDir, "node_modules/.bin/ray");
  }
  if (!existsSync(ray)) throw new Error(`${entry.id}: ray build tool is not installed`);
  const destination = join(out, entry.name);
  rmSync(destination, { recursive: true, force: true });
  mkdirSync(destination, { recursive: true });
  await runAsync(ray, ["build", "-e", "dist", "-o", destination], sourceDir);
  const built = manifestAt(destination);
  if (built.name !== manifest.name) throw new Error(`${entry.id}: built manifest has the wrong name`);
  mkdirSync(dirname(markerFile), { recursive: true });
  writeFileSync(markerFile, JSON.stringify(marker));
  return "built";
}

async function main() {
  const options = parseArguments(process.argv.slice(2));
  const corpus = JSON.parse(readFileSync(options.corpus, "utf8"));
  validateCorpus(corpus);
  mkdirSync(options.out, { recursive: true });
  mkdirSync(options.work, { recursive: true });

  const repositories = new Map();
  for (const entry of corpus.extensions) {
    const key = `${entry.repository}@${entry.commit}`;
    if (!repositories.has(key)) repositories.set(key, { repository: entry.repository, commit: entry.commit, entries: [], paths: [] });
    const group = repositories.get(key);
    group.entries.push(entry);
    group.paths.push(entry.path);
  }

  const sources = [];
  for (const group of repositories.values()) {
    let source;
    if (options.repo) {
      const head = run("git", ["-C", options.repo, "rev-parse", "HEAD"]).trim();
      if (head !== group.commit) {
        throw new Error(`--repo is at ${head}, corpus pins ${group.commit}`);
      }
      source = options.repo;
    } else {
      source = checkoutRepository(group.repository, group.commit, group.paths, options.work);
    }
    sources.push({ group, source });
  }

  const queue = [];
  for (const { group, source } of sources) {
    for (const entry of group.entries) queue.push({ entry, source });
  }

  let next = 0;
  let built = 0;
  let cached = 0;
  const failures = [];
  async function worker() {
    while (next < queue.length) {
      const index = next;
      next += 1;
      const { entry, source } = queue[index];
      try {
        const status = await buildExtension(entry, source, options.out);
        if (status === "cached") cached += 1;
        else built += 1;
        process.stderr.write(`compat-build: ${entry.name}: ${status}\n`);
      } catch (error) {
        failures.push({ name: entry.name, message: error.message });
        process.stderr.write(`compat-build: ${entry.name}: FAILED ${error.message}\n`);
      }
    }
  }
  await Promise.all(Array.from({ length: Math.min(options.jobs, queue.length) }, () => worker()));
  if (failures.length > 0) {
    fail(`${failures.length} extension build(s) failed: ${failures.map((item) => item.name).join(", ")}`);
  }
  process.stderr.write(`compat-build: ${built} built, ${cached} cached in ${options.out}\n`);
}

main().catch((error) => fail(error.message));
