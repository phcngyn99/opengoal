# 01 — Discovery: how the goal mechanism was found

**TL;DR —** Slash commands in OpenCode are server-side plugin registrations,
not UI decorations: anything invokable in the TUI is reachable through
`POST /api/session/{sessionID}/command` — including native commands with no
agent tool. The goal mechanism was found and armed through exactly that
route.

| Step | Action | What it proved |
|---|---|---|
| 1 · Dead ends | Tool catalog, published spec, prompting probe | No goal tool exists; no spec route; the agent only improvises (writes a `GOAL.md` checklist) — no native goal armed |
| 2 · Probe the live server | `opencode api get "/api/session/goal"` | A validation error naming `sessionID` proves the undocumented route is real |
| 3 · Decode the binary | `strings` + `grep "opencode.goal"` | Plugin definition, Goal.State schema, verdict enum, storage key scheme, full command handler (arm/pause/resume/clear/limits) |
| 4 · Delivery route | `POST /api/session/{id}/command` with `{name, text}` | The documented route invokes any registered command server-side |
| 5 · Live test | Arm `count 1 to 5, one number per line` | State created (`active`), two synthetics injected, agent woke autonomously, reviewer judged `complete` with an evidence-citing reason |

## Step 1 — Confirm the agent-facing dead ends

- Agent tool catalog (Code Mode `search`): no goal tool exists.
- Published API spec (`https://opencode.ai/docs/openapi.json`): no goal route.
- Behavioral proof: prompting "set your goal to X" makes the agent search,
  find nothing, and improvise (e.g. writing a `GOAL.md` checklist file).
  No native goal is armed.

## Step 2 — Probe the live server anyway

Published specs are curated subsets. Live routes can exist that the spec
omits:

```sh
opencode api get "/api/session/goal"
# → {"_tag":"InvalidRequestError","message":"Expected a string starting
#    with \"ses\"\n  at [\"sessionID\"]", ...}
```

A validation error that names expected parameters proves the route is real.

## Step 3 — Decode the binary

The CLI is a compiled bundle; its strings survive:

```sh
strings /path/to/opencode/binary > /tmp/oc_strings.txt
grep -n "opencode.goal" /tmp/oc_strings.txt
```

## Step 4 — Find the delivery route

The API exposes `POST /api/session/{sessionID}/command` (documented) whose
body is `{name, text}` — it invokes a registered command by name, server
side. The native goal command is registered by the plugin, so it is
invokable through the same route the TUI uses.

## Step 5 — Test on a live session

```sh
opencode api post "/api/session/$SES/command" \
  --data '{"name":"goal","text":"count from 1 to 5, one number per line"}'
```

## Key lesson

Slash commands in OpenCode are server-side plugin registrations, not UI
decorations. Anything invokable in the TUI is usually reachable through
`POST /api/session/{sessionID}/command` — which makes every native command
available to the agent, even without a dedicated tool.
