#!/usr/bin/env node
// Writes or checks the measured compatibility section from validated results.

import { existsSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "../..");
const START_MARKER = "<!-- compat:measured:start -->";
const END_MARKER = "<!-- compat:measured:end -->";
const UPSTREAM_BASELINE = { extensions: 37, open: 32, viewCommands: 147, rendered: 114 };
const STATUSES = new Set(["rendered", "failed", "timed-out", "skipped"]);

function parseArguments(argv) {
  const options = {
    results: resolve(root, "compat/results.json"),
    corpus: resolve(root, "compat/corpus.json"),
    output: resolve(root, "docs/COMPATIBILITY.md"),
    check: false,
    checkResults: "",
  };
  for (let index = 0; index < argv.length; index += 1) {
    const flag = argv[index];
    if (flag === "--check") {
      options.check = true;
      continue;
    }
    if (!flag.startsWith("--")) throw new Error(`Unexpected argument: ${flag}`);
    const key = flag.slice(2);
    if (!["results", "corpus", "output", "check-results"].includes(key)) {
      throw new Error(`Unknown option: ${flag}`);
    }
    const value = argv[index + 1];
    if (value === undefined) throw new Error(`Missing value for ${flag}`);
    if (key === "check-results") options.checkResults = resolve(value);
    else options[key] = resolve(value);
    index += 1;
  }
  return options;
}

function fail(message) {
  process.stderr.write(`compat-matrix: ${message}\n`);
  process.exit(1);
}

function load(path, label) {
  if (!existsSync(path)) fail(`missing ${label}: ${path}`);
  return JSON.parse(readFileSync(path, "utf8"));
}

function validateCorpus(corpus) {
  if (corpus.schemaVersion !== 1 || !Array.isArray(corpus.extensions)) {
    fail("corpus must be schemaVersion 1 with an extensions array");
  }
  const ids = new Set();
  for (const entry of corpus.extensions) {
    if (!/^[0-9a-f]{40}$/.test(entry.commit)) fail(`${entry.id}: commit must be a 40-character SHA`);
    if (entry.license !== "MIT") fail(`${entry.id}: license must be MIT`);
    if (!Array.isArray(entry.viewCommands) || entry.viewCommands.length === 0) {
      fail(`${entry.id}: viewCommands must be a non-empty array`);
    }
    if (!ids.add(entry.id)) fail(`duplicate corpus id: ${entry.id}`);
  }
}

function validateIntegrity(corpus, results) {
  if (results.schemaVersion !== 1) fail("results schemaVersion must be 1");
  if (!Array.isArray(results.extensions)) fail("results.extensions must be an array");
  if (results.extensions.length !== corpus.extensions.length) {
    fail(`results has ${results.extensions.length} extensions, corpus pins ${corpus.extensions.length}`);
  }

  const extensions = { total: results.extensions.length, open: 0, failed: 0, skipped: 0 };
  const viewCommands = { total: 0, rendered: 0, failed: 0, timedOut: 0, skipped: 0 };

  for (let index = 0; index < corpus.extensions.length; index += 1) {
    const entry = corpus.extensions[index];
    const result = results.extensions[index];
    for (const key of ["id", "name", "title", "repository", "path", "commit", "license"]) {
      if (result[key] !== entry[key]) {
        fail(`${entry.id}: results ${key} ${JSON.stringify(result[key])} does not match corpus ${JSON.stringify(entry[key])}`);
      }
    }
    if (!Array.isArray(result.viewCommands)) fail(`${entry.name}: viewCommands must be an array`);
    const expectedNames = entry.viewCommands;
    const actualNames = result.viewCommands.map((command) => command.name);
    if (JSON.stringify(expectedNames) !== JSON.stringify(actualNames)) {
      fail(`${entry.id}: result commands ${actualNames.join(", ")} do not match corpus ${expectedNames.join(", ")}`);
    }

    for (const command of result.viewCommands) {
      if (!STATUSES.has(command.status)) fail(`${entry.name}/${command.name}: unknown status ${command.status}`);
      if (command.rendered !== (command.status === "rendered")) {
        fail(`${entry.name}/${command.name}: rendered flag disagrees with status`);
      }
      if (command.rendered && typeof command.root !== "string") {
        fail(`${entry.name}/${command.name}: rendered command has no root type`);
      }
      if (!command.rendered && !command.reason) {
        fail(`${entry.name}/${command.name}: missing reason for ${command.status}`);
      }
      if (!command.rendered && !command.category) {
        fail(`${entry.name}/${command.name}: missing category for ${command.status}`);
      }
      viewCommands.total += 1;
      if (command.status === "rendered") viewCommands.rendered += 1;
      else if (command.status === "failed") viewCommands.failed += 1;
      else if (command.status === "timed-out") viewCommands.timedOut += 1;
      else if (command.status === "skipped") viewCommands.skipped += 1;
    }

    const rendered = result.viewCommands.some((command) => command.rendered);
    const expectedStatus = rendered
      ? "open"
      : result.viewCommands.every((command) => command.status === "skipped")
        ? "skipped"
        : "failed";
    if (result.status !== expectedStatus) {
      fail(`${entry.name} status is ${result.status}, expected ${expectedStatus}`);
    }
    extensions[result.status] += 1;
  }

  const summary = results.summary || {};
  for (const key of Object.keys(extensions)) {
    if (summary.extensions?.[key] !== extensions[key]) {
      fail(`summary.extensions.${key} is ${summary.extensions?.[key]}, recomputed ${extensions[key]}`);
    }
  }
  for (const key of Object.keys(viewCommands)) {
    if (summary.viewCommands?.[key] !== viewCommands[key]) {
      fail(`summary.viewCommands.${key} is ${summary.viewCommands?.[key]}, recomputed ${viewCommands[key]}`);
    }
  }
  return { extensions, viewCommands };
}

