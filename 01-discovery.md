# 01 — Discovery: how the goal mechanism was found

A reproducible method for uncovering undocumented OpenCode capabilities.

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

Found: the plugin definition, the Goal.State schema, the verdict enum, the
storage key scheme, and the full goal command handler (arming, pause,
resume, clear, limits).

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

Observed: goal state created (`status: active`), two synthetic messages
injected, the agent woke autonomously, performed the work, and the turn-end
reviewer judged the goal `complete` with an evidence-citing reason.

## Key lesson

Slash commands in OpenCode are server-side plugin registrations, not UI
decorations. Anything invokable in the TUI is usually reachable through
`POST /api/session/{sessionID}/command` — which makes every native command
available to the agent, even without a dedicated tool.
