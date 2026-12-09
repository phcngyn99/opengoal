# Plan — opengoal tooling suite

Design: `docs/design/2026-12-09-tooling-suite.md`

## Task 1 — install.sh

Files: `install.sh`
- [ ] Write script: backup-existing, --force, version check, copy both assets, post-install output
- [ ] Test: run in temp HOME (`HOME=$TMP ./install.sh --force`), assert both files exist and content matches assets; run again without --force → exit nonzero with backup message; corrupt one file, rerun --force → backup created
- [ ] Commit `test: install.sh temp-home battery`

Expected: `HOME=$TMP ./install.sh --force && diff $TMP/.config/opencode/skills/goal/SKILL.md assets/goal-SKILL.md` → no output, exit 0.

## Task 2 — scripts/ask-supervisor.sh

Files: `scripts/ask-supervisor.sh`
- [ ] Write script: `once|watch|auto` modes, interval + timeout flags, allowlist file for auto mode, clean exit codes
- [ ] Test: `once` against a live idle session → reports zero pending, exit 0; `watch` with 2s interval killed after 5s → started cleanly; `auto` with empty allowlist against idle session → no answers sent
- [ ] Commit `test: ask-supervisor modes`

Expected: `scripts/ask-supervisor.sh once <sessionID>` → "0 pending asks, 0 pending questions", exit 0.

## Task 3 — assets/goals-command.md

Files: `assets/goals-command.md`
- [ ] Write command doc (frontmatter description + kv-reading instructions + table output)
- [ ] Install to local `~/.config/opencode/commands/goals.md` and verify it loads (`opencode` command list) — verification by running a quick session ask is optional; file loads without error
- [ ] Commit `feat: /goals dashboard command asset`

Expected: command file parses (same frontmatter shape as memo-command.md).

## Task 4 — scripts/doctor.sh

Files: `scripts/doctor.sh`
- [ ] Write script: version probe, four route probes, kv probe; PASS/FAIL/SKIP lines; summary exit
- [ ] Test: run against live server → all PASS on 2.4.3; run with a bogus session id → SKIP not crash
- [ ] Commit `test: doctor probes all pass on 2.4.3`

Expected: `scripts/doctor.sh` ends with "doctor: N/N probes passed".

## Task 5 — .github/workflows/ci.yml

Files: `.github/workflows/ci.yml`
- [ ] Write workflow: bash -n all scripts, shellcheck (if available), changelog/tag consistency, README link check, install-in-temp-HOME smoke
- [ ] Validate locally: the same checks as a script `scripts/ci-checks.sh` (CI calls it), run it → all green
- [ ] Commit `test: ci checks green locally`

Expected: `scripts/ci-checks.sh` exits 0 with one line per check.

## Task 6 — docs + changelog + verify

- [ ] README: Tooling section (one table)
- [ ] CHANGELOG: new 1.4.0 section
- [ ] Run full battery once more end to end; commit `docs: tooling suite documented`
- [ ] Review pass, merge to main, tag v1.4.0, housekeeping (MEMORY + plan → .ignore)
