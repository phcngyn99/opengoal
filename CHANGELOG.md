# Changelog

All notable changes to the OpenCode Goal System knowledge base are
documented here. Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/);
versioning is semver for a docs corpus — MAJOR for flow-mechanism changes,
MINOR for new knowledge, PATCH for fixes and presentation.

## [1.8.0] - 2026-12-11

### Added

- `super-flow` skill — a compact workflow reminder card: the eight flow
  steps with their skills, the goal survival rules, and the fail-safe
  pointer to `02-mechanism.md`. Installed like the other assets
  (`skills/super-flow/SKILL.md`). Invoke when a long session drifts from
  the flow or before resuming a paused goal.
- `scripts/update-super-flow.sh` — regenerates the card from
  `04-flow-wiring.md` (steps table + survival rules + goal housekeeping),
  idempotent and byte-stable, with exact-heading range ends and an
  empty-extraction guard, so the card can never drift from the docs or
  hallucinate a step.
- `ci-checks.sh`: asset-present check extended; new regeneration-
  idempotency + content-anchor check (anchors include `MEMORY-archive`);
  the install smoke also diffs the installed super-flow pair.
- Invocation contract in the card (user request): explicit invocation
  binds the agent to the FULL flow — state the current step, execute every
  remaining step without skipping, wire the goal before building if none
  is armed, re-verify at step boundaries. CI anchors `Invocation contract`.

## [1.7.0] - 2026-12-10

### Added

- All six knowledge docs (01-06) restructured to the tldr presentation
  style: answer-first TL;DR block plus a compact table per doc; every fact,
  command, and code block preserved unchanged.
- New mechanism knowledge, discovered and causally proven during the run-14
  tmux live test: any second server process that opens the shared kv store
  — e.g. `opencode run --standalone` diagnostics — pauses active goals via
  the boot-mismatch fail-safe, although the shared service never restarted
  and the pause reason text still claims a restart
  (02-mechanism.md fail-safe 6). One deliberate standalone boot paused a
  rounds-0 goal within ~3 s; resume recovered cleanly and the goal
  completed.
- `04-flow-wiring.md`: new "Goal survival rules" — no second opencode
  server while a goal is active anywhere; check the kv store and resume
  understood pauses after any restart. `assets/flow-agents-block.md`
  regenerated from 04.
- Run 14 recorded in 05-test-campaign.md: the tmux live test (two goals,
  five features, pause reproduction + recovery, rounds-semantics detail,
  and a supervisor-side bookkeeping-commit recurrence).
- 03-invocation.md: `opencode api post` does not support curl-style
  `--data @file` (HTTP 400 "Expected a valid JSON body") — pass the body
  inline via `"$(cat file)"`.
- 02-mechanism.md: the rounds counter counts `continue` cycles — a
  first-pass `done` verdict completes at `rounds: 0` (observed live).

## [1.6.0] - 2026-12-10

### Added

- `install.sh --with-flow` installs obra/superpowers itself when no plugins
  entry is detected: `opencode plugin add
  superpowers@git+https://github.com/obra/superpowers.git#v7.0.2` — the same
  commit the vendored `superpowers/` submodule pins. Detection matches a
  plausible plugins entry (`superpowers@`), not any occurrence of the word,
  and echoes the matched config file; the sandbox skip is checked first;
  the fallback guide URL is pinned to the v7.0.2 tag. Skipped in
  `OPENGOAL_CONFIG_DIR` sandboxed installs; falls back to the warn +
  upstream-guide path when the CLI is missing or the add fails; notes
  (never deletes) when superpowers-named skills-only copies already exist —
  OpenCode dedupes and local copies win; the plugin's bootstrap hook still
  loads. The warn-never-aborts policy is unchanged.
- `ci-checks.sh`: second install smoke — `--with-flow` into a temp dir,
  asserting the flow block landed exactly once and the plugin add was
  skipped in the sandbox; plus three stub-based smokes (fake `opencode` on
  PATH, temp HOME, network-free) covering plugin-add success with the
  coexistence note, plugin-add failure with the fallback WARN and
  `install: OK`, and detection precision against a comment-only config
  mention.

### Changed

- README: install is two steps — `./install.sh --with-flow` (now also
  installs the superpowers plugin) and `/reload`; the upstream install
  guide is the fallback, not a required manual step.

## [1.5.2] - 2026-12-10

### Changed

