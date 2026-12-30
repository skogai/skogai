---
name: no-anthropic-api-key
description: "skogix never wants to use an Anthropic API key; Claude runs on the Claude subscription, also through LiteLLM"
metadata:
  node_type: memory
  type: feedback
  originSessionId: ccbc679a-738f-4b2c-bba4-500852e158a9
  modified: 2026-12-30T17:25:10.881Z
---

Never suggest, request or configure an Anthropic API key (`ANTHROPIC_API_KEY`), in LiteLLM or anywhere else.

**Why:** skogix said on 2026-12-30: "i never want to touch a anthropic api key ever". No further reason given.
**How to apply:** Use the Claude subscription login instead. Through the LiteLLM gateway at `ai.skogai.se` that is `lite claude --subscription`; its `claude-*` route has no key on purpose. Do not report the missing key as a problem.
