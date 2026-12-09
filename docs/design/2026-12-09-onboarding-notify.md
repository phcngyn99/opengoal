# Design - one-shot onboarding + cross-platform supervisor alerts

Date: 2026-12-09. Agreed in session: features 1+2 from the recommendation
table, with the Captain's constraint: DO NOT target macOS specifically -
notify backends must be cross-platform.

## 1. install.sh --with-flow

Appends the goal-wired workflow (04-flow-wiring.md, trimmed to the
standing-orders core) to $OPENGOAL_CONFIG_DIR/../AGENTS.md, i.e.
~/.config/opencode/AGENTS.md, inside marked BEGIN/END markers:

  <!-- opengoal:flow BEGIN --> ... <!-- opengoal:flow END -->

Idempotent: if markers exist, replace their content in place. Never
touches anything outside the markers. The appended block is the deployed
section 9.2 text from 04-flow-wiring.md, exported to
assets/flow-agents-block.md at packaging time (generated from
04-flow-wiring.md by scripts/update-flow-block.sh so it never drifts).

Flag --with-flow does the append; default install does not. After append,
print the path edited.

## 2. ask-supervisor.sh --notify

On any newly detected pending ask/question, emit a notification:

- default backend: portable terminal sequences
  - BEL (\\a) always
  - OSC 777 ; notify ; TITLE ; BODY ST (iTerm2, kitty, WezTerm)
  - OSC 9 ; BODY ST (Windows Terminal, rxvt)
  - emitted only when stdout is a TTY (no notifications piped into logs)
- --notify-cmd CMD: run CMD with TITLE and BODY as env vars
  NOTIFY_TITLE / NOTIFY_BODY (user plugs any native notifier command -
  notify-send, PowerShell toast, terminal bell wrappers, anything)
- dedupe: only notify once per pending request id (track seen ids)

## Non-goals
- No macOS-specific code paths.
- No daemon/auto-start.

## Testing
- install.sh: temp HOME + temp config dir; --with-flow appends between
  markers; second run idempotent (no duplicate block); block content
  matches assets/flow-agents-block.md; user content outside markers kept.
- update-flow-block.sh: regenerating produces identical file.
- ask-supervisor --notify: unit-level check of the notify helper output
  with NOTIFY_CMD (env capture); TTY-gating verified non-tty emits nothing.
