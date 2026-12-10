# 06 — Fork execution: sessions as workers (tested, confirmed)

**TL;DR —** A session fork can carry a feature end to end: it inherits full
conversation context, runs under its own armed goal loop, and integrates via
git. Verified across 5 runs in 2 repos after the initial proof run. Default
stays in-session; fork only for high-uncertainty work.

OpenCode v2.4.3 session forks (`POST /api/session/{id}/fork`) can carry a
feature end to end — inheriting full conversation context, supervised by
their own armed goal loop, integrating via git. Verified across 5 runs in
2 repos after the initial proof run.

## Why fork beats subagent for execution

| | Subagent | Fork |
|---|---|---|
| Context | Rebuilt from the dispatch prompt — lossy | **Full conversation inherited** |
| Report-back | Automatic push to parent | None — pull only |
| Integration | Prose report | Real commits in the shared repo |
| Failure cost | Wasted spawn | Abandon the fork, parent untouched |
| Supervision | None by default | Re-arm the goal — the native loop watches it |

## Test battery (all PASS)

| Test | Proven |
|---|---|
| Zero-human run | Fork armed → TDD (RED proven) → review → merge → goal complete, no human input |
| Messy reality | Fork hit pyc merge friction, diagnosed and recovered; adapted a "doomed" objective (Decimal == float compares exact in Python) |
| Contradiction safety | Fork detected the impossible objective before writing code, asked via `question`, executed the user's amended decision, merged green |
| Parent isolation | Parent develop never corrupted; only legitimate merges landed |
| Boundary fork | `{"before":"<messageID>"}` → child gets truncated history (7 of 15 messages), fully functional |

## The supervision toolkit (all API-addressable)

A headless fork hangs on three things. All are detectable and answerable:

```sh
# 1. Permission asks — run froze, tool "running" with no process:
opencode api get  "/api/session/$F/permission"
opencode api post "/api/session/$F/permission/$REQ/reply" \
  --data '{"decision":"once"}'        # once | always | reject

# 2. User questions (question tool → forms):
opencode api get  "/api/session/$F/form"
opencode api post "/api/session/$F/form/$FRM/reply" \
  --data '{"answer":{"q0":"<chosen option value>"}}'

# 3. Goal state — NOT over REST (GET .../goal returns 404):
sqlite3 ~/.local/share/opencode/opencode.db \
  "SELECT value FROM kv WHERE key LIKE '%0067006f0061006c%$F%'"
```

## Mechanics learned the hard way

- A pending permission ask or pending question = `shell`/`question` tool
  stuck in `running` with no OS process behind it. Diagnose with the two
  GET routes above.
- `POST /api/session/{id}/interrupt` closes a hung run and auto-pauses the
  goal ("Stopped by the user") — understood-cause resume only.
- A steer message queued in `session_inbox` is never delivered to a dead
  run; after an interrupt, send a fresh `POST .../prompt`.
- Forks never report back. The parent learns via: git commits, the fork's
  goal state, pending asks/questions, or the user relaying.
- One executor at a time: parent conversational while the fork works in
  the shared repo; both executing simultaneously races.

## Recommended rule

Default stays in-session. For a high-uncertainty task the agent may fork,
re-arm the same objective on the fork, execute the risky approach there,
and integrate via git — reporting the fork's session ID to the user.
Never run parent and fork concurrently; never `clear` the parent's goal
to enable a fork. Watch for pending asks/questions and answer them (or
surface them to the user).
