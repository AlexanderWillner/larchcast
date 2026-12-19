#!/usr/bin/env node
// Local gate for open contribution governance, docs, templates, labels, CODEOWNERS and issue seeds.
import { existsSync, readFileSync, readdirSync, statSync } from "node:fs";
import { dirname, join, resolve } from "node:path";

const root = resolve(import.meta.dirname, "..");
let failures = 0;

function pass(label, detail = "") {
  console.log(`✓ ${label}${detail ? ` (${detail})` : ""}`);
}
function fail(label, detail = "") {
  console.error(`✗ ${label}${detail ? ` (${detail})` : ""}`);
  failures += 1;
}
function check(ok, label, detail = "") {
  if (ok) pass(label, detail);
  else fail(label, detail);
}
function text(path) {
  return readFileSync(join(root, path), "utf8");
}
function has(path, pattern, label) {
  const value = text(path);
  check(pattern.test(value), `${path}: ${label}`);
}
function lacks(path, pattern, label) {
  const value = text(path);
  check(!pattern.test(value), `${path}: ${label}`);
}

const requiredFiles = [
  "CONTRIBUTING.md",
  "CODE_OF_CONDUCT.md",
  "SECURITY.md",
  "SUPPORT.md",
  "MAINTAINERS.md",
  "PRIVACY.md",
  "AGENTS.md",
  "docs/INSTALL.md",
  "docs/MIGRATION.md",
  "docs/COMPATIBILITY.md",
  "docs/GOVERNANCE.md",
  "docs/release.md",
  "docs/PROVENANCE.md",
  "docs/README.md",
  ".github/PULL_REQUEST_TEMPLATE.md",
  ".github/CODEOWNERS",
  ".github/labels.json",
  ".github/repository-settings.json",
  ".github/ISSUE_TEMPLATE/config.yml",
  ".github/ISSUE_TEMPLATE/bug_report.yml",
  ".github/ISSUE_TEMPLATE/feature_request.yml",
  ".github/ISSUE_TEMPLATE/compatibility_report.yml",
  ".github/DISCUSSION_TEMPLATE/issue-triage.yml",
  ".github/DISCUSSION_TEMPLATE/feature-requests-ideas.yml",
  ".github/issue-seeds/README.md",
  "Scripts/check-governance.js",
  "Scripts/repo-settings.js",
  "Scripts/seed-issues.js",
  "Scripts/test-fork-pr.sh",
];
for (const file of requiredFiles) {
  check(existsSync(join(root, file)) && statSync(join(root, file)).size > 0, `required file ${file}`);
}

for (const file of [".github/ISSUE_TEMPLATE/issue.yml", ".github/DISCUSSION_TEMPLATE/vouch-request.yml", ".github/workflows/coauthors.yml"]) {
  check(!existsSync(join(root, file)), `removed upstream gate file ${file}`);
}

const workflowDir = join(root, ".github", "workflows");
const workflowFiles = readdirSync(workflowDir).filter((name) => /\.ya?ml$/.test(name));
for (const name of workflowFiles) {
  const body = readFileSync(join(workflowDir, name), "utf8");
  const forbidden = [
    [/actions\/stale/, "stale bot"],
    [/auto[-_ ]?close/i, "auto-close"],
    [/closeIssue|closePullRequest/i, "auto-closing PR or issue"],
    [/tinycast:ai-coauthors|AI tool as a co-author/i, "AI co-author ban"],
    [/only maintainers open issues/i, "maintainer-only issue gate"],
  ];
  for (const [pattern, label] of forbidden) {
    check(!pattern.test(body), `workflow ${name}: no ${label}`);
  }
}

has("CONTRIBUTING.md", /Developer Certificate of Origin/, "DCO");
has("CONTRIBUTING.md", /Signed-off-by/, "sign-off trailer");
has("CONTRIBUTING.md", /AGPL-3\.0-or-later/, "inbound AGPL-3.0-or-later");
has("CONTRIBUTING.md", /AI help|AI usage/i, "AI help disclosure");
has("CONTRIBUTING.md", /no vouch/i, "no vouch rule");
has("CONTRIBUTING.md", /approved-issue gate/i, "no pre-approved issue rule");
has("CONTRIBUTING.md", /auto-close/i, "no auto-close rule");
has("CONTRIBUTING.md", /Co-authored-by/, "AI co-authors allowed");
has("CONTRIBUTING.md", /definition of done/i, "tests requirement");
lacks("CONTRIBUTING.md", /Only maintainers open issues|Vouch Request|approved issue this PR/i, "no upstream gate text");

has("CODE_OF_CONDUCT.md", /Contributor Covenant/, "Contributor Covenant");
has("CODE_OF_CONDUCT.md", /version 2\.1/i, "version 2.1");
has("CODE_OF_CONDUCT.md", /info@netcee\.de/, "enforcement contact");

