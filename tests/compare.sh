#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
node tests/oracle.mjs ./zig-out/bin/ui-styles
