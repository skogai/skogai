---
name: no-anthropic-api-key
description: skogix never wants to use an Anthropic API key; never suggest or configure ANTHROPIC_API_KEY
metadata:
  node_type: memory
  type: feedback
  originSessionId: ccbc679a-738f-4b2c-bba4-500852e158a9
  modified: 2026-12-30T17:07:41.665Z
---

Never suggest, request or configure an Anthropic API key (`ANTHROPIC_API_KEY`), in LiteLLM or anywhere else.

**Why:** skogix said on 2026-12-30: "i never want to touch a anthropic api key ever". No further reason given.
**How to apply:** The LiteLLM gateway at `ai.skogai.se` has no Claude models on purpose; use its `chatgpt/*` and `ollama/*` models. Do not report the missing key as a problem.
