#!/usr/bin/env bash
# install.sh — install the opengoal assets into a user's OpenCode config.
# Usage: install.sh [--force]
#   Copies assets/goal-SKILL.md   -> ~/.config/opencode/skills/goal/SKILL.md
#          assets/memo-command.md -> ~/.config/opencode/commands/memo.md
#          assets/super-flow-SKILL.md -> ~/.config/opencode/skills/super-flow/SKILL.md
#   Existing files are backed up to <name>.bak-<epoch> then overwritten.
#   Without --force, an existing target aborts with exit 1.
set -euo pipefail

FORCE=0; WITH_FLOW=0
for arg in "$@"; do
  case "$arg" in
    --force) FORCE=1 ;;
    --with-flow) WITH_FLOW=1 ;;
    *) echo "unknown argument: $arg (usage: install.sh [--force] [--with-flow])" >&2; exit 2 ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST_BASE="${OPENGOAL_CONFIG_DIR:-$HOME/.config/opencode}"
declare -a PAIRS=(
  "assets/goal-SKILL.md|skills/goal/SKILL.md"
  "assets/memo-command.md|commands/memo.md"
  "assets/goals-command.md|commands/goals.md"
  "assets/super-flow-SKILL.md|skills/super-flow/SKILL.md"
)

if ! command -v opencode >/dev/null 2>&1; then
  echo "WARN: opencode CLI not found on PATH; install the OpenCode CLI first."
fi
if command -v opencode >/dev/null 2>&1; then
  OC_VERSION="$(opencode --version 2>/dev/null || echo unknown)"
  case "$OC_VERSION" in
    [01].*|2.0.*|2.1.*) echo "WARN: OpenCode $OC_VERSION predates the native goal (2.2.1+); /goal will not be available." ;;
    *) echo "OpenCode $OC_VERSION detected — native goal supported (2.2.1+)." ;;
  esac
fi

# The --with-flow block directs obra/superpowers skills by name. Superpowers
# must be installed as a PLUGIN (a plugins entry in opencode.json(c)) — the
# plugin's bootstrap hook injects the using-superpowers skill into every
# request; a skills-only copy has no hook. When no entry is detected, install
# it via `opencode plugin add` (pinned v7.0.2 — the commit the vendored
# superpowers/ submodule pins). Skipped in OPENGOAL_CONFIG_DIR sandboxed
# installs (the CI smoke hook). A warning never aborts the install — same
# policy as the missing-CLI case.
if [[ $WITH_FLOW -eq 1 ]]; then
  SP_SPEC="superpowers@git+https://github.com/obra/superpowers.git#v7.0.2"
  SP_GUIDE="https://raw.githubusercontent.com/obra/superpowers/refs/tags/v7.0.2/.opencode/INSTALL.md"
  if [[ -n "${OPENGOAL_CONFIG_DIR:-}" ]]; then
    echo "SKIP: superpowers plugin install (OPENGOAL_CONFIG_DIR sandboxed install)"
  else
    sp_cfg=""
    for cfg in "$DEST_BASE/opencode.jsonc" "$DEST_BASE/opencode.json"; do
      if grep -qs "superpowers@" "$cfg"; then sp_cfg="$cfg"; fi
    done
    if [[ -n "$sp_cfg" ]]; then
      echo "superpowers: already configured (plugins entry found in $sp_cfg)"
    elif ! command -v opencode >/dev/null 2>&1; then
      echo "WARN: opencode CLI not found — cannot install the superpowers plugin."
      echo "      Install it first: $SP_GUIDE"
    elif opencode plugin add "$SP_SPEC"; then
      echo "installed: superpowers plugin ($SP_SPEC)"
      sp_skills=0
      for s in brainstorming using-git-worktrees writing-plans executing-plans \
               test-driven-development requesting-code-review receiving-code-review \
               finishing-a-development-branch; do
        [[ -d "$DEST_BASE/skills/$s" ]] && sp_skills=1
      done
      if [[ $sp_skills -eq 1 ]]; then
        echo "NOTE: superpowers-named skills also exist in $DEST_BASE/skills —"
        echo "      OpenCode dedupes skill ids and those local copies win; the"
        echo "      plugin's bootstrap hook still loads. Nothing was removed."
      fi
    else
      echo "WARN: 'opencode plugin add' failed — install the superpowers plugin manually:"
      echo "      $SP_GUIDE"
    fi
  fi
