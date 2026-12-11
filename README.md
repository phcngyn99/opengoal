# opengoal

Agent-armed goal loop for OpenCode: the native `/goal` feature, wired into
the superpowers workflow — self-arming, reviewer-enforced, self-archiving.
Proven across 19 test runs. Verified on OpenCode 2.4.3.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/goal-flow-dark.png">
  <img src="docs/goal-flow-light.png" alt="Goal-wired superpowers flow diagram">
</picture>

## At a glance

| | |
|---|---|
| **What** | Native `/goal` wired into the superpowers workflow — self-arming, reviewer-enforced, self-archiving. 19 test runs, OpenCode 2.4.3. |
| **Install** | 2 steps below |
| **Arm** | `@goal <objective>` in any prompt (API path below) |
| **Tooling** | [CodeGraph](https://github.com/colbymchenry/codegraph) for graph-speed exploration |
| **Docs** | full map in the table below |

## Install

1. Clone and run:

   ```sh
   git clone https://github.com/phcngyn99/opengoal && cd opengoal
   ./install.sh --with-flow  # superpowers plugin + @goal skill + /memo + /goals + the workflow in your AGENTS.md
   ```

2. `/reload` — the skill, commands and plugin are discovered live.

- `--with-flow` installs the [obra/superpowers](https://github.com/obra/superpowers)
  **plugin** itself via `opencode plugin add` (pinned v7.0.2) when no plugins
  entry exists yet, then appends the goal-wired workflow to your AGENTS.md.
- Install superpowers as a **plugin** (a `plugins` entry in `opencode.json(c)`),
  not a skills-only copy: the plugin's bootstrap hook injects the
  `using-superpowers` skill into every request — skill use encouraged every
  turn; a skills-only copy has no hook. If the `opencode` CLI is missing or
  the add fails, install.sh warns and points at the
  [upstream install guide](https://raw.githubusercontent.com/obra/superpowers/refs/heads/main/.opencode/INSTALL.md).
- The `@goal` skill and `/memo` + `/goals` commands are standalone and need
  nothing but OpenCode 2.2.1+.
- `flow-remind` — a compact workflow reminder card, installed to
  `~/.config/opencode/skills/flow-remind/`. Invoke it when a long session
  drifts from the flow or before resuming a paused goal. It is regenerated
  from `04-flow-wiring.md` by `scripts/update-flow-remind.sh` — never
  hand-edited, so it cannot drift from the docs.
- The superpowers source is also vendored here as a submodule:
  `git submodule update --init superpowers`.

## Arm a goal

```sh
opencode api post "/api/session/$OPENCODE_SESSION_ID/command" \
  --data '{"name":"goal","text":"<objective, max 4000 chars>"}'
```

- Or `@goal <objective>` anywhere in a prompt.
- A turn-end reviewer judges every turn against the objective
  (visible evidence only) and releases the session only when it is honestly met.

## Recommended tooling

| [CodeGraph](https://github.com/colbymchenry/codegraph) | |
|---|---|
| **What** | pre-indexed code knowledge graph MCP server — OpenCode supported, 100% local |
| **Why** | one `codegraph_explore` call returns symbols + call paths, replacing grep-and-read loops — fewer discovery tokens inside the goal loop |
| **Setup** | `codegraph install` once (wires OpenCode), then `codegraph init` per repository |

## Docs

| | |
|---|---|
| `01-discovery.md` | how the mechanism was found (API probe, binary decode) |
| `02-mechanism.md` | goal plugin internals: states, verdicts, fail-safes |
| `03-invocation.md` | every arming path: `/goal`, `@goal`, API |
| `04-flow-wiring.md` | the full workflow (merge this into your AGENTS.md) |
| `05-test-campaign.md` | 13-run verification campaign |
| `06-fork-execution.md` | session forks as workers + supervision API |
| `scripts/` | `ask-supervisor.sh` (watch pending asks/questions, auto-answer allowlisted, `--notify` alerts), `doctor.sh`, `ci-checks.sh` |
| `CHANGELOG.md` | release history |