- README: new "Recommended tooling" section mentioning
  [CodeGraph](https://github.com/colbymchenry/codegraph) — pre-indexed
  code knowledge graph MCP server for OpenCode; pairs with the goal loop
  by cutting discovery tokens inside each turn
- README: Install now states superpowers must be installed as a plugin
  (not a skills-only copy) — the plugin's bootstrap hook injects the
  `using-superpowers` skill into every request, so skill use is
  encouraged every turn; a skills-only copy has no hook

## [1.5.1] - 2026-12-10

### Added

- `install.sh --with-flow` warns when obra/superpowers is not detected —
  no plugin entry in `opencode.json*` and any of the eight flow skills
  missing from the config's `skills/` dir — pointing at the upstream
  OpenCode install guide; warning only, the install never aborts. The
  `@goal` skill and `/memo` + `/goals` commands remain superpowers-free.
- obra/superpowers vendored as a `superpowers/` submodule (pinned v7.0.2)

### Changed

- README: documents the superpowers prerequisite for `--with-flow` and the
  submodule

## [1.5.0] - 2026-12-09

### Added

- `install.sh --with-flow` - one-shot onboarding: appends the goal-wired
  workflow to the user's global AGENTS.md inside idempotent
  `<!-- opengoal:flow BEGIN/END -->` markers (rerun-stable, surrounding
  content preserved); block generated from 04-flow-wiring.md by
  `scripts/update-flow-block.sh` so it never drifts
- `ask-supervisor.sh --notify` / `--notify-cmd CMD` - alerts on newly
  pending asks/questions: portable terminal sequences (BEL + OSC 777/9,
  TTY-gated, never piped) or a user-supplied notifier command receiving
  `NOTIFY_TITLE` / `NOTIFY_BODY`; per-request-id dedupe. No OS-specific
  code paths.

## [1.4.0] - 2026-12-09

### Added

- `install.sh` — one-command teammate setup: installs the `@goal` skill and
  `/memo` command with backups (`--force`), warns on OpenCode < 2.2.1
- `scripts/ask-supervisor.sh` — supervise a session's pending permission
  asks and question forms (`once`/`watch`/`auto` modes; `auto` answers
  allowlisted asks with `decision: once`, never auto-answers forms)
- `assets/goals-command.md` — the `/goals` dashboard command: every armed
  goal across sessions, read from the sqlite kv store
- `scripts/doctor.sh` — nine non-destructive probes over the documented
  mechanics; all PASS verified on OpenCode 2.4.3
- `.github/workflows/ci.yml` + `scripts/ci-checks.sh` — syntax, changelog/
  tag consistency, README links, install smoke

## [1.3.0] - 2026-12-09

### Added

- README banner: full-diagram PNG with automatic dark/light theme switching
  (`docs/goal-flow-dark.png`, `docs/goal-flow-light.png`), exported from the
  interactive Archify diagram
- Interactive diagram source kept at
  `.archify/workflow-goal-flow-simple/` (open `goal-flow.html` locally;
  its Export menu produces PNG/JPEG/WebP/SVG/WebM)

### Changed

- README flow-at-a-glance switched from Mermaid to the diagram banner

## [1.2.1] - 2026-12-09

### Fixed

- Mermaid label used angle brackets (`<id>`) that GitHub could parse as
  HTML — replaced with `:id` notation

## [1.2.0] - 2026-12-09

### Added

- `04-flow-wiring.md`: proven fork-execution rule mirroring the deployed
  AGENTS.md section 9.2 — fork for high-uncertainty tasks, re-arm the goal
  on the fork, git-mediated integration, one executor at a time

## [1.1.0] - 2026-12-09

### Added

- `06-fork-execution.md`: session forks as workers — the 5-run test battery
  (zero-human run, messy-reality recovery, contradiction safety, parent
  isolation, boundary fork), the supervision API (pending permission asks,
  question forms, goal state via sqlite), and hang-diagnosis mechanics
- Discovery: the permission-ask system works internally — asks silently
  hang headless sessions and are answerable at
  `POST /api/session/{id}/permission/{requestID}/reply`
- Discovery: user questions are forms —
  `GET /api/session/{id}/form` + `POST .../form/{formID}/reply`
- Discovery: goal state is not exposed over REST (`GET .../goal` is 404);
  read it from the sqlite kv store

## [1.0.0] - 2026-12-09

### Added

- Initial public release of the knowledge base
- `01-discovery.md` — the reproducible discovery method (API probe, binary
  decode, route test)
- `02-mechanism.md` — the `opencode.goal` plugin internals: Goal.State
  schema, verdicts, 50-round cap, fail-safes
- `03-invocation.md` — every arming/control path: native `/goal`, the
  session-command API, the `@goal` skill, `/memo`
- `04-flow-wiring.md` — the goal-wired superpowers workflow as deployed
- `05-test-campaign.md` — the 13-run verification campaign: defects found,
  fixes deployed, fail-safes proven
- `assets/goal-SKILL.md` and `assets/memo-command.md` — ready-to-install

[Unreleased]: https://github.com/phcngyn99/opengoal/compare/1.5.0...HEAD
[1.4.0]: https://github.com/phcngyn99/opengoal/compare/1.3.0...1.4.0
[1.5.0]: https://github.com/phcngyn99/opengoal/compare/1.4.0...1.5.0
[1.3.0]: https://github.com/phcngyn99/opengoal/compare/1.2.1...1.3.0
[1.2.1]: https://github.com/phcngyn99/opengoal/compare/1.2.0...1.2.1
[1.2.0]: https://github.com/phcngyn99/opengoal/compare/1.1.0...1.2.0
[1.1.0]: https://github.com/phcngyn99/opengoal/compare/1.0.0...1.1.0
[1.0.0]: https://github.com/phcngyn99/opengoal/releases/tag/v1.0.0
