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
