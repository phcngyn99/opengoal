# Plan - onboarding + notify

Design: docs/design/2026-12-09-onboarding-notify.md

## Task 1 - assets/flow-agents-block.md + scripts/update-flow-block.sh
- [ ] Extract the deployed workflow block into assets/flow-agents-block.md
- [ ] Generator script wraps it with markers; idempotent regeneration
- [ ] Commit; test: regenerate twice, diff stable

## Task 2 - install.sh --with-flow
- [ ] Append/replace marker block in AGENTS.md; idempotent; safe (temp+mv)
- [ ] Test: temp config dir; no markers -> appended; existing markers ->
      replaced, surrounding content intact; rerun -> byte-identical file
- [ ] Commit; flip step

## Task 3 - ask-supervisor.sh --notify
- [ ] notify_once() with BEL + OSC 777/9, TTY-gated; --notify-cmd hook
      with NOTIFY_TITLE/NOTIFY_BODY env; dedupe by request id
- [ ] Test: NOTIFY_CMD capture env; non-tty emits nothing; dedupe: same
      id twice -> one notify
- [ ] Commit; flip step

## Task 4 - docs + changelog + verify
- [ ] README one line each; CHANGELOG 1.5.0; ci-checks green
- [ ] Review subagent; fix verdict; merge to main; tag v1.5.0; archive
