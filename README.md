# opengoal

Agent-armed goal loop for OpenCode: the native `/goal` feature, wired into
the superpowers workflow — self-arming, reviewer-enforced, self-archiving.
Proven across 18 test runs. Verified on OpenCode 2.4.3.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/goal-flow-dark.png">
  <img src="docs/goal-flow-light.png" alt="Goal-wired superpowers flow diagram">
</picture>

## At a glance

| | |
|---|---|
| **What** | Native `/goal` wired into the superpowers workflow — self-arming, reviewer-enforced, self-archiving. 18 test runs, OpenCode 2.4.3. |
| **Install** | `./install.sh --with-flow` (superpowers first — see below) |
| **Arm** | `@goal <objective>` in any prompt (API path below) |
| **Tooling** | [CodeGraph](https://github.com/colbymchenry/codegraph) for graph-speed exploration |
| **Docs** | full map in the table below |

## Install

```sh
git clone https://github.com/phcngyn99/opengoal && cd opengoal
./install.sh --with-flow  # @goal skill + /memo + /goals + the workflow appended to your AGENTS.md
# then /reload
```

- `--with-flow` requires the [obra/superpowers](https://github.com/obra/superpowers)
  plugin installed first — the workflow block directs its skills
  ([OpenCode install guide](https://raw.githubusercontent.com/obra/superpowers/refs/heads/main/.opencode/INSTALL.md)).
- `install.sh` warns if it cannot detect either the plugin entry or the skills.
- The `@goal` skill and `/memo` + `/goals` commands are standalone and need
  nothing but OpenCode 2.2.1+.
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

- [CodeGraph](https://github.com/colbymchenry/codegraph) — pre-indexed code
  knowledge graph MCP server (OpenCode supported, 100% local). One
  `codegraph_explore` call returns the relevant symbols' source plus the
  call paths between them, replacing grep-and-read loops with a single
  round-trip — fewer tokens spent on discovery inside the goal loop, which
  leaves more of the budget for the work the reviewer judges. Run
  `codegraph install` to wire it into OpenCode, then `codegraph init` per
  repository.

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
