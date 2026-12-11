# 2026-12-11 — flow-remind skill

## Understanding summary

- **What**: a compact invocation skill, `flow-remind`, that restates the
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
| 1 | Name: `flow-remind` | goal-flow-remind, flow-card | User's pick; short, verb-like, sits naturally beside brainstorming/writing-plans |
| 2 | Card body extracted from `04-flow-wiring.md` by script | Hand-written card | The steps table + survival rules in 04 ARE the card content; extraction makes drift impossible and the card can't hallucinate a step |
| 3 | Generator `scripts/update-flow-remind.sh`, idempotent | Full YAML parser | The extraction is sed-range based; the card needs no nested YAML |
| 4 | Install via `install.sh` PAIRS, like goal/memo/goals | Separate installer | One-command teammate setup already exists |
| 5 | CI: asset-present + regeneration-idempotency + anchor checks | Nothing beyond shellcheck | The card must never silently drift from 04; the checks are the test |

## Final design

- `scripts/update-flow-remind.sh` — sed-extracts (a) the TL;DR steps table
  of 04 (`| Step |` through the blank line), (b) the `## Goal survival
  rules` section; assembles frontmatter (name `flow-remind`, description
  with the three invocation triggers), a one-line authority note, the two
  extracted sections, and a static fail-safe pointer to 02-mechanism.md
  (six fail-safes incl. sibling-boot pauses; resume understood pauses).
  Byte-stable on rerun.
- `assets/flow-remind-SKILL.md` — generated, committed.
- `install.sh` — PAIRS gains `assets/flow-remind-SKILL.md|skills/flow-remind/SKILL.md`.
- `ci-checks.sh` — the asset-present check covers the new asset; a new
  check runs the generator twice and asserts byte-identical output plus
  anchor greps (brainstorming, test-driven-development, finishing,
  Goal survival rules, 02-mechanism.md).
- Description (invocation triggers): "Use when the user asks for a workflow
  reminder, when a goal is active and the session appears to have drifted
  from the flow, or before resuming a paused goal."
