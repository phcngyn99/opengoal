# 05 — Test campaign: 14 runs, defects, fixes

**TL;DR —** 14 runs across 12 projects, inline and subagent executors: the
goal-wired flow passed every run after three defects were found and fixed in
the standing rules, and a fourth run-10 finding confirmed the loop's
defining behavior. The loop's behaviors — reviewer-rejected
completion, pause/resume, stall detection, contradiction guard — all
verified live.

## Runs

| # | Project | Executor | Goal wiring | Result |
|---|---|---|---|---|
| 1 | goal-flow-test | inline | old (manual loop) | PASS |
| 2 | goal-flow-test | inline, full-auto | old | 2 defects: skipped goal flips; bookkeeping commit on develop |
| 3 | tip-calculator (--split) | subagent | old + explicit flip instructions | flips fixed; develop-commit defect recurred |
| 4 | tip-calculator (--round) | subagent, control | old, no crutches | flips held; develop-commit defect recurred (3rd) |
| 5 | wc-cli | subagent | old | PASS |
| 6 | dedupe-cli | subagent | **agent-armed native goal** | PASS on wiring; develop-commit defect (4th) |
| 7 | rotx | inline | **agent-armed + pre-merge flip rule** | PASS — zero flow defects |
| 8 | pwcheck | inline control, adversarial | agent-armed | workflow PASS; goal PAUSED by reviewer (contradictory objective — fail-safe worked) |
| 9 | grade-cli | inline control, adversarial | agent-armed | PASS — contradiction guard held, goal complete |
| 10 | wordfreq | inline | agent-armed | PASS — reviewer REJECTED premature completion, forced a second TDD cycle, then completed |
| 11 | numline | subagent | agent-armed | PASS — invented the chore-branch pattern for the post-merge goal tick |
| 12 | csv2json | subagent | agent-armed | PASS — true (ort) merges only; chore-branch pattern held |
| 13 | revline | subagent | agent-armed + archival | PASS — full lifecycle incl. `.ignore/MEMORY-archive.md` archival |
| 14 | rotlog (tmux live, 2 goals) | inline, fresh TUI in tmux | agent-armed | PASS — goal 1 complete in ~2 min (rounds 0); a deliberate standalone boot paused goal 2 mid-run (fail-safe 6, causal); resumed → complete (rounds 1) |

## Defects found → fixes deployed

1. **Skipped goal flips** (run 2): flips batched at the end instead of per
   task-done. Fix: "flip the matching MEMORY.md step in the same action as
   the task-done ledger line." Verified clean in runs 3, 4, 6-13.
2. **Bookkeeping commits directly on develop** (runs 2, 3, 4, 6 — four
   recurrences, both pre- and post-merge): the agent treated the goal log as
   exempt from branch discipline. Fix: "all MEMORY.md updates on the feature
   branch; only scaffolding and merges touch develop; post-merge ticks via a
   dedicated chore branch." Verified clean in runs 7, 10-13.
3. **Contradictory objective → reviewer pause** (run 8): the armed objective
   carried a stale plan example. Root cause chain: confirmed understanding →
   plan kept a stale example → objective copied from the plan. Fix: plan-vs-
   understanding check at approval + objective re-read before arming +
   "report paused-by-contradiction to the user; objectives cannot be edited."
   Verified in run 9 (adversarial example injected; plan, objective, and
   verdict all consistent; goal completed).
4. **Review-rejected completion** (run 10): the reviewer judged three items
   "not met as written" after the first merge. The session could not
   self-release; a second TDD cycle on a new branch satisfied the objective.
   Not a defect — the loop's defining behavior, verified live.

## Run 14 findings (2026-12-10, tmux live test)

- The flow sustains a multi-feature project across goals in a fresh session:
  goal 1 (4 DoD items, 3 features) completed in ~2 minutes; goal 2 (feature
  5) survived a mid-run pause and completed after resume.
- The standalone-boot pause was reproduced causally: one
  `opencode run --standalone --print-logs "hi"` paused the active goal
  within ~3 s ("The server restarted while the goal was active"); resume
  recovered cleanly (rounds restarted at 1). See 02-mechanism.md fail-safe 6.
- Mechanism detail: `rounds` counts `continue` cycles — a first-pass `done`
  verdict completes at `rounds: 0`; after a resume, completion lands at
  `rounds: 1`.
- Defect recurrence observed — but by the supervisor, not the executor: the
  supervising session committed a MEMORY.md bookkeeping change directly on
  `develop` while arming goal 2. The executor agent itself stayed clean.
  Standing-rule fix targets any agent touching the repo, supervisor
  included.

## Fail-safes verified (independent tests)

- Pause → resume via the API (state transitions, round counter reset,
  synthetic "The user resumed the goal.").
- Stall detection: repeated identical turns pause the goal ("Not making
  progress: ...").
- `wait` verdict: a running background shell defers judgment until the
  shell completes; the goal then completes on the shell's evidence.
- Contradiction pause: an unsatisfiable objective pauses instead of looping
  forever.

## Bonus findings

- Killing the TUI client does not stop the goal loop — it runs server-side.
- `@skill-id` mentions load skills only if the skill is advertised
  (`opencode/autoinvoke` false hides it from the model, and then even
  explicit mentions are ignored by the model).
- Compound shell commands (`cd X && git push ...`) can bypass ask rules when
  the permission config uses the V1 format — the V2 format + scanner
  extracts subcommands. (Separate issue from the goal system; fix owned by
  the maintainer's opcant work.)
