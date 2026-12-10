# README fast lane Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Restructure `README.md` into a tiered layout — scannable "At a glance" fast lane on top, all current content preserved in detail sections below — so a 10-second skim covers the full picture.

**Architecture:** Single-file rewrite of `README.md`. The fast lane is one table of five one-line rows; the four existing H2 sections keep their roles with prose converted to bullets. No facts added or removed.

**Tech Stack:** Markdown only. Verification = `scripts/ci-checks.sh` + a grep-based content-parity battery.

**Design record:** `docs/design/2026-12-10-readme-fast-lane.md`

---

### Task 1: Rewrite README with the fast lane

**Files:**
- Modify: `README.md` (full rewrite, all facts preserved)

**Step 1: Write the new README**

Replace the body after the `<picture>` block with, in order:

`## At a glance` — exactly this table:

```markdown
| | |
|---|---|
| **What** | Native `/goal` wired into the superpowers workflow — self-arming, reviewer-enforced, self-archiving. 18 test runs, OpenCode 2.4.3. |
| **Install** | `./install.sh --with-flow` (superpowers first — see below) |
| **Arm** | `@goal <objective>` in any prompt (API path below) |
| **Tooling** | [CodeGraph](https://github.com/colbymchenry/codegraph) for graph-speed exploration |
| **Docs** | full map in the table below |
```

Then the existing `## Install` section with its prose paragraph turned
into bullets (same facts: superpowers required for `--with-flow`,
install.sh warns when undetected, install-guide link, `@goal`/`/memo`/
`/goals` standalone on OpenCode 2.2.1+, submodule line). Then `## Arm a
goal` (code block unchanged; prose as two bullets: `@goal` anywhere in a
prompt; reviewer judges every turn on visible evidence and releases only
when honestly met). Then `## Recommended tooling` (unchanged bullet).
Then `## Docs` table unchanged.

**Step 2: Skim check**

Run: `awk '/^## At a glance/,/^## Install/' README.md | grep -c '^[^-|>#]'`
Expected: `0` prose lines in the fast lane (only table rows, blanks, heading).

### Task 2: Verify content parity + CI green

**Files:**
- Verify only: `README.md`

**Step 1: Parity battery — every fact greps**

```bash
for f in "goal loop for OpenCode" "self-arming" "18 test runs" "2.4.3" \
  "install.sh --with-flow" "obra/superpowers" "INSTALL.md" "2.2.1+" \
  "submodule update --init" "OPENCODE_SESSION_ID" "@goal" "visible evidence" \
  "colbymchenry/codegraph" "codegraph install" "codegraph init" \
  "01-discovery" "06-fork-execution" "ask-supervisor" "CHANGELOG.md"; do
  grep -q "$f" README.md || echo "MISSING: $f"
done
```
Expected: no `MISSING` lines.

**Step 2: CI**

Run: `./scripts/ci-checks.sh`
Expected: `ci-checks: all green` (includes "README image links resolve").

### Task 3: Commit

```bash
git add README.md docs/design/2026-12-10-readme-fast-lane.md docs/plans/2026-12-10-readme-fast-lane.md
git commit -m "docs: README fast lane — 10-second at-a-glance tiering"
```
Expected: commit created on `feature/readme-10s`; worktree clean.
