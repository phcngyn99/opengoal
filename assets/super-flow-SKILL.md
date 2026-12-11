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

| Step | Skill | Rule that matters |
|---|---|---|
| 1 | `brainstorming` | Draw out what to build; agree the design |
| 2 | `using-git-worktrees` | Branch always from local `develop` |
| 3 | `writing-plans` | Design doc + plan committed on the feature branch; plan must match the confirmed understanding exactly |
| 4 | Goal wiring | `/memo` first, then arm the native goal with the FULL acceptance battery (≤4000 chars); never `clear` |
| 5 | `executing-plans` + `test-driven-development` | One task at a time, in-session by default; fork only for risky work |
| 6 | `requesting-code-review` + `receiving-code-review` | Dispatch with SHAs + requirements; verify before implementing; Critical blocks, Important fixed, Minors deferred |
| 7 | The `/goal` loop | The exit gate — the reviewer checks the FULL objective; the session cannot release itself |
| 8 | `finishing-a-development-branch` | Verify tests, merge, clean up |

## Goal survival rules (discovered 2026-12-10)

- Never run a second opencode server while any session goal is active —
  `opencode run --standalone` (the superpowers INSTALL.md troubleshooting
  command), any diagnostic boot — pauses that goal via the boot-mismatch
  fail-safe with a misleading "server restarted" reason (02-mechanism.md,
  fail-safe 6, proven causally).
- After any real server restart or goal pause, check the kv store and
  resume understood pauses; a resumed goal restarts its round counter.

## Goal housekeeping (at goal completion + merge)

- Move the completed `MEMORY.md` bullet to `.ignore/MEMORY-archive.md`
  (create as needed) — soft delete: on disk for the user, agent-denied by
  the read rule `{action:"read", resource:".ignore/*", effect:"deny"}`;
  `MEMORY.md` keeps only the current goal.
- Move the completed plan doc from `docs/plans/` to `.ignore/plans/` —
  plans are execution records whose value ends at the merge.
- The design doc stays in `docs/design/` as the permanent decision record
  (it functions as a per-feature ADR; date-stamped so it never masquerades
  as current truth).

## When a goal dies

A healthy goal only ends by fail-safe: six are documented in
02-mechanism.md — contradiction, stall, compaction, server restart,
50-round cap, and sibling server boots (the last pauses active goals even
though the shared service never restarted). Resume understood pauses and
report them.
