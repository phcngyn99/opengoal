# 03 — Every way to arm and control a goal

**TL;DR —** Four paths: the TUI composer (`/goal` as first token only), the
API route (works anywhere), the `@goal` skill (mid-prompt), and `/memo` for
the durable record. Objectives are capped at 4000 characters; goal state is
read from sqlite, never REST.

| Path | Who/where | Key constraint |
|---|---|---|
| A · `/goal` composer command | Human, TUI | Recognized only as the FIRST token; mid-prompt `/goal` is plain text |
| B · API route | Agent or human, any shell | `POST /api/session/{id}/command`, `{name, text}`; `text` = objective or `pause`/`resume`/`clear` |
| C · `@goal` skill | Agent, mid-prompt | Skill must be advertised; carries a double-arm guard |
| D · `/memo` command | Both | Appends a dated bullet to the repo's `MEMORY.md`; the durable record |

## A. Human, TUI composer — native command

```
/goal <objective>          arm
/goal pause                pause
/goal resume               resume
/goal clear                clear (removes the goal)
```

Mid-prompt `/goal` is plain text and does nothing native.

## B. Agent or human, from a shell — the API route (works anywhere)

```sh
opencode api post "/api/session/$OPENCODE_SESSION_ID/command" \
  --data '{"name":"goal","text":"<objective>"}'

# subcommands: same route, text = pause | resume | clear
opencode api post "/api/session/$SES/command" --data '{"name":"goal","text":"pause"}'
opencode api post "/api/session/$SES/command" --data '{"name":"goal","text":"resume"}'
opencode api post "/api/session/$SES/command" --data '{"name":"goal","text":"clear"}'
```

- `$OPENCODE_SESSION_ID` is available as an env var inside the agent's shell.
- The objective is limited to 4000 characters.
- If the objective contains quotes, build the JSON with `python3 -c
  "import json, ..."` or write it to a temp file first. Note: `opencode api
  post` does not support curl-style `--data @file` (verified 2026-12-10,
  HTTP 400 "Expected a valid JSON body") — pass the body inline via
  `"$(cat file)"` instead.

## C. Agent, via the `@goal` skill (mid-prompt trigger)

A skill named `goal` (see `assets/goal-SKILL.md`) lets the user write
`@goal <objective>` anywhere in a prompt. The skill instructs the agent to
extract the objective, re-read it for contradictions, and arm via route B.

Requirements and guards:

- The skill must be **advertised** (no `opencode/autoinvoke: false`) — an
  unadvertised skill is invisible to the model, so `@goal` is ignored.
- The skill body must contain a double-arm guard: if a goal is already
  active, report it and ask before replacing. Arming replaces any existing
  goal state.

## D. The durable companion — `/memo` (custom command)

The native goal is session-scoped. For a durable per-repo record, a custom
command (`/memo`) appends a dated bullet to the repo's `MEMORY.md`:
outcome sentence, numbered verifiable steps, evidence as they flip,
deferred minors. Append-only.

Recommended pairing for feature work: `/memo` records the goal durably;
the native goal (armed by the agent) enforces it in-session.

## Reading goal state

REST does not expose it (`GET .../goal` is 404). Read the kv store:

```sh
sqlite3 ~/.local/share/opencode/opencode.db \
  "SELECT value FROM kv WHERE key LIKE '%goal%session%'"
# → Goal.State JSON (objective, status, rounds, reason, ...)
```

## Discipline rules (from the deployed AGENTS.md)

1. Never send `clear` on the agent's own initiative — self-release is
   forbidden. Clear only on the user's explicit word.
2. Re-read the objective for self-contradictions before arming.
3. Resume a paused goal only when the pause is understood, and report it.
4. An armed objective cannot be edited; change = clear + re-arm with
   explicit user intent.
