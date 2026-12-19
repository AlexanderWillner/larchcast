#!/usr/bin/env node
// Creates or lists the work-queue issues from .github/issue-seeds/*.md.
// Default is a dry run; pass --apply --repo owner/name to call gh issue create.
import { execFileSync } from "node:child_process";
import { readFileSync, readdirSync, writeFileSync, mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";

const root = resolve(import.meta.dirname, "..");
const seedsDir = join(root, ".github", "issue-seeds");
const args = process.argv.slice(2);
const apply = args.includes("--apply");
const repoIndex = args.indexOf("--repo");
const repo = repoIndex >= 0 ? args[repoIndex + 1] : process.env.GITHUB_REPOSITORY;
if (apply && !repo) {
  console.error("✗ --apply needs --repo owner/name (or GITHUB_REPOSITORY)");
  process.exit(2);
}

function fail(message) {
  console.error(`✗ ${message}`);
  process.exitCode = 1;
}

function parseSeed(file) {
  const raw = readFileSync(file, "utf8");
  if (!raw.startsWith("---\n")) throw new Error("missing front matter");
  const end = raw.indexOf("\n---\n", 4);
  if (end < 0) throw new Error("unterminated front matter");
  const front = raw.slice(4, end);
  const body = raw.slice(end + 5).trim();
  let title;
  let labels;
  for (const line of front.split("\n")) {
    if (line.startsWith("title:")) {
      let value = line.slice("title:".length).trim();
      if (value.startsWith('"') && value.endsWith('"')) value = JSON.parse(value);
      title = value;
    } else if (line.startsWith("labels:")) {
      labels = JSON.parse(line.slice("labels:".length).trim());
    }
  }
  if (!title) throw new Error("missing title");
  if (!Array.isArray(labels) || labels.length === 0) throw new Error("missing labels");
  if (!body) throw new Error("missing body");
  return { title, labels, body };
}

const labels = JSON.parse(readFileSync(join(root, ".github", "labels.json"), "utf8"));
const known = new Set(labels.map((label) => label.name));
const files = readdirSync(seedsDir).filter((name) => name.endsWith(".md") && name !== "README.md").sort();
if (files.length === 0) fail("no issue seeds found");

const seeds = [];
const titles = new Set();
for (const name of files) {
  try {
    const seed = parseSeed(join(seedsDir, name));
    for (const label of seed.labels) {
      if (!known.has(label)) fail(`${name}: unknown label "${label}"`);
    }
    if (titles.has(seed.title)) fail(`${name}: duplicate title "${seed.title}"`);
    titles.add(seed.title);
    seeds.push({ name, ...seed });
  } catch (error) {
    fail(`${name}: ${error.message}`);
  }
}

if (process.exitCode) {
  console.error("✗ issue seeds are invalid; nothing created");
  process.exit(1);
}

if (!apply) {
  console.log(`✓ ${seeds.length} issue seeds valid (dry run; pass --apply --repo owner/name to create)`);
  for (const seed of seeds) {
    console.log(`  - ${seed.title} [${seed.labels.join(", ")}] (${seed.name})`);
  }
  process.exit(0);
}

const existing = new Set(
  execFileSync("gh", ["issue", "list", "--repo", repo, "--state", "all", "--limit", "500", "--json", "title", "--jq", ".[].title"], {
    encoding: "utf8",
  })
    .split("\n")
    .map((line) => line.trim())
    .filter(Boolean),
);

const scratch = mkdtempSync(join(tmpdir(), "larchcast-issue-seeds-"));
let created = 0;
let skipped = 0;
try {
  for (const seed of seeds) {
    if (existing.has(seed.title)) {
      console.log(`= skip existing: ${seed.title}`);
      skipped += 1;
      continue;
    }
    const bodyFile = join(scratch, `${seed.name}.body.md`);
    writeFileSync(bodyFile, `${seed.body}\n`);
    const createArgs = ["issue", "create", "--repo", repo, "--title", seed.title, "--body-file", bodyFile];
    for (const label of seed.labels) createArgs.push("--label", label);
    try {
      const url = execFileSync("gh", createArgs, { encoding: "utf8" }).trim();
      console.log(`+ created ${seed.title} -> ${url}`);
      created += 1;
    } catch (error) {
      fail(`could not create "${seed.title}": ${error.stderr?.toString().trim() || error.message}`);
    }
  }
} finally {
  rmSync(scratch, { recursive: true, force: true });
}
console.log(`seeded: ${created} created, ${skipped} skipped, ${seeds.length} total`);
