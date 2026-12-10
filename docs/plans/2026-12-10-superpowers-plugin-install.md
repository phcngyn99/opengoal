# superpowers plugin self-install Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** `install.sh --with-flow` installs obra/superpowers itself via
`opencode plugin add` (pinned v7.0.2) when no plugins entry exists, with
sandbox skip and warn-only fallback; README collapses to two steps;
CHANGELOG 1.6.0.

**Architecture:** the existing `--with-flow` detection block in `install.sh`
gains an action branch (the four-way decision in
`docs/design/2026-12-10-superpowers-plugin-install.md`); the old warn+link
block is kept verbatim as the failure path. CI gains a second smoke that
exercises the new decision logic network-free via the `OPENGOAL_CONFIG_DIR`
sandbox guard.

**Tech Stack:** bash (shellcheck-clean, `set -euo pipefail`), python3 (flow
block append, unchanged), OpenCode 2.4.3 CLI (`opencode plugin add`).

**Design doc:** `docs/design/2026-12-10-superpowers-plugin-install.md`

---

### Task 0: memo + arm the goal (flow wiring, before any code)

**Files:**
- Modify: `MEMORY.md`

**Step 1: record the memo bullet**

Replace the whole body of `MEMORY.md` (it keeps only the current goal) with:

```markdown
# opengoal - MEMORY

## Current goal

- 2026-12-10 — superpowers-plugin-install: `install.sh --with-flow` installs
  obra/superpowers itself via `opencode plugin add` (pinned v7.0.2) when no
  plugins entry exists; sandboxed installs skip; failure falls back to
  warn+guide. Verify: `OPENGOAL_CONFIG_DIR=$(mktemp -d) ./install.sh
  --with-flow` prints `SKIP: superpowers plugin install`; a rerun with
  `--force` on a configured machine prints `superpowers: already
  configured`; and `./scripts/ci-checks.sh` is all green including the new
  `--with-flow` smoke.
```

**Step 2: commit the memo with the design + plan docs**

```bash
git add MEMORY.md docs/design/2026-12-10-superpowers-plugin-install.md docs/plans/2026-12-10-superpowers-plugin-install.md
git commit -m "docs: design + plan + goal memo — superpowers plugin self-install"
```

**Step 3: arm the goal loop** (agent-armed, per 04-flow-wiring step 4)

```bash
opencode api post "/api/session/$OPENCODE_SESSION_ID/command" --data '{"name":"goal","text":"<FULL plan objective>"}'
```

The objective text (full budget, acceptance battery verbatim):

```
Implement the accepted design in docs/design/2026-12-10-superpowers-plugin-install.md and its plan docs/plans/2026-12-10-superpowers-plugin-install.md, task by task, with test-driven-development governing every step. Definition of done — every command below must have been run in the worktree .worktrees/superpowers-plugin-install with exactly the expected outcome, on branch feature/superpowers-plugin-install:
1. TDD order held: the failing --with-flow smoke was added and observed FAILING before install.sh was changed.
2. ./scripts/ci-checks.sh prints "ci-checks: all green" and includes a PASS line for "install --with-flow smoke (temp dir)".
3. OPENGOAL_CONFIG_DIR=$(mktemp -d) ./install.sh --with-flow prints "SKIP: superpowers plugin install (OPENGOAL_CONFIG_DIR sandboxed install)", writes opengoal:flow BEGIN/END markers into that temp AGENTS.md exactly once each, and never runs opencode plugin add.
4. On this machine (superpowers already configured) a plain ./install.sh --with-flow --force prints "superpowers: already configured (plugins entry found in ...)" and the rest of the install succeeds with "install: OK".
5. bash -n install.sh passes; shellcheck (if installed) reports no new findings.
6. README.md install is two steps (clone+run, /reload), keeps the plugin-not-skills-copy bullet, and demotes the upstream guide to fallback prose.
7. CHANGELOG.md has a [1.6.0] section documenting the self-install behavior, the sandbox skip, the fallback, and the coexistence note.
8. MEMORY.md bullet flipped only in the same action as the final verification, on the feature branch.
Boundaries: never delete or modify existing skills-only copies; never run opencode plugin add when OPENGOAL_CONFIG_DIR is set or an entry already exists; bare install.sh stays superpowers-free; no changes outside install.sh, scripts/ci-checks.sh, README.md, CHANGELOG.md, MEMORY.md and the two docs. The goal loop is the exit gate: work until the reviewer judges the FULL objective met on visible evidence.
```

