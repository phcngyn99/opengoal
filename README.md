# opengoal

Agent-armed goal loop for OpenCode: the native `/goal` feature, wired into
the superpowers workflow — self-arming, reviewer-enforced, self-archiving.
Proven across 18 test runs. Verified on OpenCode 2.4.3.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/goal-flow-dark.png">
  <img src="docs/goal-flow-light.png" alt="Goal-wired superpowers flow diagram">
</picture>

## Install

```sh
git clone https://github.com/phcngyn99/opengoal && cd opengoal
./install.sh --with-flow  # @goal skill + /memo + /goals + the workflow appended to your AGENTS.md
# then /reload
```

## Arm a goal

```sh
opencode api post "/api/session/$OPENCODE_SESSION_ID/command" \
  --data '{"name":"goal","text":"<objective, max 4000 chars>"}'
```

Or `@goal <objective>` anywhere in a prompt. A turn-end reviewer judges
every turn against the objective — visible evidence only — and releases
the session only when it is honestly met.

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
