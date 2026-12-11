# super-flow skill Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** ship the `super-flow` invocation skill — a compact, generated
card restating the goal-wired workflow, installed like the other assets.

**Architecture:** `scripts/update-super-flow.sh` sed-extracts the steps
table and survival rules from `04-flow-wiring.md` into
`assets/super-flow-SKILL.md` (idempotent, byte-stable); `install.sh`
installs it; CI enforces existence, idempotency, and content anchors.

**Tech Stack:** bash, sed, existing repo patterns (update-flow-block.sh).

**Design doc:** `docs/design/2026-12-11-super-flow.md`

---

### Task 1: failing CI checks (red)

**Files:** Modify `scripts/ci-checks.sh`

**Step 1:** add check 9 (`assets/super-flow-SKILL.md` present — extend the
assets loop) and check 12 (generator idempotency + anchors: run
`scripts/update-super-flow.sh` twice in a temp copy? No — the real tree;
regenerate, hash, regenerate again, compare hashes, and grep the card for
`brainstorming`, `test-driven-development`, `finishing-a-development-branch`,
`Goal survival rules`, `02-mechanism.md`).

**Step 2:** `./scripts/ci-checks.sh` → expect exactly the new checks FAIL
(missing asset, missing anchors).

**Step 3:** commit `test: super-flow asset + regeneration checks (red)`.

### Task 2: generator + asset (green)

**Files:** Create `scripts/update-super-flow.sh`,
`assets/super-flow-SKILL.md`; Modify `install.sh` (PAIRS entry).

**Step 1:** implement the generator per the design doc (sed ranges, front-
matter, fail-safe pointer).

**Step 2:** run it; run `install.sh --force` smoke? No — run
`OPENGOAL_CONFIG_DIR=$(mktemp -d) ./install.sh --force` and assert the
skill lands in the temp skills dir.

**Step 3:** `./scripts/ci-checks.sh` → all green.

**Step 4:** commit `feat: super-flow skill — generated card + install wiring`.

### Task 3: README + CHANGELOG

**Files:** Modify `README.md` (docs map + install bullet), `CHANGELOG.md`
(1.8.0).

**Step 1:** README: add the super-flow row/bullet (what it is, when to
invoke). CHANGELOG 1.8.0 Added: the skill, the generator, install wiring,
CI checks.

**Step 2:** `./scripts/ci-checks.sh` → all green. Commit
`docs: super-flow in README + CHANGELOG 1.8.0`.

### Task 4: verification battery

1. `./scripts/ci-checks.sh` → all green
2. `OPENGOAL_CONFIG_DIR=$(mktemp -d) ./install.sh --force` → skill installed
   in temp dir, `install: OK`
3. `scripts/update-super-flow.sh` twice → byte-identical (git status clean
   after both runs)