function stableResults(results) {
  return JSON.stringify(
    results.extensions.map((entry) => ({
      id: entry.id,
      name: entry.name,
      title: entry.title,
      repository: entry.repository,
      path: entry.path,
      commit: entry.commit,
      license: entry.license,
      status: entry.status,
      viewCommands: entry.viewCommands.map((command) => ({
        name: command.name,
        status: command.status,
        rendered: command.rendered,
        root: command.root ?? null,
        category: command.category ?? null,
        reason: command.reason ?? null,
      })),
    })),
  );
}

function compareMeasured(current, recorded) {
  validateIntegrityFromShape(current);
  validateIntegrityFromShape(recorded);
  if (stableResults(current) !== stableResults(recorded)) {
    fail("measured results differ from compat/results.json");
  }
}

function validateIntegrityFromShape(results) {
  if (!Array.isArray(results.extensions)) fail("results.extensions must be an array");
}

function escapeCell(text) {
  return String(text ?? "").replaceAll("|", "\\|").replaceAll("\n", " ");
}

function conciseReason(command) {
  const category = command.category ? `\`${command.category}\` ` : "";
  return `${category}${command.reason ?? command.status}`;
}

function renderMeasured(corpus, results) {
  const { extensions, viewCommands } = validateIntegrity(corpus, results);
  const matchesUpstream =
    extensions.total === UPSTREAM_BASELINE.extensions &&
    extensions.open === UPSTREAM_BASELINE.open &&
    viewCommands.total === UPSTREAM_BASELINE.viewCommands &&
    viewCommands.rendered === UPSTREAM_BASELINE.rendered;

  const lines = [];
  lines.push(START_MARKER);
  lines.push(
    `**${extensions.open} of ${extensions.total} extensions are open and ${viewCommands.rendered} of ${viewCommands.total} view commands render.**`,
  );
  lines.push("");
  lines.push(
    `The pinned corpus in [\`compat/corpus.json\`](../compat/corpus.json) contains ${extensions.total} open-source Raycast extensions at exact commits in the MIT-licensed \`raycast/extensions\` repository. It measures view commands only: ${viewCommands.total} commands, of which ${viewCommands.rendered} rendered, ${viewCommands.failed} failed, ${viewCommands.timedOut} timed out and ${viewCommands.skipped} were skipped.`,
  );
  lines.push("");
  lines.push(
    `The upstream Tinycast v0.22.0 compatibility page recorded ${UPSTREAM_BASELINE.open} of ${UPSTREAM_BASELINE.extensions} extensions and ${UPSTREAM_BASELINE.rendered} of ${UPSTREAM_BASELINE.viewCommands} view commands for its unpublished development-Mac set.${matchesUpstream ? " This pinned corpus reproduces those totals." : ""} Every number here comes from \`compat/results.json\` for this run, never from that page. No-view, menu-bar and background commands are not measured, and a rendered first screen does not test actions, search input, sign-in flows or network services.`,
  );
  lines.push("");
  lines.push("## Measured extensions");
  lines.push("");
  lines.push("| Extension | Commit | View commands | Rendered | Result |");
  lines.push("| --------- | ------ | ------------- | -------- | ------ |");
  for (const entry of results.extensions) {
    const rendered = entry.viewCommands.filter((command) => command.rendered).length;
    const result =
      entry.status === "open"
        ? "open"
        : entry.viewCommands
            .filter((command) => !command.rendered)
            .map((command) => command.category ?? command.status)
            .filter((value, index, values) => values.indexOf(value) === index)
            .join(", ");
    lines.push(
      `| ${escapeCell(entry.title)} (\`${entry.name}\`) | \`${entry.commit.slice(0, 12)}\` | ${entry.viewCommands.length} | ${rendered} | ${escapeCell(result)} |`,
    );
  }
  lines.push("");
  lines.push("## Commands that did not render");
  lines.push("");
  const missing = results.extensions.flatMap((entry) =>
    entry.viewCommands
      .filter((command) => !command.rendered)
      .map((command) => ({ entry, command })),
  );
  if (missing.length === 0) {
    lines.push("None.");
  } else {
    lines.push("| Extension | Command | Status | Reason |");
    lines.push("| --------- | ------- | ------ | ------ |");
    for (const { entry, command } of missing) {
      lines.push(
        `| \`${entry.name}\` | \`${command.name}\` | ${command.status} | ${escapeCell(conciseReason(command))} |`,
      );
    }
  }
  lines.push(END_MARKER);
  return lines.join("\n");
}

