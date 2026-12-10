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
