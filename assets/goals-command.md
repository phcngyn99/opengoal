---
name: Goals Dashboard
description: List every armed session goal (status, rounds, objective) by reading the goal states from the OpenCode sqlite kv store. Use when the user asks for a goal overview, /goals, or what goals are active.
---

# Goals dashboard

Read-only. You are reporting the state of every native session goal on this
machine. Do not arm, pause, resume, or clear anything during this command.

## Step 1 — read the goal states

The goal plugin stores its state in the OpenCode sqlite database, keyed per
session (the hex fragment is `opencode.goal` utf-16 encoded):

```sh
sqlite3 ~/.local/share/opencode/opencode.db \
  "SELECT key, value FROM kv WHERE key LIKE '%0067006f0061006c%'"
```

Note: there is NO REST route for goal state (`GET /api/session/<id>/goal`
returns 404). The sqlite kv store is the only source. Never write to the
database.

## Step 2 — decode and present

Each matching `value` is a Goal.State JSON object. Decode with python3 and
present one row per goal:

| Session | Status | Rounds | Objective |
|---|---|---|---|
| `<sessionID>` | active/paused/complete | n | first ~60 chars |

- Order rows: `active` first, then `paused`, then `complete`.
- Include the `reason` field when a goal is `paused` (one line, trimmed).
- If no rows match, print exactly: `No goals found on this machine.`

## Step 3 — offer actions (do not execute)

After the table, offer at most one line: e.g. "resume or clear any of
these — say which". Rules from AGENTS.md still apply: `clear` only on the
user's explicit word; resume only when a pause is understood.

## Source-of-truth note

The database may not exist when OpenCode has never run on this machine —
report that plainly rather than erroring.