---

### Task 1: failing test first — the `--with-flow` smoke

**Files:**
- Modify: `scripts/ci-checks.sh` (after check 7, before the final summary)

**Step 1: add the new check**

```bash
# 8. --with-flow smoke: flow block lands; plugin add skipped in sandbox
T2="$(mktemp -d)"
if OPENGOAL_CONFIG_DIR="$T2" ./install.sh --with-flow >"$T2/out.log" 2>&1 \
   && grep -q "opengoal:flow BEGIN" "$T2/AGENTS.md" \
   && grep -q "opengoal:flow END" "$T2/AGENTS.md" \
   && grep -c "opengoal:flow BEGIN" "$T2/AGENTS.md" | grep -q '^1$' \
   && grep -q "SKIP: superpowers plugin install" "$T2/out.log" \
   && ! grep -q "plugin add" "$T2/out.log"; then
  echo "PASS  install --with-flow smoke (temp dir)"
else
  echo "FAIL  install --with-flow smoke (temp dir)"; rc=1
fi
rm -rf "$T2"
```

**Step 2: run the suite, expect exactly one FAIL**

Run: `./scripts/ci-checks.sh`
Expected: `FAIL  install --with-flow smoke (temp dir)` — install.sh has no
`SKIP` line yet — everything else PASS, final line `ci-checks: FAILURES above`.

**Step 3: commit the failing test**

```bash
git add scripts/ci-checks.sh
git commit -m "test: --with-flow smoke — flow block + sandboxed plugin-add skip (red)"
```

---

### Task 2: implement the four-way decision in install.sh

**Files:**
- Modify: `install.sh:38-63` (the `--with-flow` superpowers block)

**Step 1: replace the block**

Replace the comment + block at lines 38-63 with:

```bash
# The --with-flow block directs obra/superpowers skills by name. Superpowers
# must be installed as a PLUGIN (a plugins entry in opencode.json(c)) — the
# plugin's bootstrap hook injects the using-superpowers skill into every
# request; a skills-only copy has no hook. When no entry is detected, install
# it via `opencode plugin add` (pinned v7.0.2 — the commit the vendored
# superpowers/ submodule pins). Skipped in OPENGOAL_CONFIG_DIR sandboxed
# installs (the CI smoke hook). A warning never aborts the install — same
# policy as the missing-CLI case.
if [[ $WITH_FLOW -eq 1 ]]; then
  SP_SPEC="superpowers@git+https://github.com/obra/superpowers.git#v7.0.2"
  SP_GUIDE="https://raw.githubusercontent.com/obra/superpowers/refs/heads/main/.opencode/INSTALL.md"
  sp_configured=0
  for cfg in "$DEST_BASE/opencode.jsonc" "$DEST_BASE/opencode.json"; do
    if grep -qs "superpowers" "$cfg"; then sp_configured=1; fi
  done
  if [[ $sp_configured -eq 1 ]]; then
    echo "superpowers: already configured (plugins entry found)"
  elif [[ -n "${OPENGOAL_CONFIG_DIR:-}" ]]; then
    echo "SKIP: superpowers plugin install (OPENGOAL_CONFIG_DIR sandboxed install)"
  elif ! command -v opencode >/dev/null 2>&1; then
    echo "WARN: opencode CLI not found — cannot install the superpowers plugin."
    echo "      Install it first: $SP_GUIDE"
  elif opencode plugin add "$SP_SPEC"; then
    echo "installed: superpowers plugin ($SP_SPEC)"
    sp_skills=0
    for s in brainstorming using-git-worktrees writing-plans executing-plans \
             test-driven-development requesting-code-review receiving-code-review \
             finishing-a-development-branch; do
      [[ -d "$DEST_BASE/skills/$s" ]] && sp_skills=1
    done
    if [[ $sp_skills -eq 1 ]]; then
      echo "NOTE: superpowers-named skills also exist in $DEST_BASE/skills —"
      echo "      OpenCode dedupes skill ids and those local copies win; the"
      echo "      plugin's bootstrap hook still loads. Nothing was removed."
    fi
  else
    echo "WARN: 'opencode plugin add' failed — install the superpowers plugin manually:"
    echo "      $SP_GUIDE"
  fi
fi
```

