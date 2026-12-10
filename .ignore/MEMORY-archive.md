# Memory archive (agent-denied)

## 2026-12-09 - tooling suite (install.sh, ask-supervisor, /goals, doctor, CI)
Outcome: the knowledge base ships working tooling - installer, ask/question
supervisor, goals dashboard, compatibility doctor, and CI - all tested and
released as v1.4.0.
- install.sh: temp-HOME battery green (fresh exit 0 diff-identical, no-force exit 1, .bak backups)
- scripts/ask-supervisor.sh: once/watch/auto verified; review C1 fixed (double-stdin) and proven live - a headless fork's real git-merge ask auto-answered (decision=once) and the merge landed
- assets/goals-command.md: frontmatter matches memo-command shape, installed locally
- scripts/doctor.sh: 9/9 probes PASS on OpenCode 2.4.3; bogus session skips cleanly
- .github/workflows/ci.yml + scripts/ci-checks.sh: all green (shellcheck now apt-installed in-run)
- Reviewed by a fresh reviewer subagent (verdict Not ready -> C1/I1/I2 fixed -> battery green); merged to main, tagged v1.4.0, pushed

## 2026-12-09 - one-shot onboarding + cross-platform supervisor alerts
Outcome: install.sh --with-flow appends the goal-wired workflow to
~/.config/opencode/AGENTS.md idempotently (marker-scoped splice); the
ask-supervisor gained cross-platform --notify (BEL + OSC 777/9, TTY-gated,
per-request-id dedupe, --notify-cmd via sh -c). Released as v1.5.0.
- flow block asset + generator byte-identical on rerun
- install splice: append/replace verified, byte-stable x3, malformed
  markers abort, surrounding content preserved
- notify verified live: stubbed-API proof (3 asks + 1 question -> 4
  distinct notifications), real ask deduped across polls, NOTIFY env ok
- reviewer verdict Not ready -> C1/C2/C3 + I4/I5/I6 all fixed with
  measured evidence; minors to docs/BACKLOG.md

# opengoal - MEMORY

## Current goal

- 2026-12-10 (goal — readme-fast-lane):
  README restructured so a 10-second skim (headings/bullets/table) covers
  the full picture, with every existing fact preserved.
  1. ✅ README rewritten: "At a glance" table fast lane + detail sections re-bulletized — fast-lane prose count 0 (`awk '/^## At a glance/,/^## Install/' README.md | grep -c '^[^-|>#]'` → 0)
  2. ✅ Content parity: 19-fact grep battery returns zero MISSING (`for f in ...; do grep -q "$f" README.md || echo MISSING; done` → silent)
  3. ✅ CI green: `./scripts/ci-checks.sh` → `ci-checks: all green` (22/22 PASS)
  4. ✅ Committed on `feature/readme-10s` (`git log --oneline -1` shows the docs commit)
  Beyond this goal: push/merge handled by finishing-a-development-branch.

- 2026-12-10 (goal — superpowers-plugin-install):
  `install.sh --with-flow` installs obra/superpowers itself via
  `opencode plugin add` (pinned v7.0.2) when no plugins entry exists;
  sandboxed installs skip; failure falls back to warn+guide.
  1. ✅ TDD order held: `--with-flow` smoke committed red (`56bf4e6`) before the install.sh change (`ac80742`); follow-up stub smokes red (`1fb0994`) before the detection fix (`f039df7`)
  2. ✅ `./scripts/ci-checks.sh` → `ci-checks: all green` (27 PASS incl. `install --with-flow smoke (temp dir)` + plugin-add success/fallback/detection-precision stub smokes)
  3. ✅ `OPENGOAL_CONFIG_DIR=$(mktemp -d) ./install.sh --with-flow` prints `SKIP: superpowers plugin install (OPENGOAL_CONFIG_DIR sandboxed install)`, temp AGENTS.md markers BEGIN=1 END=1, no `plugin add`
  4. ✅ Live rerun (`./install.sh --with-flow --force`) prints `superpowers: already configured (plugins entry found in ...)` + `install: OK`
  5. ✅ README two-step install (plugin-not-skills-copy bullet kept, upstream guide demoted to fallback); CHANGELOG 1.6.0; tag `v1.5.2` created at `ec65a9f`
  6. ✅ Two review rounds, both "Ready to merge: Yes"; Important findings fixed (stub smokes for the plugin-add path, entry-level detection `superpowers@` + echoed file, sandbox guard first); Minor #9 (loop break) rejected as churn
  Merged to `develop` at `c9b2dfc`; housekeeping in the chore merge.
