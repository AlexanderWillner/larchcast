#!/bin/bash
# Builds and measures the pinned corpus; writes results and the compatibility section.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$root"

check=0
if [[ "${1:-}" == "--check" ]]; then
  check=1
elif [[ $# -gt 0 ]]; then
  echo "usage: $0 [--check]" >&2
  exit 2
fi

corpus="${COMPAT_CORPUS:-compat/corpus.json}"
results="${COMPAT_RESULTS:-compat/results.json}"
docs="${COMPAT_DOCS:-docs/COMPATIBILITY.md}"
data_dir="$(mktemp -d "${TMPDIR:-/tmp}/larchcast-compat-data.XXXXXX")"
build_dir="${COMPAT_BUILD_DIR:-}"
cleanup_build=0
if [[ -z "$build_dir" ]]; then
  build_dir="$(mktemp -d "${TMPDIR:-/tmp}/larchcast-compat-build.XXXXXX")"
  cleanup_build=1
fi
mkdir -p "$data_dir" "$build_dir"
cleanup() {
  if [[ "${COMPAT_KEEP_TEMP:-0}" != "1" ]]; then
    rm -rf "$data_dir"
    if [[ "$cleanup_build" == "1" ]]; then
      rm -rf "$build_dir"
    fi
  fi
}
trap cleanup EXIT

jobs="${COMPAT_JOBS:-2}"
echo "compat: building pinned corpus into $build_dir" >&2
node Scripts/compat/build.mjs --corpus "$corpus" --out "$build_dir" \
  --work "$build_dir/.work" --jobs "$jobs"

settle_ms="${COMPAT_SETTLE_MS:-1500}"
raw="$data_dir/results.json"

echo "compat: running pinned commands with disposable data in $data_dir" >&2
env LARCHCAST_COMPAT_DATA="$data_dir" \
  node Scripts/compat/run.mjs --corpus "$corpus" --extensions "$build_dir" \
  --output "$raw" --settle "$settle_ms"

if [[ "$check" == "1" ]]; then
  node Scripts/compat/matrix.mjs --corpus "$corpus" --results "$results" \
    --output "$docs" --check-results "$raw" --check
else
  node Scripts/compat/matrix.mjs --corpus "$corpus" --results "$raw" --output "$docs"
  mkdir -p "$(dirname "$results")"
  cp "$raw" "$results.tmp"
  mv "$results.tmp" "$results"
fi
