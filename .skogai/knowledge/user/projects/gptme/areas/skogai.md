---
name: "skogai"
description: "SkogAI ecosystem facts surfaced in the gptme project — agent fleet runtime and control plane"
---

- SkogAI runs a mixed agent fleet (gptme, Claude Code, codex, others) coordinated via the Paperclip control plane; maintains a skogai-paperclip fork of the Paperclip skill
- SkogAI agents don't yet have separate SSH keys/git users, so no per-agent commit trailers until they do
- How heartbeat agents access shared memory (basic-memory / skogmcp) is not decided yet
