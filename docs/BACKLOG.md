# Backlog — deferred beyond the tooling-suite goal

Review findings (fresh reviewer subagent, 2026-12-09) judged Minor and
deferred; fix opportunistically:

- M1 `install.sh` — backup suffix `date +%s` collides if two `--force`
  runs land in the same second; use `%Y%m%d-%H%M%S` or a counter
- M2 `install.sh` does not install `assets/goals-command.md` while README
  lists `/goals` alongside the installed assets — either install it to
  `commands/goals.md` or document copy-manual
- M3 `ask-supervisor.sh` — validate `--interval`/`--timeout` numerics,
  error on a directory passed to `--allowlist`, friendly message when an
  option value is missing
- M4 `ci-checks.sh` — per-run mktemp log path instead of the fixed
  `/tmp/ci-check-last.log`
- M5 `doctor.sh` — unparseable `--version` output should SKIP, not FAIL
- M6 `ask-supervisor.sh` — auto loop re-fetches details for both routes
  every poll even when clear; skip detail fetch when counts are zero
- M7 `ci-checks.sh` — README check covers image refs only (not markdown
  links); in-flight exemption is exact-match on the newest section

## From the onboarding-notify review (2026-12-09, deferred Minors)

- `install.sh` --with-flow takes no .bak snapshot of AGENTS.md; os.replace
  resets permissions and replaces symlinks; mid-write failure can leave
  AGENTS.md.new behind
- notify body drops the request id; raw %s interpolation into OSC lets
  `;` or control chars in titles garble terminal parsing (sanitize)
- notify_once's nonzero dedupe return survives only because check_once is
  called as `check_once || true` - fragile at new call sites
- --notify-cmd failures are silent (backgrounded, exit status discarded)
