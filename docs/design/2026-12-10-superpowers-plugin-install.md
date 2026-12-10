# 2026-12-10 — superpowers plugin self-install in `install.sh`

## Understanding summary

- **What**: `install.sh --with-flow` stops being warn-only about superpowers.
  It notices superpowers is missing and installs it itself via
  `opencode plugin add "superpowers@git+https://github.com/obra/superpowers.git#v7.0.2"`.
  The README install collapses to two steps; the upstream guide becomes the
  fallback, not a required manual step. CHANGELOG gets 1.6.0.
- **Why**: the plugin carries the bootstrap hook that injects
  `using-superpowers` into every request — a skills-only copy has none — and
  today the user must hand-edit config to get it.
- **Who**: teammates onboarding with the repo's one-command install.
- **Constraints**: the existing "a warning never aborts the install" policy;
  idempotent reruns; the `OPENGOAL_CONFIG_DIR` test hook must never cause a
  real global install; nothing ever deleted.
- **Non-goals**: bare `install.sh` stays superpowers-free (recorded design,
  CHANGELOG 1.5.1); no removal of pre-existing skills-only copies; no
  unpinned spec.

## Assumptions

1. Plugin install lives under `--with-flow` only — where the warning lives
   today; bare install stays superpowers-free; the existing bare install
   smoke in CI is untouched and stays green.
2. Detection stays the existing grep of `opencode.json(c)` for
   "superpowers" — no new dependency on `opencode plugin list`.
3. If the `opencode` CLI is missing or `plugin add` fails (network, etc.):
   fall back to today's warn + upstream-guide link, and the install
   continues.
4. If already configured: skip `plugin add`, print `already configured`.
5. If skills-only copies exist while installing the plugin: print one
   informational note (OpenCode dedupes skill ids, local copies win, the
   plugin's bootstrap hook still loads) — no deletion. Managed setups
   (e.g. Ashley CI-generated skill copies) must not be touched.
6. Version: 1.6.0 (MINOR — new installer capability, not a flow-mechanism
   change).

## Decision log

| # | Decision | Alternatives | Why chosen |
|---|---|---|---|
| 1 | Installer performs the plugin install | Docs-only snippet in README | The plugin has the bootstrap hook (context every turn); warn-and-link left the user a hand-edit |
| 2 | Pin `#v7.0.2` | Unpinned (tracks main) | Same commit the vendored `superpowers/` submodule pins (22f0b46); the version the 18-run campaign tested; consistent with `autoupdate: false` culture. Unpin = edit the config entry. |
| 3 | `opencode plugin add` CLI | Hand-editing the JSONC plugins array | Atomic fetch+register+config-write; zero JSONC-parsing risk in bash/python; verified live on OpenCode 2.4.3 (`plugin list` resolves to 22f0b46) |
| 4 | Under `--with-flow` only | New flag; always-on | The warning lives there today; bare install stays superpowers-free (recorded design); CI smoke unaffected |
| 5 | Skip when `OPENGOAL_CONFIG_DIR` is set | Let it install | The var is the CI/test sandbox hook (`ci-checks.sh` #7); a redirected config dir must never trigger a real global `plugin add` |
| 6 | Skills-only copies: note, never delete | Back up + remove the copies | Copies may be managed/governed content (e.g. Ashley `ashleycode-generated` frontmatter); dedupe means the plugin adds only what is missing |
| 7 | Old warn+link block becomes the failure path | Delete it | Still the right guidance when the CLI is missing or the add fails. The block structure and warn-never-aborts semantics were kept; the two WARN message texts were rewritten (the old text referenced the removed `$missing` variable and the old detection wording) — not verbatim. |
| 8 | Add a `--with-flow` CI smoke | Rely on bash -n/shellcheck only | Directly exercises the new decision logic; network-free thanks to decision #5 |
| 9 | Version 1.6.0 | PATCH | MINOR: new installer capability, not a flow-mechanism change (per the corpus semver note in CHANGELOG.md) |
| 10 | Detection tightened post-review: grep `superpowers@` (not bare `superpowers`), sandbox guard checked first, matched config file echoed | Keep bare-substring detection | A comment-only "superpowers" mention in a config previously produced a false "already configured" — before the change that merely suppressed a warning, now it silently defeats the feature while claiming success. `superpowers@` matches every entry form `plugin add` writes without adding a dependency; the echoed file path makes any residual false positive diagnosable. Residual false negative, accepted: a hand-written plugins entry without `superpowers@` (e.g. a local path) goes undetected and a redundant `plugin add` may run — non-destructive, since install.sh never edits the config itself; worst case is a duplicate entry. |

## Final design

### `install.sh` (under `--with-flow` only) — decision order (as implemented; see decision #10)

1. **`OPENGOAL_CONFIG_DIR` set** → print
   `SKIP: superpowers plugin install (OPENGOAL_CONFIG_DIR sandboxed install)`.
   Checked first so sandboxed runs are deterministic regardless of config
   state.
2. **Already configured** (grep finds a plausible plugins entry —
   `superpowers@` — in `$DEST_BASE/opencode.jsonc` or `.json`) → print
   `superpowers: already configured (plugins entry found in <file>)`,
   naming the matched file.
3. **`opencode` CLI missing** → WARN + the tag-pinned upstream guide link.
4. **Otherwise** → `opencode plugin add "$SP_SPEC"`:
   - success → `installed: superpowers plugin ($SP_SPEC)`; then if any of
     the eight flow-skill names exist as directories in
     `$DEST_BASE/skills/`, print the informational coexistence note;
   - failure → WARN + upstream link (the failure path; its message text was
     rewritten from the pre-feature block, which referenced the removed
     `$missing` variable — see decision #7).

`SP_SPEC="superpowers@git+https://github.com/obra/superpowers.git#v7.0.2"`.
The warn-never-aborts policy is unchanged; only missing assets set `rc=1`.

### README

Install becomes two steps: (1) clone + `./install.sh --with-flow` (now also
installs the superpowers plugin), (2) `/reload`. The plugin-not-skills-copy
bullet stays as the why; the upstream guide link moves to fallback prose.

### CHANGELOG 1.6.0

Added: the self-install behavior (pin, sandbox skip, fallback, coexistence
note) and the second CI smoke. Changed: README install collapse.

### CI (`scripts/ci-checks.sh`)

Second smoke: `OPENGOAL_CONFIG_DIR="$T2" ./install.sh --with-flow` into a
temp dir, capturing output; PASS requires the flow `BEGIN`/`END` markers in
`$T2/AGENTS.md`, the `SKIP: superpowers plugin install` line in the output,
and no `plugin add` attempt. Network-free by decision #5.

### Failure matrix

| Condition | Behavior | Exit |
|---|---|---|
| Plugin entry already present | `already configured`, skip | 0 |
| `OPENGOAL_CONFIG_DIR` set | `SKIP (sandboxed)`, no network | 0 |
| `opencode` CLI missing | WARN + upstream link | unchanged |
| `plugin add` fails | WARN + upstream link (message text rewritten — decision #7) | unchanged |
| Success + skills-only copies exist | INFO note: dedupe, local copies win, hook loads | 0 |
| Success, clean | confirmation | 0 |
