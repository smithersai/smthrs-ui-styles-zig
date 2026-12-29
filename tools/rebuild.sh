#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

if (( $# > 1 )) || [[ $# == 1 && $1 != --check ]]; then
  echo "usage: bash tools/rebuild.sh [--check]" >&2
  exit 2
fi

# Build a fresh tree so stale files in the checkout cannot mask removals.
# Leave the pinned references in place for the independent CLI comparison.
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
bash tests/fetch.sh
node tools/generate.mjs "$work"
zig fmt "$work/assets.zig" >/dev/null

if [[ ${1:-} == --check ]]; then
  diff -u src/assets.zig "$work/assets.zig"
  diff -qr src/assets "$work/assets"
  echo "PASS embedded assets match both pinned producers"
else
  mkdir -p src
  rm -rf -- src/assets
  mv "$work/assets" "$work/assets.zig" src/
fi
