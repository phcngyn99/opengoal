#!/usr/bin/env bash
# ask-supervisor.sh — supervise a (possibly headless) OpenCode session's
# pending interruption surfaces: permission asks and user questions.
#
# Proven mechanics (see 06-fork-execution.md):
#   GET /api/session/<id>/permission         -> pending permission asks
#   POST /api/session/<id>/permission/<req>/reply {"decision": once|always|reject}
#   GET /api/session/<id>/form               -> pending questions (forms)
#   POST /api/session/<id>/form/<frm>/reply  {"answer": {"<key>": "<value>"}}
#
# Usage: ask-supervisor.sh [once|watch|auto] <sessionID> [options]
#   once   single check: print pending counts and details, exit
#          0 = nothing pending, 3 = something pending, 4 = error
#   watch  poll every --interval seconds until --timeout elapses
#          (default 15s interval, 86400s timeout); exit 4 on error,
#          3 the moment something pends, 0 on clean timeout
#   auto   like watch, but answer permission asks whose EVERY resource
#          matches the allowlist file (--allowlist, one regex per line)
#          with decision "once". Forms are NEVER auto-answered.
#   --notify        desktop-alert via portable terminal sequences on new
#                   pending items in ANY mode (BEL + OSC 777/9; TTY only,
#                   never piped)
#   --notify-cmd C  run C (via sh -c, may carry flags; quote the env vars)
#                   with NOTIFY_TITLE / NOTIFY_BODY set, in ANY mode
set -euo pipefail

MODE="${1:-}"; SESSION="${2:-}"
shift 2 2>/dev/null || { usage() { sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'; }; usage >&2; exit 2; }

INTERVAL=15; TIMEOUT=86400; ALLOWLIST=""; NOTIFY_CMD=""; NOTIFY=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --interval) INTERVAL="$2"; shift 2 ;;
    --timeout)  TIMEOUT="$2"; shift 2 ;;
    --allowlist) ALLOWLIST="$2"; shift 2 ;;
    --notify-cmd) NOTIFY_CMD="$2"; shift 2 ;;
    --notify) NOTIFY=1; shift ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
done

[[ -n "$MODE" && -n "$SESSION" ]] || { echo "usage: ask-supervisor.sh [once|watch|auto] <sessionID> [--interval S] [--timeout S] [--allowlist FILE]" >&2; exit 2; }
case "$MODE" in once|watch|auto) ;; *) echo "unknown mode: $MODE" >&2; exit 2 ;; esac
[[ "$SESSION" == ses_* ]] || { echo "session id must start with ses_" >&2; exit 2; }

api_get() { opencode api get "/api/session/$SESSION/$1" 2>/dev/null; }
api_post() { opencode api post "/api/session/$SESSION/$1" --data "$2" 2>/dev/null; }

# count rows of a route's data array; error (route missing etc.) -> echo -1
pending_count() {
  local out
  out="$(api_get "$1")" || { echo -1; return; }
  python3 -c "
import json,sys
try:
    d=json.loads(sys.stdin.read())
    data=d.get('data',[]) if isinstance(d,dict) else []
    print(len(data) if isinstance(data,list) else 0)
except Exception:
    print(-1)
" <<<"$out"
}

pending_detail() {
  local out
  out="$(api_get "$1")" || return 1
  python3 -c "
import json,sys
try:
    d=json.loads(sys.stdin.read())
    for r in (d.get('data') or []):
        if 'resources' in r:
            print('ASK', r.get('id'), '|', '; '.join(r.get('resources') or []))
        else:
            fields=r.get('fields') or []
            q=fields[0].get('title','?') if fields else '?'
            print('QUESTION', r.get('id'), '|', q)
except Exception as e:
    print('parse-error', e)
" <<<"$out"
}

auto_answer() {
  [[ -n "$ALLOWLIST" && -f "$ALLOWLIST" ]] || return 0
  local out
  out="$(api_get permission)" || return 0
  printf '%s' "$out" | python3 -c '
import json,sys,re
allow=[l.rstrip("\n") for l in open(sys.argv[1]) if l.strip() and not l.startswith("#")]
try:
    d=json.loads(sys.stdin.read())
except Exception:
    raise SystemExit
# An ask covers the WHOLE shell command (resources = extracted subcommands),
# and one decision approves all of them. Answer only when EVERY resource
# matches the allowlist - one unlisted subcommand means no answer.
for r in (d.get("data") or []):
    res=r.get("resources") or []
    if res and all(any(re.search(p,x) for p in allow) for x in res):
        print(r["id"])
' "$ALLOWLIST"
}

answered=0
NOTIFIED_LIST=""   # |id1|id2|... — bash 3.2-safe (no associative arrays)