**Step 2: run the suite, expect all green**

Run: `./scripts/ci-checks.sh`
Expected: every line PASS, final line `ci-checks: all green`, including
`PASS  install --with-flow smoke (temp dir)`.

**Step 3: live "already configured" path on this machine**

Run: `./install.sh --with-flow --force` (real config, superpowers entry
present, assets already installed from the earlier run)
Expected: `superpowers: already configured (plugins entry found in ...)` —
the matched config file is named — plus backup lines for the three assets,
`flow block: replaced in ...AGENTS.md`, `install: OK`.

**Step 4: commit**

```bash
git add install.sh
git commit -m "feat: --with-flow installs superpowers via opencode plugin add (v7.0.2)"
```

---

### Task 3: README + CHANGELOG

**Files:**
- Modify: `README.md` (Install section, lines 22-44)
- Modify: `CHANGELOG.md` (new section above `## [1.5.2]`)

**Step 1: rewrite the Install section**

Replace steps 1-3 with the two-step form and the updated bullets:

```markdown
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
- The superpowers source is also vendored here as a submodule:
  `git submodule update --init superpowers`.
```

**Step 2: add the CHANGELOG section**

Above `## [1.5.2]`:

```markdown
## [1.6.0] - 2026-12-10

### Added

- `install.sh --with-flow` installs obra/superpowers itself when no plugins
  entry is detected: `opencode plugin add
  superpowers@git+https://github.com/obra/superpowers.git#v7.0.2` — the same
  commit the vendored `superpowers/` submodule pins. Skipped in
  `OPENGOAL_CONFIG_DIR` sandboxed installs; falls back to the warn +
  upstream-guide path when the CLI is missing or the add fails; notes
  (never deletes) when superpowers-named skills-only copies already exist —
  OpenCode dedupes and local copies win; the plugin's bootstrap hook still
  loads. The warn-never-aborts policy is unchanged.
- `ci-checks.sh`: second install smoke — `--with-flow` into a temp dir,
  asserting the flow block landed exactly once and the plugin add was
  skipped in the sandbox.

### Changed

- README: install is two steps — `./install.sh --with-flow` (now also
  installs the superpowers plugin) and `/reload`; the upstream install
  guide is the fallback, not a required manual step.
```

**Step 3: run the suite (changelog/tag consistency + README links)**

Run: `./scripts/ci-checks.sh`
Expected: all green; `PASS  newest changelog version 1.6.0 is in-flight (tag pending release)`.

**Step 4: commit**

```bash
git add README.md CHANGELOG.md
git commit -m "docs: install.sh installs the superpowers plugin; README two-step install"
```

---

### Task 4: final verification battery

Run all three, in order, from the worktree root:

1. `./scripts/ci-checks.sh` → `ci-checks: all green`
2. `OPENGOAL_CONFIG_DIR=$(mktemp -d) ./install.sh --with-flow` → contains
   `SKIP: superpowers plugin install` and `install: OK`; temp AGENTS.md
   contains the markers exactly once
3. `./install.sh --with-flow --force` (real config, assets already present)
   → contains `superpowers: already configured (plugins entry found)` and
   `install: OK`

**Step: flip the memo bullet**

In `MEMORY.md`, mark the bullet verified (append `- VERIFIED <date>` to the
bullet) in the same action as the final green run, on the feature branch.

```bash
git add MEMORY.md
git commit -m "chore: verify superpowers-plugin-install goal bullet"
```
