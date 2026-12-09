# Design — opengoal tooling suite

Date: 2026-12-09
Status: agreed with the Captain (feature list approved in session)

## Goal

Turn the knowledge base into working tooling: five features, all proven
mechanics from the test campaign, no new unknowns.

## Features

### 1. install.sh
- Copies `assets/goal-SKILL.md` → `~/.config/opencode/skills/goal/SKILL.md`
  and `assets/memo-command.md` → `~/.config/opencode/commands/memo.md`
- Backs up any existing file (`<name>.bak-<timestamp>`) before overwrite
- `--force` to overwrite without asking; without it, existing files abort
  with a message
- Checks `opencode --version` is present (warns below 2.2.1: no native goal)
- Prints post-install steps (merge `04-flow-wiring.md` into AGENTS.md)
- Exit 0 only when both files are in place

### 2. scripts/ask-supervisor.sh
- Polls a session's pending interruption surfaces on the proven routes:
  `GET /api/session/<id>/permission` and `GET /api/session/<id>/form`
- Modes: `watch` (default: print every pending ask/question with full
  detail, loop at an interval), `once` (single check), `auto` (answer
  permission asks whose resource matches an allowlist regex file with
  `decision: once`; never touches forms — judgment calls route to the human)
- Timeout safety flag (default 24h), clean exit codes
- Rationale: plugin form needs the event-hook API verified first; a failing
  plugin can disable the whole plugin generation (superpowers source warns)

### 3. assets/goals-command.md
- `/goals` command: reads all goal states from the sqlite kv
  (`SELECT ... FROM kv WHERE key LIKE '%0067006f0061006c%'`), decodes each
  Goal.State, prints a table: session, status, rounds, objective head
- Read-only; no server writes

### 4. scripts/doctor.sh
- Probes a live OpenCode server and reports which documented mechanics hold:
  version, session-command route (goal arming), permission list/reply
  routes, form list route, goal-REST 404 expectation, sqlite kv readability
- Best-effort; every probe reports PASS/FAIL/SKIP with one-line reason
- Non-destructive: never arms goals, never answers asks

### 5. .github/workflows/ci.yml
- On push/PR: `bash -n` every script, shellcheck if available (continue on
  missing), changelog/version consistency (every version section has a tag,
  newest section matches latest tag), repo-relative README links resolve,
  assets exist and are installable (runs install.sh into a temp HOME)

## Non-goals

- No OpenCode plugin (blocked on event-API verification)
- No remote pushes from CI (lint only)

## Testing

- Every script: run it, assert exit code and observable output
- install.sh: exercised in a temp HOME in CI and locally
- doctor.sh: run against the live server, expect all-PASS on 2.4.3
- ask-supervisor: live-verified earlier in the fork battery; watch mode
  smoke-tested here against an idle session
