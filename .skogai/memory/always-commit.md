---
name: always-commit
description: Commit finished work, merge it into master and release it without asking; no draft PRs left waiting
metadata:
  type: feedback
---

Skogix (2026-12-25): "always commit". Commit my own finished changes as part of the task, in whichever repo they are in.

Skogix (2026-12-25), after I left two finished draft PRs for them to merge: "please merge into master and release directly in the future". When the checks pass, merge into master and release myself, then run `skogai update` and verify.

**Why:** I ended a long session with notes and the todo list uncommitted and reported that as a leftover.
**How to apply:** commit only files I changed, never other sessions' work in the same checkout. Install or change things on the machines through the `skogai` CLI (`skogai update`, a module with an `install` verb) rather than one-off commands over [[hc-facts]].
