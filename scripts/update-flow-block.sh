#!/usr/bin/env bash
# update-flow-block.sh — regenerate assets/flow-agents-block.md from
# 04-flow-wiring.md, wrapped in opengoal:flow markers. Idempotent: running
# it twice produces a byte-identical file.
set -euo pipefail
cd "$(dirname "$0")/.."

SRC="04-flow-wiring.md"
DST="assets/flow-agents-block.md"
BEGIN="<!-- opengoal:flow BEGIN -->"
END="<!-- opengoal:flow END -->"

[[ -f "$SRC" ]] || { echo "missing $SRC" >&2; exit 1; }
mkdir -p assets

{
  echo "$BEGIN"
  cat "$SRC"
  echo "$END"
} > "$DST"

echo "regenerated: $DST ($(wc -c < "$DST") bytes)"