has("SECURITY.md", /Report a vulnerability/i, "private reporting");
has("SECURITY.md", /Supported versions/i, "supported versions");
has("SUPPORT.md", /Discussions/, "Discussions support");
has("SUPPORT.md", /issues\/new\/choose/, "open issue link");
has("SUPPORT.md", /SECURITY\.md/, "security pointer");
has("SUPPORT.md", /no paid support/i, "no paid support");

const maintainers = text("MAINTAINERS.md");
const handles = [...new Set((maintainers.match(/(^|[^A-Za-z0-9._%+-])@[A-Za-z0-9][A-Za-z0-9-]*/g) ?? []).map((match) => `@${match.split("@")[1]}`))];
check(handles.length >= 2, "MAINTAINERS.md lists at least two maintainers", handles.join(", "));

has("PRIVACY.md", /no\s+telemetry/i, "no telemetry");
has("PRIVACY.md", /local-first/i, "local-first");
has("PRIVACY.md", /MET Norway/, "weather disclosure");
has("PRIVACY.md", /Keychain/, "Keychain storage");
has("PRIVACY.md", /## Your choices and deletion/i, "deletion section");

const prTemplate = text(".github/PULL_REQUEST_TEMPLATE.md");
check(/Signed-off-by/.test(prTemplate), "PR template: DCO sign-off");
check(/AI usage/.test(prTemplate), "PR template: AI usage disclosure");
check(/Co-authored-by/.test(prTemplate), "PR template: AI co-authors allowed");
check(/without an issue|Optional/i.test(prTemplate), "PR template: issue optional");
check(!/approved issue this PR closes/i.test(prTemplate), "PR template: no approved-issue gate");

const issueConfig = text(".github/ISSUE_TEMPLATE/config.yml");
check(/blank_issues_enabled:\s*true/.test(issueConfig), "issue config: blank issues enabled");
check(!/Only maintainers open issues/i.test(issueConfig), "issue config: no maintainer-only gate");
for (const form of ["bug_report.yml", "feature_request.yml", "compatibility_report.yml"]) {
  const body = text(`.github/ISSUE_TEMPLATE/${form}`);
  check(/^name:/m.test(body) && /^description:/m.test(body) && /^labels:/m.test(body) && /^body:/m.test(body), `${form}: valid issue form shape`);
  check(!/Only maintainers open issues/i.test(body), `${form}: no maintainer-only gate`);
  check(!/approved issue/i.test(body), `${form}: no approved-issue gate`);
}
for (const template of ["issue-triage.yml", "feature-requests-ideas.yml"]) {
  const body = text(`.github/DISCUSSION_TEMPLATE/${template}`);
  check(/^body:/m.test(body), `${template}: discussion template shape`);
  check(!/vouch-request|Vouch Request/i.test(body), `${template}: no vouch gate`);
  check(/CONTRIBUTING\.md#ai-help/.test(body), `${template}: AI help link`);
}

const labels = JSON.parse(text(".github/labels.json"));
check(Array.isArray(labels) && labels.length > 0, "labels.json is a non-empty array");
const labelNames = new Set(labels.map((label) => label.name));
check(labelNames.size === labels.length, "labels.json has unique names");
for (const required of ["bug", "enhancement", "documentation", "governance", "runtime", "workflows", "release", "migration", "compatibility", "ported", "needs-triage"]) {
  check(labelNames.has(required), `label exists: ${required}`);
}
for (const label of labels) {
  check(/^[0-9a-fA-F]{6}$/.test(label.color ?? "") && (label.description ?? "").length > 0, `label ${label.name}: color and description`);
}

const codeowners = text(".github/CODEOWNERS");
const ownerLines = codeowners.split("\n").map((line) => line.trim()).filter((line) => line && !line.startsWith("#"));
function ownersFor(pattern) {
  const line = ownerLines.find((entry) => entry.split(/\s+/)[0] === pattern);
  return line ? line.split(/\s+/).slice(1) : [];
}
function requireOwners(pattern, label) {
  const owners = ownersFor(pattern);
  check(owners.length >= 2 && owners.every((owner) => owner.startsWith("@")), `CODEOWNERS: ${label}`, owners.join(" "));
  return owners;
}
const allOwners = new Set();
requireOwners("*", "default owners");
for (const [pattern, label] of [
  ["/Scripts/raycast-runtime/", "runtime"],
  ["/Larchcast/Features/Extensions/", "extension host"],
  ["/.github/workflows/", "workflows"],
  ["/.github/workflows/release.yml", "release workflow"],
  ["/Scripts/package-release.sh", "release tooling"],
  ["/Larchcast/Migrations/", "migrations"],
]) {
  for (const owner of requireOwners(pattern, label)) allOwners.add(owner.replace(/^@/, ""));
}
for (const owner of allOwners) {
  check(handles.includes(`@${owner}`), `CODEOWNERS owner ${owner} is listed in MAINTAINERS.md`);
}

const settings = JSON.parse(text(".github/repository-settings.json"));
const repo = settings.repository;
for (const [key, expected] of [
  ["default_branch", "main"],
  ["has_issues", true],
  ["has_discussions", true],
  ["allow_forking", true],
  ["allow_squash_merge", true],
  ["allow_merge_commit", false],
  ["allow_rebase_merge", false],
  ["delete_branch_on_merge", true],
  ["web_commit_signoff_required", true],
]) {
  check(repo[key] === expected, `repository setting ${key}`, JSON.stringify(repo[key]));
}
const protection = settings.branch_protection;
check(protection.branch === "main", "branch protection targets main");
check(protection.required_pull_request_reviews?.required_approving_review_count >= 1, "branch protection requires a PR review");
check(protection.required_pull_request_reviews?.require_code_owner_reviews === true, "branch protection requires code-owner review");
check(protection.required_linear_history === true, "branch protection keeps main linear");
check(protection.allow_force_pushes === false && protection.allow_deletions === false, "branch protection forbids force push and deletion");
for (const flag of ["auto_close_issues", "auto_close_pull_requests", "ai_coauthor_ban", "vouch_required", "approved_issue_required"]) {
  check(settings.automation[flag] === false, `automation ${flag} is false`);
}
const categories = new Set((settings.discussion_categories ?? []).map((category) => category.slug));
for (const slug of ["feature-requests-ideas", "issue-triage", "q-a"]) {
  check(categories.has(slug), `discussion category listed: ${slug}`);
}

const seedsDir = join(root, ".github", "issue-seeds");
const seedFiles = readdirSync(seedsDir).filter((name) => name.endsWith(".md") && name !== "README.md").sort();
check(seedFiles.length >= 15, "work-queue issue seeds present", `${seedFiles.length} files`);
const seedTitles = new Set();
const allSeedText = [];
for (const name of seedFiles) {
  const raw = readFileSync(join(seedsDir, name), "utf8");
  const match = raw.match(/^---\n([\s\S]*?)\n---\n([\s\S]+)$/);
  if (!match) {
    fail(`issue seed ${name}: front matter and body`);
    continue;
  }
  const front = match[1];
  const body = match[2];
  allSeedText.push(body);
  const titleMatch = front.match(/^title:\s*(.+)$/m);
  const labelsMatch = front.match(/^labels:\s*(\[.*\])$/m);
  let title;
  let seedLabels = [];
  try {
    title = titleMatch ? JSON.parse(titleMatch[1]) : null;
    seedLabels = labelsMatch ? JSON.parse(labelsMatch[1]) : [];
  } catch (error) {
    fail(`issue seed ${name}: ${error.message}`);
    continue;
  }
  check(Boolean(title) && !seedTitles.has(title), `issue seed ${name}: unique title`);
  if (title) seedTitles.add(title);
  check(seedLabels.length > 0 && seedLabels.every((label) => labelNames.has(label)), `issue seed ${name}: known labels`, seedLabels.join(", "));
  check(body.trim().length > 0, `issue seed ${name}: body`);
}
const seedsText = allSeedText.join("\n") + "\n" + text(".github/issue-seeds/README.md");
for (const [pattern, label] of [
  [/mSarheed\/pipcast\/pull\/53/, "PR #53 source"],
  [/mSarheed\/pipcast\/pull\/58/, "PR #58 source"],
  [new RegExp(["abue", "ammar"].join("-") + "/tinycast/issues/1592"), "issue #1592 source"],
  [/feat\/alfred-import/, "captain branch feat/alfred-import"],
  [/feat\/voice-to-ai/, "captain branch feat/voice-to-ai"],
  [/feat\/palette-number-slots/, "Pipcast branch feat/palette-number-slots"],
  [/feat\/tinycast-switch/, "Pipcast branch feat/tinycast-switch"],
  [/fix-homebrew-depends-on-macos/, "captain branch fix-homebrew-depends-on-macos"],
  [/docs\/agents-contributing/, "Pipcast branch docs/agents-contributing"],
]) {
  check(pattern.test(seedsText), `issue seeds cover ${label}`);
}
has(".github/issue-seeds/README.md", /#55/, "seed README names issue #55");
has(".github/issue-seeds/README.md", /#53/, "seed README names PR #53");
has(".github/issue-seeds/README.md", /#58/, "seed README names PR #58");

has("docs/INSTALL.md", /macOS 26/, "install requirements");
has("docs/INSTALL.md", /Homebrew/, "Homebrew install path");
has("docs/INSTALL.md", /larchcast@beta/, "beta cask");
has("docs/INSTALL.md", /no in-app purchase/i, "no in-app purchase");
has("docs/INSTALL.md", /First launch/i, "first launch section");
has("docs/MIGRATION.md", new RegExp("Tinycast"), "Tinycast source");
has("docs/MIGRATION.md", /Raycast/, "Raycast source");
has("docs/MIGRATION.md", /Alfred/, "Alfred source");
has("docs/MIGRATION.md", /Pipcast/, "Pipcast source");
has("docs/MIGRATION.md", /not built/i, "automatic migration status is honest");
has("docs/MIGRATION.md", /Keychain/, "Keychain boundary");
has("docs/MIGRATION.md", /never deletes/i, "originals preserved");
has("docs/COMPATIBILITY.md", /32 \/ 37/, "baseline extensions");
has("docs/COMPATIBILITY.md", /114 \/ 147/, "baseline commands");
has("docs/COMPATIBILITY.md", /34 \/ 37/, "target extensions");
has("docs/COMPATIBILITY.md", /125 \/ 147/, "target commands");
has("docs/COMPATIBILITY.md", /Never publish a compatibility number that a run did not measure/i, "measurement rule");
has("docs/COMPATIBILITY.md", /No compatibility matrix has been measured/i, "measurement status honest");
has("docs/GOVERNANCE.md", /no vouch/i, "open rules");
has("docs/GOVERNANCE.md", /auto-close/i, "no auto-close");
has("docs/GOVERNANCE.md", /AI co-author/i, "no AI co-author ban");
has("docs/GOVERNANCE.md", /repository-settings\.json/, "settings manifest");
has("docs/GOVERNANCE.md", /issue-seeds/, "work queue seeds");
has("docs/release.md", /GOVERNANCE\.md/, "governance review link");
has("docs/release.md", /MAINTAINERS\.md/, "maintainers link");
has("docs/PROVENANCE.md", /9b36e135d26c1a3c446012e0ca9d372408fa0c94/, "upstream commit");
has("docs/PROVENANCE.md", /AGPL-3\.0-or-later/, "license");
has("docs/PROVENANCE.md", /mSarheed\/pipcast\/pull\/53/, "PR #53 credit");
has("docs/PROVENANCE.md", /mSarheed\/pipcast\/pull\/58/, "PR #58 credit");
has("docs/PROVENANCE.md", /gricials112/, "upstream PR author credit");
has("docs/PROVENANCE.md", /feat\/alfred-import/, "captain branch provenance");

const linkFiles = [
  "README.md",
  "AGENTS.md",
  "CONTRIBUTING.md",
  "CODE_OF_CONDUCT.md",
  "SECURITY.md",
  "SUPPORT.md",
  "MAINTAINERS.md",
  "PRIVACY.md",
  "docs/README.md",
  "docs/INSTALL.md",
  "docs/MIGRATION.md",
  "docs/COMPATIBILITY.md",
  "docs/GOVERNANCE.md",
  "docs/PROVENANCE.md",
  "docs/release.md",
];
for (const file of linkFiles) {
  const body = text(file).replace(/```[\s\S]*?```/g, "");
  const links = [...body.matchAll(/\]\(([^)\s]+)(?:\s+"[^"]*")?\)/g)].map((match) => match[1]);
  for (let target of links) {
    target = target.replace(/^<|>$/g, "");
    if (/^[a-z]+:/i.test(target) || target.startsWith("#")) continue;
    const pathPart = target.split("#")[0];
    if (!pathPart) continue;
    const resolved = resolve(root, dirname(file), pathPart);
    check(existsSync(resolved), `link in ${file}: ${target}`);
  }
}

const gateScanFiles = [
  ".github/PULL_REQUEST_TEMPLATE.md",
  ".github/ISSUE_TEMPLATE/config.yml",
  ".github/ISSUE_TEMPLATE/bug_report.yml",
  ".github/ISSUE_TEMPLATE/feature_request.yml",
  ".github/ISSUE_TEMPLATE/compatibility_report.yml",
  ".github/DISCUSSION_TEMPLATE/issue-triage.yml",
  ".github/DISCUSSION_TEMPLATE/feature-requests-ideas.yml",
  "CONTRIBUTING.md",
  "CODE_OF_CONDUCT.md",
  "SUPPORT.md",
  "MAINTAINERS.md",
  "AGENTS.md",
  "docs/GOVERNANCE.md",
  "docs/release.md",
];
for (const file of gateScanFiles) {
  lacks(file, /Only maintainers open issues|Vouch Request|vouch-request|approved issue this PR closes/i, "no upstream contribution gate");
}

if (failures > 0) {
  console.error(`✗ ${failures} governance check(s) failed`);
  process.exit(1);
}
console.log("✓ governance check passed");