fi

rc=0
for pair in "${PAIRS[@]}"; do
  src="${pair%%|*}"; rel="${pair##*|}"
  src_path="$SCRIPT_DIR/$src"
  dst_path="$DEST_BASE/$rel"
  if [[ ! -f "$src_path" ]]; then
    echo "ERROR: missing asset: $src_path" >&2
    rc=1; continue
  fi
  if [[ -e "$dst_path" ]] && [[ $FORCE -ne 1 ]]; then
    echo "ERROR: $dst_path already exists (use --force to back it up and overwrite)" >&2
    rc=1; continue
  fi
  if [[ -e "$dst_path" ]]; then
    bak="$dst_path.bak-$(date +%s)"
    cp "$dst_path" "$bak"
    echo "backed up: $dst_path -> $bak"
  fi
  mkdir -p "$(dirname "$dst_path")"
  cp "$src_path" "$dst_path"
  echo "installed: $dst_path"
done

# Optional: append the goal-wired flow block to the user's global AGENTS.md.
# Marker-scoped and idempotent: existing marker content is replaced in
# place; everything outside the markers is untouched. Write via temp+mv.
if [[ $WITH_FLOW -eq 1 ]]; then
  BLOCK="$SCRIPT_DIR/assets/flow-agents-block.md"
  AGENTS="${OPENGOAL_AGENTS_PATH:-$DEST_BASE/AGENTS.md}"
  if [[ ! -f "$BLOCK" ]]; then
    echo "ERROR: missing $BLOCK" >&2; rc=1
  else
    python3 - "$AGENTS" "$BLOCK" <<'PY'
import sys, os
agents, block = sys.argv[1], sys.argv[2]
BEGIN = "<!-- opengoal:flow BEGIN -->"
END = "<!-- opengoal:flow END -->"
b = open(block).read()
cur = open(agents).read() if os.path.exists(agents) else ""
nb, ne = cur.count(BEGIN), cur.count(END)
if nb != ne or nb > 1:
    if nb == 0 and ne == 0:
        pass  # fresh file - append below
    else:
        print(f"ERROR: malformed flow markers in {agents} "
              f"(BEGIN x{nb}, END x{ne}) - fix or remove them manually; "
              "nothing was written.", file=sys.stderr)
        raise SystemExit(1)
if nb == 1 and ne == 1:
    pre = cur.split(BEGIN, 1)[0]
    post = cur.split(END, 1)[1]
    # The block file already carries its own BEGIN/END markers - it IS the
    # marker region. Never re-wrap it. Strip exactly one seam newline from
    # post when the block already ends with one, so reruns are byte-stable.
    if b.endswith("\n") and post.startswith("\n"):
        post = post[1:]
    new = pre + b + post
    action = "replaced in"
else:
    sep = ("" if not cur else ("\n\n" if not cur.endswith("\n\n") else "\n"))
    new = cur + sep + b + ("" if b.endswith("\n") else "\n")
    action = "appended to"
tmp = agents + ".new"
open(tmp, "w").write(new)
os.replace(tmp, agents)
print(f"flow block: {action} {agents}")
PY
  fi
fi

if [[ $rc -ne 0 ]]; then
  echo "install: INCOMPLETE" >&2
  exit 1
fi

cat <<'EOF'

Next steps:
  1. Merge 04-flow-wiring.md into your global AGENTS.md
     (~/.config/opencode/AGENTS.md) to adopt the goal-wired workflow.
  2. Restart OpenCode (or /reload) so the skill and command are discovered.
  3. Verify: in any session, "@goal <objective>" mid-prompt arms the native
     loop (the goal indicator appears), and "/memo <name>" records the
     durable bullet.
EOF
echo "install: OK"
