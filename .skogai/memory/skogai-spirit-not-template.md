---
name: skogai-spirit-not-template
description: "Old skogai-routing/skogai-runner docs carry the project's spirit, not a template; reuse the reasoning, never the mechanisms"
metadata:
  node_type: memory
  type: feedback
  originSessionId: b83e48d1-1e16-477c-bc3f-ea4b0f4227a4
  modified: 2026-11-30T12:59:06.200Z
---

The old skogai docs (skogai-routing: dash-skogai, dot-skogai, skogfences; skogai-runner: why, history, markdown-plus, design, plan, declarations) are **not a template** for the new system. Skogix changed approach on purpose, and new tools (mise, usage, fnox, skillshare) make a good implementation look very different.

**Why:** the reasoning and spirit still hold; the mechanisms (argc registry, bash runner, Podman staging, `.skogai` as a git submodule bootstrap, hand-built settings layering) were answers to gaps that newer tools now fill.

**How to apply:** when designing, cite a principle from the old docs (state is a diff on a base, ownership before writing, enforce by capability not text, one interface for humans and agents, trust existing systems, primitive first, immutable records) and then pick the *current* tool that satisfies it. Never port an old structure, file layout, or command just because it existed. Related: [[skogfences]], [[home-folder-bootstrap]], [[event-store]].
