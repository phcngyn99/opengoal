#!/usr/bin/env bash
# update-super-flow.sh — regenerate assets/super-flow-SKILL.md from
# 04-flow-wiring.md: the steps table, the Goal survival rules section, and
# the Goal housekeeping section, wrapped in skill frontmatter with a
# fail-safe pointer. Idempotent: running it twice produces a byte-identical
# file. Range ends are exact headings — if the 04 structure changes, the
# empty-extraction guard fails loudly instead of producing a truncated card.
set -euo pipefail
cd "$(dirname "$0")/.."

SRC="04-flow-wiring.md"
DST="assets/super-flow-SKILL.md"

[[ -f "$SRC" ]] || { echo "missing $SRC" >&2; exit 1; }
mkdir -p assets

steps="$(sed -n '/^| Step |/,/^$/p' "$SRC" | sed '$d')"
survival="$(sed -n '/^## Goal survival rules/,/^## Goal housekeeping/p' "$SRC" | sed '$d')"
housekeeping="$(sed -n '/^## Goal housekeeping/,/^## Reply style/p' "$SRC" | sed '$d')"

if [[ -z "$steps" || -z "$survival" || -z "$housekeeping" ]]; then
  echo "extraction empty — 04-flow-wiring.md structure changed?" >&2
  exit 1
fi

{
  cat <<'HEAD'
---
name: super-flow
description: Use when the user asks for a workflow reminder, when a goal is active and the session appears to have drifted from the flow, or before resuming a paused goal. Restates the goal-wired flow compactly — the eight steps, their skills, and the survival rules. Invocation binds the agent to the FULL flow.
metadata: {}
---

# super-flow — the goal-wired flow, on one card

A reminder card. The docs (01-06) are the authority; this file is
regenerated from 04-flow-wiring.md by scripts/update-super-flow.sh —
do not hand-edit.

## Invocation contract

When the user explicitly invokes this skill, the reminder is a commitment,
not a recap. The agent MUST:

1. State which of the eight steps the current work is at.
2. Execute the FULL flow from that point onward — no step skipped, merged,
   or improvised, regardless of how small the task appears.
3. If work is starting without an armed goal, wire it at step 4 (memo +
   arm with the full acceptance battery) before building anything.
4. Re-verify at every step boundary until the goal loop releases the
   session.

## The eight steps

HEAD
  printf '%s\n' "$steps"
  cat <<'MID'

MID
  printf '%s\n' "$survival"
  printf '\n%s\n' "$housekeeping"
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
