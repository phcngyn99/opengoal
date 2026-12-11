# 2026-12-11 — super-flow skill

## Understanding summary

- **What**: a compact invocation skill, `super-flow`, that restates the
  goal-wired workflow on one card — the eight steps with their skills, the
  survival rules, and the fail-safe pointer.
- **Why**: the superpowers hook injects `using-superpowers` (skill
  discipline) every turn, but not the repo's specific 8-step flow. When a
  session runs long, the agent can lose the thread and improvise the
  process; invoking this skill re-anchors it. It is an anti-drift, anti-
  hallucination card, not a manual — 01-06 remain the authority.
- **Who**: any session in any repo where the flow block is deployed.
- **Non-goals**: no new workflow content; the card adds nothing the docs
  don't already say.

## Decision log

| # | Decision | Alternatives | Why |
|---|---|---|---|
| 1 | Name: `super-flow` | goal-super-flow, flow-card | User's pick; short, verb-like, sits naturally beside brainstorming/writing-plans |
| 2 | Card body extracted from `04-flow-wiring.md` by script | Hand-written card | The steps table + survival rules in 04 ARE the card content; extraction makes drift impossible and the card can't hallucinate a step |
| 3 | Generator `scripts/update-super-flow.sh`, idempotent | Full YAML parser | The extraction is sed-range based; the card needs no nested YAML |
| 4 | Install via `install.sh` PAIRS, like goal/memo/goals | Separate installer | One-command teammate setup already exists |
| 5 | CI: asset-present + regeneration-idempotency + anchor checks | Nothing beyond shellcheck | The card must never silently drift from 04; the checks are the test |
| 6 | The card deliberately includes BOTH the survival rules AND the goal housekeeping sections (post-review) | Survival rules only (original design) | Housekeeping (archive bullets, plan-doc moves at merge) is exactly what a long session forgets; the generator's range ends are exact headings (`## Goal housekeeping`, `## Reply style`), the empty-extraction guard fails loudly on structure changes, and CI anchors `MEMORY-archive` so content truncation is caught |
| 7 | Invocation contract (user request, 2026-12-11): explicit invocation binds the agent to the FULL flow — state the current step, execute every remaining step, wire the goal before building if none is armed, re-verify at step boundaries | Reminder stays a passive recap | The card's whole purpose is anti-drift; a recap can still be ignored, a contract cannot. Static wrapper text (not extracted from 04) because it is skill semantics, not flow content; CI anchors `Invocation contract` |

## Final design

- `scripts/update-super-flow.sh` — sed-extracts (a) the TL;DR steps table
  of 04 (`| Step |` through the blank line), (b) the `## Goal survival
  rules` section; assembles frontmatter (name `super-flow`, description
  with the three invocation triggers), a one-line authority note, the two
  extracted sections, and a static fail-safe pointer to 02-mechanism.md
  (six fail-safes incl. sibling-boot pauses; resume understood pauses).
  Byte-stable on rerun.
- `assets/super-flow-SKILL.md` — generated, committed.
- `install.sh` — PAIRS gains `assets/super-flow-SKILL.md|skills/super-flow/SKILL.md`.
- `ci-checks.sh` — the asset-present check covers the new asset; a new
  check runs the generator twice and asserts byte-identical output plus
  anchor greps (brainstorming, test-driven-development, finishing,
  Goal survival rules, 02-mechanism.md).
- Description (invocation triggers): "Use when the user asks for a workflow
  reminder, when a goal is active and the session appears to have drifted
  from the flow, or before resuming a paused goal."
