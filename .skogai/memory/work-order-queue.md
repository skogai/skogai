---
name: work-order-queue
description: "The goal behind the small local agents: queue work orders and let 5+ machines work through them at night and on weekends"
metadata:
  type: project
---

Skogix wants work orders (prompt, own git worktree, PR, response back) that can be queued and run by 5+ machines on their downtime, nights and weekends. An earlier attempt was put on hold over this. Stated 2027-01-02.

**Why:** the small local models and the machines stand idle.

**How to apply:** build on `skogai task`, which already does issue, worktree, worker, PR and report. What is missing is a runner that picks ready tasks by itself in a time window, and a claim that two machines cannot both win (all use the same GitHub account, so the assignee does not settle it). Log triage (`skogai triage`) came first because it only reads.
