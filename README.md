# OpenCode Goal System — reusable knowledge base

Everything learned while wiring the OpenCode native goal feature
(`/goal`, v2.2.1+) into the superpowers workflow, so it can be reused
on any machine or project.

## The flow at a glance

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/goal-flow-dark.png">
  <img src="docs/goal-flow-light.png" alt="Goal-wired superpowers flow: plain prompt, brainstorming, worktree, plan, goal arming, loop-supervised TDD execution, turn-end reviewer, merge gate, archival housekeeping">
</picture>

The goal loop is the exit gate: the session cannot release itself — the
reviewer judges the full objective against visible evidence, every turn,
until it is honestly met. An interactive version of this diagram lives in
`.archify/workflow-goal-flow-simple/goal-flow.html` (open it locally —
exportable to PNG/SVG/WebM from its Export menu).

## Tooling

| Command | What it does |
|---|---|
| `install.sh [--force]` | Installs the `@goal` skill and `/memo` command into `~/.config/opencode/`, backing up existing files; warns on OpenCode < 2.2.1 |
| `scripts/ask-supervisor.sh` | Watches a session's pending permission asks and user questions; `auto` mode answers allowlisted asks with `decision: once` (never forms) |
| `scripts/doctor.sh` | Probes a live server: version, session-command route, permission/form routes, goal-REST absence, kv decodability — PASS/SKIP per mechanic |
| `scripts/ci-checks.sh` | The CI battery locally: syntax, changelog/tag consistency, README links, install smoke |
| `/goals` (from `assets/`) | Dashboard of every armed goal across sessions, read from the sqlite kv |

## Contents

| File | What it covers |
|---|---|
| `CHANGELOG.md` | release history of this knowledge base |
| `01-discovery.md` | How the mechanism was found: API probing, binary decoding — a reproducible method |
| `02-mechanism.md` | The `opencode.goal` plugin internals: states, routes, verdict schema, limits |
| `03-invocation.md` | Every way to arm/pause/resume/clear a goal: native `/goal`, `@goal` skill, API command |
| `04-flow-wiring.md` | The full workflow wiring (AGENTS.md §9.2) — goal-wired superpowers chain |
| `05-test-campaign.md` | 13 verification runs: defects found, fixes applied, results |
| `06-fork-execution.md` | Session forks as workers: test battery, supervision API (asks, questions, goal state), recommended rule |
| `assets/goal-SKILL.md` | The `@goal` skill, ready to install |
| `assets/memo-command.md` | The `/memo` durable goal-recorder command, ready to install |

## Quick start (arm a goal on any session)

```sh
opencode api post "/api/session/$OPENCODE_SESSION_ID/command" \
  --data '{"name":"goal","text":"<objective, max 4000 chars>"}'
```

Subcommands: `pause`, `resume`, `clear` — same route, same shape.

## Install (teammates)

```sh
git clone <this-repo-url>
cp opengoal/assets/goal-SKILL.md ~/.config/opencode/skills/goal/SKILL.md
cp opengoal/assets/memo-command.md ~/.config/opencode/commands/memo.md
# merge 04-flow-wiring.md into your global AGENTS.md (~/.config/opencode/AGENTS.md)
# restart OpenCode (or /reload) — the skill and command are discovered live
```

Verify: in any OpenCode session, `@goal <objective>` mid-prompt arms the
native loop (the `◎` indicator appears), and `/memo <name>` records the
durable bullet.

## The one-paragraph version

OpenCode v2.2.1+ ships a native session goal: `/goal <objective>` arms a
loop in which a reviewer checks every turn end against the objective and
forces continuation until it is met with visible evidence. The feature has
no agent-facing tool, but the same server-side command is reachable through
`POST /api/session/{sessionID}/command`, so an agent can arm it itself.
Pairing the native loop with a durable per-repo goal record (`MEMORY.md`)
and a standing instructions file (`AGENTS.md`) turns it into a complete,
self-arming, review-enforced workflow supervisor.

## Environment this was built and verified on

- OpenCode v2.4.3, macOS, TUI + headless
- superpowers plugin (obra/superpowers) for the workflow skills
- Version drift warning: docs describe newer permission formats than some
  binaries implement — verify against the running binary, not the docs
