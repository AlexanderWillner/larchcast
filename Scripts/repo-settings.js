#!/usr/bin/env node
// Verifies or applies the repository's open-governance settings through the GitHub API.
// Desired state lives in .github/repository-settings.json and .github/labels.json.
// Never run --apply without access to the intended repository; --verify only reads.
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";

const root = resolve(import.meta.dirname, "..");
const manifest = JSON.parse(readFileSync(join(root, ".github", "repository-settings.json"), "utf8"));
const labels = JSON.parse(readFileSync(join(root, ".github", "labels.json"), "utf8"));

const args = process.argv.slice(2);
const action = args[0] && !args[0].startsWith("--") ? args[0] : "verify";
const repoIndex = args.indexOf("--repo");
const repo = repoIndex >= 0 ? args[repoIndex + 1] : process.env.GITHUB_REPOSITORY || "AlexanderWillner/larchcast";
if (!["verify", "apply"].includes(action)) {
  console.error("usage: Scripts/repo-settings.js verify|apply [--repo owner/name]");
  process.exit(2);
}
if (!/^[^/]+\/[^/]+$/.test(repo)) {
  console.error(`✗ invalid repository "${repo}" (want owner/name)`);
  process.exit(2);
}
const [owner, name] = repo.split("/");

function gh(apiArgs, input) {
  const options = { encoding: "utf8" };
  if (input !== undefined) options.input = typeof input === "string" ? input : JSON.stringify(input);
  return execFileSync("gh", ["api", ...apiArgs], options);
}

function readJson(apiArgs) {
  return JSON.parse(gh(apiArgs));
}

let failures = 0;
function check(ok, label, detail) {
  console.log(`${ok ? "✓" : "✗"} ${label}${detail ? ` (${detail})` : ""}`);
  if (!ok) failures += 1;
}

function normalized(value) {
  return value === undefined || value === null ? "" : String(value).trim();
}

function verify() {
  const repoData = readJson([`repos/${repo}`]);
  console.log(`Repository ${repo}`);
  for (const [key, expected] of Object.entries(manifest.repository)) {
    const actual = repoData[key];
    check(actual === expected, `setting ${key}`, `expected ${JSON.stringify(expected)}, got ${JSON.stringify(actual)}`);
  }

  const protection = manifest.branch_protection;
  console.log(`Branch protection ${protection.branch}`);
  let current;
  try {
    current = readJson([`repos/${repo}/branches/${protection.branch}/protection`]);
  } catch (error) {
    check(false, "branch protection is enabled", error.status ? `status ${error.status}` : "unreadable");
  }
  if (current) {
    check(Boolean(current.enforce_admins?.enabled) === protection.enforce_admins, "enforce_admins");
    if (protection.required_status_checks === null) {
      console.log("· required_status_checks: not enforced yet (CI part adds checks)");
    } else {
      check(current.required_status_checks != null, "required_status_checks configured");
    }
    const expectedReviews = protection.required_pull_request_reviews;
    const actualReviews = current.required_pull_request_reviews;
    if (expectedReviews === null) {
      check(actualReviews == null, "required_pull_request_reviews disabled");
    } else if (actualReviews == null) {
      check(false, "required_pull_request_reviews enabled");
    } else {
      for (const key of ["dismiss_stale_reviews", "require_code_owner_reviews", "required_approving_review_count", "require_last_push_approval"]) {
        if (key in expectedReviews) {
          check(actualReviews[key] === expectedReviews[key], `pull request review ${key}`, `expected ${JSON.stringify(expectedReviews[key])}, got ${JSON.stringify(actualReviews[key])}`);
        }
      }
    }
    check((current.restrictions ?? null) === protection.restrictions, "restrictions");
    for (const key of ["required_linear_history", "allow_force_pushes", "allow_deletions", "block_creations", "required_conversation_resolution", "lock_branch", "allow_fork_syncing"]) {
      if (key in protection) {
        const actual = Boolean(current[key]?.enabled);
        check(actual === protection[key], `branch ${key}`, `expected ${JSON.stringify(protection[key])}, got ${JSON.stringify(actual)}`);
      }
    }
  }

  console.log("Labels");
  let currentLabels;
  try {
    currentLabels = readJson([`repos/${repo}/labels?per_page=100`]);
  } catch (error) {
    check(false, "labels readable", error.status ? `status ${error.status}` : "unreadable");
    currentLabels = [];
  }
  const byName = new Map(currentLabels.map((label) => [label.name, label]));
  for (const expected of labels) {
    const actual = byName.get(expected.name);
    if (!actual) {
      check(false, `label ${expected.name}`, "missing");
      continue;
    }
    const colorOk = normalized(actual.color).toLowerCase() === expected.color.toLowerCase();
    const descriptionOk = normalized(actual.description) === normalized(expected.description);
    check(colorOk && descriptionOk, `label ${expected.name}`, colorOk ? (descriptionOk ? "" : "description differs") : "color differs");
  }

  console.log("Discussions");
  try {
    const query = "query($owner:String!,$name:String!){repository(owner:$owner,name:$name){discussionCategories(first:50){nodes{name slug}}}}";
    const data = readJson(["graphql", "-f", `query=${query}`, "-f", `owner=${owner}`, "-f", `name=${name}`]);
    const nodes = data.data?.repository?.discussionCategories?.nodes ?? [];
    const slugs = new Set(nodes.map((node) => node.slug));
    const names = new Set(nodes.map((node) => node.name));
    for (const category of manifest.discussion_categories) {
      check(slugs.has(category.slug) && names.has(category.name), `discussion category ${category.name}`, category.slug);
    }
  } catch (error) {
    check(false, "discussion categories readable", error.status ? `status ${error.status}` : "unreadable");
  }

  if (failures > 0) {
    console.error(`✗ ${failures} repository setting(s) do not match .github/repository-settings.json`);
    process.exit(1);
  }
  console.log("✓ repository settings match the open-governance manifest");
}

function apply() {
  console.log(`Applying repository settings to ${repo}`);
  gh(["-X", "PATCH", `repos/${repo}`, "--input", "-"], manifest.repository);
  console.log("✓ repository settings patched");

  const { branch, ...protection } = manifest.branch_protection;
  gh(["-X", "PUT", `repos/${repo}/branches/${branch}/protection`, "--input", "-"], protection);
  console.log(`✓ branch protection updated for ${branch}`);

  const currentLabels = readJson([`repos/${repo}/labels?per_page=100`]);
  const byName = new Map(currentLabels.map((label) => [label.name, label]));
  for (const label of labels) {
    const payload = { color: label.color, description: label.description };
    if (byName.has(label.name)) {
      gh(["-X", "PATCH", `repos/${repo}/labels/${encodeURIComponent(label.name)}`, "--input", "-"], payload);
    } else {
      gh(["-X", "POST", `repos/${repo}/labels`, "--input", "-"], { name: label.name, ...payload });
    }
  }
  console.log(`✓ ${labels.length} labels applied`);

  const categoryList = manifest.discussion_categories.map((category) => `${category.name} (${category.slug})`).join(", ");
  console.log(`· discussion categories must be created in the repository UI if missing: ${categoryList}`);
  console.log("Run verify afterwards to check the repository, protection, labels and categories.");
}

if (action === "apply") apply();
else verify();