function extractMeasured(doc) {
  const start = doc.indexOf(START_MARKER);
  if (start < 0) fail(`docs document is missing ${START_MARKER}`);
  const end = doc.indexOf(END_MARKER, start + START_MARKER.length);
  if (end < 0) fail(`docs document is missing ${END_MARKER}`);
  if (doc.indexOf(START_MARKER, start + START_MARKER.length) >= 0) fail(`docs document repeats ${START_MARKER}`);
  if (doc.indexOf(END_MARKER, end + END_MARKER.length) >= 0) fail(`docs document repeats ${END_MARKER}`);
  return { block: doc.slice(start, end + END_MARKER.length), start, end: end + END_MARKER.length };
}

function main() {
  const options = parseArguments(process.argv.slice(2));
  const corpus = load(options.corpus, "corpus");
  validateCorpus(corpus);
  const results = load(options.results, "results");
  const summary = validateIntegrity(corpus, results);
  if (options.checkResults) {
    const measured = load(options.checkResults, "measured results");
    validateIntegrity(corpus, measured);
    compareMeasured(measured, results);
    process.stderr.write("compat-matrix: measured results match compat/results.json\n");
  }
  const block = renderMeasured(corpus, results);
  if (!existsSync(options.output)) fail(`missing document: ${options.output}`);
  const doc = readFileSync(options.output, "utf8");
  const existing = extractMeasured(doc);
  if (options.check) {
    if (existing.block !== block) fail("docs compatibility section is stale; run ./Scripts/compat/run.sh");
    process.stderr.write(
      `compat-matrix: ${summary.extensions.open}/${summary.extensions.total} extensions, ${summary.viewCommands.rendered}/${summary.viewCommands.total} view commands\n`,
    );
    return;
  }
  const updated = `${doc.slice(0, existing.start)}${block}${doc.slice(existing.end)}`;
  if (updated !== doc) writeFileSync(options.output, updated);
  process.stderr.write(
    `compat-matrix: wrote ${options.output} (${summary.extensions.open}/${summary.extensions.total} extensions, ${summary.viewCommands.rendered}/${summary.viewCommands.total} view commands)\n`,
  );
}

main();
