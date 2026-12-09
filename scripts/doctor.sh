#!/usr/bin/env bash
# doctor.sh — probe a live OpenCode server and report which documented
# goal-system mechanics hold on this version. Non-destructive: never arms
# goals, never answers asks, never writes the database.
#
# Usage: doctor.sh [sessionID]   (default: newest session in the db)
set -uo pipefail

DB="${OPENCODE_DB:-$HOME/.local/share/opencode/opencode.db}"
HEX_GOAL='%0067006f0061006c%'
pass=0; fail=0; skip=0

report() { # report PASS|FAIL|SKIP "name" "detail"
  case "$1" in
    PASS) pass=$((pass+1)); printf 'PASS  %-28s %s\n' "$2" "$3" ;;
    FAIL) fail=$((fail+1)); printf 'FAIL  %-28s %s\n' "$2" "$3" ;;
    SKIP) skip=$((skip+1)); printf 'SKIP  %-28s %s\n' "$2" "$3" ;;
  esac
}

# 1. CLI present
if command -v opencode >/dev/null 2>&1; then
  V="$(opencode --version 2>/dev/null || echo unknown)"
  SEMVER="$(printf '%s' "$V" | sed -E 's/.*v?([0-9]+\.[0-9]+\.[0-9]+).*/\1/')"
  case "$SEMVER" in
    2.[2-9].*|2.[1-9][0-9].*|3.*) report PASS "opencode version" "$SEMVER (native goal supported)" ;;
    *) report FAIL "opencode version" "$SEMVER (needs 2.2.1+ for the native goal)" ;;
  esac
else
  report SKIP "opencode version" "CLI not on PATH"
fi

# 2. sqlite db readable
if [[ -f "$DB" ]] && sqlite3 "$DB" "SELECT 1" >/dev/null 2>&1; then
  report PASS "sqlite kv readable" "$DB"
  DB_OK=1
else
  report SKIP "sqlite kv readable" "no database at $DB (OpenCode never ran?)"
  DB_OK=0
fi

# 3. pick a session
if [[ $# -ge 1 ]]; then
  SESSION="$1"
elif [[ $DB_OK -eq 1 ]]; then
  SESSION="$(sqlite3 "$DB" "SELECT id FROM session_v2 ORDER BY time_updated DESC LIMIT 1" 2>/dev/null)"
fi
if [[ -n "${SESSION:-}" ]]; then
  report PASS "session available" "$SESSION"
else
  report SKIP "session available" "no sessions found; route probes need one"
  SESSION=""
fi

# 3b. does the session actually exist? (bogus ids SKIP, not FAIL)
if [[ -n "${SESSION:-}" ]]; then
  MSG_OUT="$(opencode api get "/api/session/$SESSION" 2>&1 || true)"
  if printf '%s' "$MSG_OUT" | grep -q "SessionNotFoundError"; then
    report SKIP "session exists" "session not found: $SESSION"
    SESS_OK=0
  else
    report PASS "session exists" "$SESSION"
    SESS_OK=1
  fi
else
  SESS_OK=0
fi

# 4. session-command route (goal arming route exists server-side).
# Probe harmlessly with a MALFORMED payload: a live route answers with a
# structured 400 before any command lookup, and no command can run.
if [[ $SESS_OK -eq 1 ]]; then
  OUT="$(opencode api post "/api/session/$SESSION/command" --data '{not valid json' 2>&1)"
  case "$OUT" in
    *404*) report FAIL "session command route" "404 — route missing on this build" ;;
    *)     report PASS "session command route" "responds (payload rejected before any command runs)" ;;
  esac
else
  report SKIP "session command route" "no usable session to probe"
fi

# 5. permission list route
if [[ $SESS_OK -eq 1 ]]; then
  OUT="$(opencode api get "/api/session/$SESSION/permission" 2>&1)"
  case "$OUT" in
    *'"data"'*) report PASS "permission list route" "returns a data array" ;;
    *404*)      report FAIL "permission list route" "404 — pending asks unreadable" ;;
    *)          report FAIL "permission list route" "unexpected: ${OUT:0:80}" ;;
  esac
else
  report SKIP "permission list route" "no session to probe"
fi

# 6. form list route (user questions)
if [[ $SESS_OK -eq 1 ]]; then
  OUT="$(opencode api get "/api/session/$SESSION/form" 2>&1)"
  case "$OUT" in
    *'"data"'*) report PASS "form list route" "returns a data array" ;;
    *404*)      report FAIL "form list route" "404 — questions unreadable headless" ;;
    *)          report FAIL "form list route" "unexpected: ${OUT:0:80}" ;;
  esac
else
  report SKIP "form list route" "no session to probe"
fi

# 7. goal REST route must be ABSENT (documented: 404; state lives in kv)
if [[ $SESS_OK -eq 1 ]]; then
  OUT="$(opencode api get "/api/session/$SESSION/goal" 2>&1)"
  case "$OUT" in
    *404*) report PASS "goal REST absent (expected)" "404 as documented; state is in sqlite kv" ;;
    *)     report FAIL "goal REST absent (expected)" "route exists or changed — update the docs" ;;
  esac
else
  report SKIP "goal REST absent (expected)" "no session to probe"
fi

# 8. goal state decodable from kv
if [[ $DB_OK -eq 1 ]]; then
  if sqlite3 "$DB" "SELECT value FROM kv WHERE key LIKE '$HEX_GOAL%' LIMIT 1" 2>/dev/null | python3 -c "
import json,sys
try:
    d=json.loads(sys.stdin.read() or '{}')
    for k in ('id','objective','status'): assert k in d
except Exception:
    raise SystemExit(1)" 2>/dev/null; then
    report PASS "goal state decodable" "Goal.State shape intact (id, objective, status)"
  else
    # No goals armed anywhere is not a failure of the MECHANISM, only of data
    N="$(sqlite3 "$DB" "SELECT count(*) FROM kv WHERE key LIKE '$HEX_GOAL%'" 2>/dev/null)"
    if [[ "${N:-0}" == "0" ]]; then
      report SKIP "goal state decodable" "no goals armed on this machine yet"
    else
      report FAIL "goal state decodable" "goal rows exist but do not decode as Goal.State"
    fi
  fi
else
  report SKIP "goal state decodable" "db unavailable"
fi

echo "doctor: $pass/$((pass+fail)) probes passed ($skip skipped)"
[[ $fail -eq 0 ]]
