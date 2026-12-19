#!/bin/bash
# Simulates an unsolicited PR from a fork on a local bare remote: no issue link, no vouch, signed off.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d "${TMPDIR:-/tmp}/larchcast-fork-pr.XXXXXX")"
trap 'rm -rf "$work"' EXIT

git init --bare -q "$work/origin.git"
git -C "$ROOT" push -q "$work/origin.git" HEAD:refs/heads/main
git clone -q "$work/origin.git" "$work/upstream"
git clone -q "$work/origin.git" "$work/fork"

cd "$work/fork"
git checkout -q -b fork/unsolicited-docs
printf '# Fork PR smoke check\n\nAn unsolicited documentation contribution from an outside fork.\n' > docs/fork-pr-smoke.md
git add docs/fork-pr-smoke.md
env -u GIT_AUTHOR_NAME -u GIT_AUTHOR_EMAIL -u GIT_AUTHOR_DATE \
    -u GIT_COMMITTER_NAME -u GIT_COMMITTER_EMAIL -u GIT_COMMITTER_DATE \
    git -c user.name="Outside Contributor" -c user.email="outside@example.invalid" \
    commit -q -s -m "docs: add an outside contributor smoke note"
git push -q origin fork/unsolicited-docs

cd "$work/upstream"
git fetch -q origin fork/unsolicited-docs:fork/unsolicited-docs
git checkout -q fork/unsolicited-docs

echo "== unsolicited fork PR simulation =="
echo "author: $(git log -1 --format='%an <%ae>')"
echo "subject: $(git log -1 --format='%s')"
git log -1 --format='%B' | grep -q '^Signed-off-by: Outside Contributor <outside@example.invalid>$'
echo "DCO sign-off: present"
if git log -1 --format='%B' | grep -qiE 'closes #[0-9]+|approved issue'; then
    echo "unexpected issue reference in unsolicited PR" >&2
    exit 1
fi
echo "issue/approval link: none"
git diff --check main...fork/unsolicited-docs
echo "diff check: clean"
if grep -q 'approved issue this PR closes' .github/PULL_REQUEST_TEMPLATE.md; then
    echo "PR template still requires an approved issue" >&2
    exit 1
fi
echo "PR template: no approved-issue requirement"
node Scripts/check-governance.js
Scripts/check-branding.sh
echo "✓ unsolicited PR from a fork passes the local open-governance checks"
