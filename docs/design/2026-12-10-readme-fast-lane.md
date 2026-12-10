# README fast lane — design record

Date: 2026-12-10 · Status: accepted · Branch: `feature/readme-10s`

## Understanding summary

- Restructure `README.md` into a tiered layout: a compressed scannable
  fast lane at the top, existing detail sections preserved below.
- A newcomer absorbs the full picture (what it is, install, arming,
  tooling, where docs live) in a 10-second skim.
- The 10s reader is a GitHub visitor deciding relevance; the detail
  reader is a teammate actually installing.
- Zero content loss: every fact in the current README survives somewhere.
- Non-goals: no new content beyond compression, no other files, docs
  table not trimmed.

## Assumptions

- "10 seconds" = skimming headings, bullets, bold, and tables — not
  full prose paragraphs.
- The flow diagram `<picture>` stays at the top as the fast lane's
  visual anchor.
- Prose in Install / Arm a goal is re-bulletized in place, not deleted.

## Decision log

| Decision | Alternatives | Why |
|---|---|---|
| Tiered "At a glance" table fast lane | all-bullets flatten; `<details>` accordions | matches the tiered choice; accordions hide content and render inconsistently; bullets lose hierarchy |
| Fast-lane cells are terse pointers, not full sentences | duplicate full facts in both lanes | prevents drift between the two copies |
| Detail prose converted to bullets | prose kept as-is | the owner chose "all current content, compressed" — compression applies to the detail lane too |

## Final design

New README order:

1. `# opengoal` + the existing one-line pitch (unchanged).
2. The dark/light `<picture>` diagram (unchanged).
3. `## At a glance` — one table, five rows, one line each:
   - **What** — native `/goal` wired into the superpowers workflow;
     self-arming, reviewer-enforced, self-archiving; 18 test runs,
     OpenCode 2.4.3.
   - **Install** — `./install.sh --with-flow` (needs superpowers first —
     see Install below).
   - **Arm** — `@goal <objective>` in any prompt (API path below).
   - **Tooling** — CodeGraph for graph-speed exploration (link).
   - **Docs** — pointer to the docs table below.
4. `## Install`, `## Arm a goal`, `## Recommended tooling`, `## Docs` —
   same roles and facts as today, prose re-bulletized.

The fast lane contains no prose paragraph longer than one line.
