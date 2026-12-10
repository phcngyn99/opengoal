<!-- opengoal:flow BEGIN -->
# 04 — The goal-wired superpowers workflow (deployed form)

**TL;DR —** Eight steps, one skill per step, the armed `/goal` loop as the
exit gate. Features branch from local `develop`, verify via two review
skills, and merge with `finishing-a-development-branch`. This is the
standing orders text as deployed in the global AGENTS.md (section 9.2),
formatted for reuse and regenerated into `assets/flow-agents-block.md` by
`scripts/update-flow-block.sh`.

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

This layers on top of the obra/superpowers plugin; the skills are untouched,
this file directs them.

## Step details

1. **`brainstorming`** — draw out what to build; agree the design.
2. **`using-git-worktrees`** — create the isolated worktree and feature
   branch. Branch always from local `develop`.
3. **`writing-plans`** — bite-sized plan. Design doc at
   `docs/design/<YYYY-MM-DD>-<slug>.md`, plan at
   `docs/plans/<YYYY-MM-DD>-<slug>.md`, both committed on the feature
   branch. Check the plan against the confirmed understanding before
   approval: every example, threshold, and mapping must match it.
4. **Goal wiring, agent-armed** — record the outcome durably via `/memo`
   (one dated bullet in the repo's `MEMORY.md`, steps verifiable by command
   or artifact), then arm the native goal loop:
   `opencode api post "/api/session/$OPENCODE_SESSION_ID/command" --data
   '{"name":"goal","text":"<FULL plan objective>"}'`.
   The objective: at most 4000 characters, use the full budget — the
   complete acceptance battery, exact commands and expected outputs,
   boundaries, error paths, definition of done. It is re-injected every turn
   and is the only text the reviewer judges against. Re-read it for
   contradictions before arming. Never send `clear`.
5. **`executing-plans`** — execute in-session by default, one task at a
   time, inside the `/goal` loop, with **`test-driven-development`**
   governing every step.

   **Fork execution (risky work only, proven across a 5-run battery):**
   for a high-uncertainty task the agent may fork the session —
   `opencode api post "/api/session/$OPENCODE_SESSION_ID/fork" --data '{}'`
   — re-arm the same objective on the fork via the goal command, execute
   the risky approach there, and integrate the outcome via git. Report the
   fork's session ID first. While the fork works, the parent stays
   conversational (one executor at a time). The parent supervises the
   fork: pending permission asks via
   `GET/POST /api/session/<forkID>/permission[/{requestID}/reply]`
   (decision: once/always/reject); pending questions via
   `GET .../form` + `POST .../form/{formID}/reply`
   (`{"answer":{"<key>":"<option>"}}`). Goal state is read from the sqlite
   kv store, never REST (`GET .../goal` is 404). Never run parent and fork
   concurrently; never `clear` the parent's goal to enable a fork; never
   merge a fork the reviewer has not judged complete — a failed fork is
   abandoned, not merged.
6. **Verification, two skills, every verdict**: `requesting-code-review`
   (dispatch with SHAs + requirements, never session history);
   `receiving-code-review` (verify before implementing, no performative
   agreement, clarify before acting, push back with reasoning).
   Critical blocks; Important fixed; Minors deferred "beyond goal".
   At each task-done, flip the matching `MEMORY.md` step in the same action,
   on the feature branch.
7. **The `/goal` loop is the exit gate**: when all tasks are done, the
   reviewer checks the FULL objective. Not met — the session keeps working
   and re-checks; it cannot release itself. Met — the goal completes.
8. **`finishing-a-development-branch`** — verify tests, merge, clean up.

## Branch rules

- Feature branches always branch from local `develop`.
- Before merging into `develop`, fetch and pull the latest first; conflicts
  resolve in the feature branch, not on `develop`.
- Merge target is always the local `develop`; never push to a remote unless
  the user explicitly asks.
- All `MEMORY.md` updates happen on the feature branch. The final goal step
  is checked on the feature branch BEFORE the merge — or, when it can only
  be true after the merge, via a dedicated chore branch merged into
  `develop`. Every merge (including chore merges) follows the sync rule.
- The only permitted direct `develop` commits: initial scaffolding for a
  brand-new repo, and the merge itself.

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

## Reply style

- Address the user as Captain. Never use emojis, in any context.
<!-- opengoal:flow END -->
