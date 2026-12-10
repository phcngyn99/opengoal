#!/usr/bin/env bash
# ci-checks.sh — the exact checks the CI workflow runs, usable locally.
# Exits nonzero on the first failing check group; prints one line per check.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

rc=0
chk() { # chk <name> <command...>
  local name="$1"; shift
  if "$@" >/tmp/ci-check-last.log 2>&1; then
    echo "PASS  $name"
  else
    echo "FAIL  $name"; sed 's/^/      /' /tmp/ci-check-last.log | head -8
    rc=1
  fi
}

# 1. syntax: every script parses
while IFS= read -r -d '' f; do chk "bash -n ${f#./}" bash -n "$f"; done \
  < <({ find scripts -name "*.sh" -print0; printf 'install.sh\0'; } | sort -zu)

# 2. shellcheck (only if installed — CI installs it, local may not)
if command -v shellcheck >/dev/null 2>&1; then
  chk "shellcheck scripts" shellcheck install.sh scripts/*.sh
else
  echo "SKIP  shellcheck (not installed)"
fi

# 3. changelog/tag consistency: the newest section may be an in-flight
#    release (tag comes at merge); every OLDER version must have a tag,
#    and the newest tag must match SOME changelog version.
NEWEST_VER="$(grep -m1 '^## \[' CHANGELOG.md | sed -E 's/^## \[([^]]+)\].*/\1/')"
LATEST_TAG="$(git tag --list 'v*' --sort=-v:refname | head -1 | sed 's/^v//')"
if grep -qE "^## \[$LATEST_TAG\]" CHANGELOG.md; then
  echo "PASS  latest tag $LATEST_TAG appears in CHANGELOG"
else
  echo "FAIL  latest tag ($LATEST_TAG) has no CHANGELOG section"; rc=1
fi
if [[ "$NEWEST_VER" == "$LATEST_TAG" ]]; then
  echo "PASS  newest changelog version $NEWEST_VER is released"
else
  echo "PASS  newest changelog version $NEWEST_VER is in-flight (tag pending release)"
fi

# 4. every CHANGELOG version has a git tag
while IFS= read -r v; do
  [[ "$v" == "$NEWEST_VER" ]] && { echo "PASS  $v is the in-flight release (tag pending)"; continue; }
  if git rev-parse -q --verify "refs/tags/v$v" >/dev/null; then
    echo "PASS  tag exists for $v"
  else
    echo "FAIL  no tag for CHANGELOG version $v"; rc=1
  fi
done < <(grep -E '^## \[' CHANGELOG.md | sed -E 's/^## \[([^]]+)\].*/\1/' | grep -v -i unreleased)

# 5. README repo-relative links resolve (png/md refs in relative paths)
BROKEN=0
while IFS= read -r ref; do
  [[ -e "$ref" ]] || { echo "FAIL  README link missing: $ref"; BROKEN=1; rc=1; }
done < <(grep -oE '(src|srcset)="docs/[^"]+"' README.md | sed -E 's/.*="(docs\/[^"]+)"/\1/')
[[ $BROKEN -eq 0 ]] && echo "PASS  README image links resolve"

# 6. assets exist
for a in assets/goal-SKILL.md assets/memo-command.md assets/goals-command.md; do
  if [[ -f "$a" ]]; then
    echo "PASS  asset $a present"
  else
    echo "FAIL  asset $a missing"; rc=1
  fi
done

# 7. install smoke into a temp HOME
T="$(mktemp -d)"
if OPENGOAL_CONFIG_DIR="$T" ./install.sh --force >/dev/null 2>&1 \
   && diff -q "$T/skills/goal/SKILL.md" assets/goal-SKILL.md >/dev/null \
   && diff -q "$T/commands/memo.md" assets/memo-command.md >/dev/null; then
  echo "PASS  install smoke (temp dir)"
else
  echo "FAIL  install smoke (temp dir)"; rc=1
fi
rm -rf "$T"

# 8. --with-flow smoke: flow block lands; plugin add skipped in sandbox
T2="$(mktemp -d)"
if OPENGOAL_CONFIG_DIR="$T2" ./install.sh --with-flow >"$T2/out.log" 2>&1 \
   && grep -q "opengoal:flow BEGIN" "$T2/AGENTS.md" \
   && grep -q "opengoal:flow END" "$T2/AGENTS.md" \
   && [[ "$(grep -c 'opengoal:flow BEGIN' "$T2/AGENTS.md")" -eq 1 ]] \
   && grep -q "SKIP: superpowers plugin install" "$T2/out.log" \
   && ! grep -q "plugin add" "$T2/out.log"; then
  echo "PASS  install --with-flow smoke (temp dir)"
else
  echo "FAIL  install --with-flow smoke (temp dir)"; rc=1
fi
rm -rf "$T2"

if [[ $rc -eq 0 ]]; then echo "ci-checks: all green"; else echo "ci-checks: FAILURES above"; fi
exit $rc
