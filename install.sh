#!/usr/bin/env bash
# install.sh — install the opengoal assets into a user's OpenCode config.
# Usage: install.sh [--force]
#   Copies assets/goal-SKILL.md   -> ~/.config/opencode/skills/goal/SKILL.md
#          assets/memo-command.md -> ~/.config/opencode/commands/memo.md
#   Existing files are backed up to <name>.bak-<epoch> then overwritten.
#   Without --force, an existing target aborts with exit 1.
set -euo pipefail

FORCE=0
for arg in "$@"; do
  case "$arg" in
    --force) FORCE=1 ;;
    *) echo "unknown argument: $arg (usage: install.sh [--force])" >&2; exit 2 ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST_BASE="${OPENGOAL_CONFIG_DIR:-$HOME/.config/opencode}"
declare -a PAIRS=(
  "assets/goal-SKILL.md|skills/goal/SKILL.md"
  "assets/memo-command.md|commands/memo.md"
  "assets/goals-command.md|commands/goals.md"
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
