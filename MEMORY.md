# opengoal - MEMORY

## Current goal

- 2026-12-10 — superpowers-plugin-install: `install.sh --with-flow` installs
  obra/superpowers itself via `opencode plugin add` (pinned v7.0.2) when no
  plugins entry exists; sandboxed installs skip; failure falls back to
  warn+guide. Verify: `OPENGOAL_CONFIG_DIR=$(mktemp -d) ./install.sh
  --with-flow` prints `SKIP: superpowers plugin install`; a rerun with
  `--force` on a configured machine prints `superpowers: already
  configured`; and `./scripts/ci-checks.sh` is all green including the new
  `--with-flow` smoke.
  - VERIFIED 2026-12-10 — all three commands run green in
    `.worktrees/superpowers-plugin-install` on `feature/superpowers-plugin-install`.