# notify_once ID TITLE BODY — cross-platform, no OS-specific binaries.
#   default: BEL + OSC 777/9 desktop-notification sequences (iTerm2, kitty,
#   WezTerm, Windows Terminal, rxvt), emitted ONLY when stdout is a TTY.
#   --notify-cmd CMD: CMD runs with NOTIFY_TITLE / NOTIFY_BODY in env —
#   plug any OS's native notifier (notify-send, PowerShell toast, etc.).
notify_once() {
  local id="$1" title="$2" body="$3"
  case "$NOTIFIED_LIST" in *"|$id|"*) return 1 ;; esac
  NOTIFIED_LIST="$NOTIFIED_LIST|$id|"
  if [[ -n "$NOTIFY_CMD" ]]; then
    # sh -c so the command string can carry its own arguments/flags;
    # quote $NOTIFY_TITLE / $NOTIFY_BODY inside the command string.
    NOTIFY_TITLE="$title" NOTIFY_BODY="$body" sh -c "$NOTIFY_CMD" &
    return 0
  fi
  if [[ -t 1 ]]; then
    printf '\a'
    printf '\033]777;notify;%s;%s\007' "$title" "$body"
    printf '\033]9;%s\007' "$body"
  fi
  return 0
}

notify_from_detail() {
  local detail="$1" line id text
  [[ -n "$detail" && ( "$NOTIFY" -eq 1 || -n "$NOTIFY_CMD" ) ]] || return 0
  while IFS= read -r line; do
    [[ -z "$line" ]] && continue
    id="$(printf '%s' "$line" | awk '{print $2}')"
    text="${line#*| }"
    notify_once "$id" "opengoal: session needs attention" "$text"
  done <<< "$detail"
  return 0
}
check_once() {
  local p q
  p="$(pending_count permission)"; q="$(pending_count form)"
  if [[ "$p" == "-1" || "$q" == "-1" ]]; then
    echo "error: session route unreachable (session gone, or server down)"
    return 4
  fi
  if [[ "$MODE" != "auto" || "$p" != "0" ]]; then
    echo "pending: $p ask(s), $q question(s)"
  fi
  local detail
  detail="$(pending_detail permission; pending_detail form)" || detail=""
  [[ -n "$detail" ]] && printf '%s\n' "$detail"
  notify_from_detail "$detail"
  if [[ "$MODE" == "auto" && "$p" != "0" ]]; then
    local ids
    ids="$(auto_answer)" || ids=""
    for id in $ids; do
      if api_post "permission/$id/reply" '{"decision":"once"}'; then
        echo "answered ask $id with decision=once (allowlist match)"
        answered=$((answered+1))
      else
        echo "WARN: reply to $id failed"
      fi
    done
  fi
  [[ "$p" == "0" && "$q" == "0" ]]
}

case "$MODE" in
  once)
    p="$(pending_count permission)"; q="$(pending_count form)"
    if [[ "$p" == "-1" || "$q" == "-1" ]]; then
      echo "error: session route unreachable (session gone, or server down)"
      exit 4
    fi
    echo "pending: $p ask(s), $q question(s)"
    detail="$(pending_detail permission; pending_detail form)" || detail=""
    [[ -n "$detail" ]] && printf '%s\n' "$detail"
    notify_from_detail "$detail"
    if [[ "$p" == "0" && "$q" == "0" ]]; then
      echo "clear: nothing pending"; exit 0
    else
      exit 3
    fi
    ;;
  watch)
    deadline=$(( $(date +%s) + TIMEOUT ))
    while :; do
      pc="$(pending_count permission)"; qc="$(pending_count form)"
      if [[ "$pc" == "-1" || "$qc" == "-1" ]]; then echo "error: route unreachable"; exit 4; fi
      if [[ "$pc" != "0" || "$qc" != "0" ]]; then
        echo "pending: $pc ask(s), $qc question(s)"
        detail="$(pending_detail permission; pending_detail form)" || detail=""
        [[ -n "$detail" ]] && printf '%s\n' "$detail"
        notify_from_detail "$detail"
        echo "attention needed (watch mode does not answer; use auto)"
        exit 3
      fi
      [[ "$(date +%s)" -ge "$deadline" ]] && { echo "timeout after ${TIMEOUT}s: nothing pending"; exit 0; }
      sleep "$INTERVAL"
    done
    ;;
  auto)
    deadline=$(( $(date +%s) + TIMEOUT ))
    while :; do
      pc="$(pending_count permission)"; qc="$(pending_count form)"
      if [[ "$pc" == "-1" || "$qc" == "-1" ]]; then echo "error: route unreachable"; exit 4; fi
      check_once || true
      [[ "$(date +%s)" -ge "$deadline" ]] && { echo "timeout after ${TIMEOUT}s (answered $answered ask(s))"; exit 0; }
      sleep "$INTERVAL"
    done
    ;;
esac
