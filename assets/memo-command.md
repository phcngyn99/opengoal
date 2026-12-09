---
model: ashley/standard
---

# Set the goal

Turn the request into the session's standing goal and record it where the
project's agents will find it.

## Goal

$ARGUMENTS

## Instructions

1. **Resolve the target repo(s).** Ask only if ambiguous; otherwise infer
   from the goal text and the working directory. For the leather-nesting
   umbrella, each repo owns its own `MEMORY.md`.
2. **Write the goal, append-only.** Add one dated bullet to the target
   repo's `MEMORY.md` (create a `## Decision log`-style entry if the file
   has none) with the heading `YYYY-MM-DD (goal — <short name>):`.
   - One sentence stating the outcome, not the activity.
   - A numbered or checked step list: done steps ✅, pending ⬜.
   - Follow-on items explicitly marked "beyond this goal".
   - Never rewrite or delete earlier bullets — append.
3. **Keep it verifiable.** Every step must be checkable by a command
   (test run, build, endpoint probe) or an observable artifact.
4. **Do not start the work.** Setting the goal is this command's only
   action; report the recorded goal and stop.
5. If a goal for the same subject already exists as a pending bullet,
   replace only that bullet's text with the updated goal state (same date
   heading pattern) and leave all other history intact.

## Report format

```
Goal set: <short name>
Repo: <path>
Recorded at: <bullet heading in MEMORY.md>
Steps:
1. ✅/⬜ ...
```
