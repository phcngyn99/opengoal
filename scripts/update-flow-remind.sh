#!/usr/bin/env bash
# update-flow-remind.sh — regenerate assets/flow-remind-SKILL.md from
# 04-flow-wiring.md: the steps table + the Goal survival rules section,
# wrapped in skill frontmatter with a fail-safe pointer. Idempotent:
# running it twice produces a byte-identical file.
set -euo pipefail
cd "$(dirname "$0")/.."

SRC="04-flow-wiring.md"
DST="assets/flow-remind-SKILL.md"

[[ -f "$SRC" ]] || { echo "missing $SRC" >&2; exit 1; }
mkdir -p assets

steps="$(sed -n '/^| Step |/,/^$/p' "$SRC" | sed '$d')"
survival="$(sed -n '/^## Goal survival rules/,/^## [^G]/p' "$SRC" | sed '$d')"

{
  cat <<'HEAD'
---
name: flow-remind
description: Use when the user asks for a workflow reminder, when a goal is active and the session appears to have drifted from the flow, or before resuming a paused goal. Restates the goal-wired flow compactly — the eight steps, their skills, and the survival rules.
metadata: {}
---

# flow-remind — the goal-wired flow, on one card

A reminder card. The docs (01-06) are the authority; this file is
regenerated from 04-flow-wiring.md by scripts/update-flow-remind.sh —
do not hand-edit.

## The eight steps

HEAD
  printf '%s\n' "$steps"
  cat <<'MID'

## Survival rules

MID
  printf '%s\n' "$survival"
  cat <<'TAIL'
## When a goal dies

A healthy goal only ends by fail-safe: six are documented in
02-mechanism.md — contradiction, stall, compaction, server restart,
50-round cap, and sibling server boots (the last pauses active goals even
though the shared service never restarted). Resume understood pauses and
report them.
TAIL
} > "$DST"

echo "regenerated: $DST ($(wc -c < "$DST") bytes)"
