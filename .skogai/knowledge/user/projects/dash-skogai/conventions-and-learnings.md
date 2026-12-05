---
name: "conventions-and-learnings"
description: "Established SkogAI conventions (CLAUDE.md routing, schema rules) and hard-won findings about Claude surface capabilities"
---

## Skill and schema conventions

- `CLAUDE.md` convention: 99% of the time, `CLAUDE.md` should simply `@`-link the canonical entrypoint rather than duplicating content; a `## Routes` section is only added when a concrete second route is needed. Codified as `rule_7` in `references/claude-md-routing-rules.md`
- Schema format flexibility: XML tags, markdown headings, and code blocks are equivalent surface formats for named sections — semantic name matters, not format. `defs.schema.json`'s `kind` field reflects this as an enum of `[xml, heading, codeblock]`
- The `type` field on root `SKILL.md` is a mistake: Claude Code cannot handle it; omit from root files
- Skill templates without a `<template>` block should not carry `type: template` — validation will fail since their bodies model a different structure

## Surface capabilities

- Desktop Commander and Claude Code Remote are not bootstrappable from standard claude.ai chat (including mobile/web); their tools must be genuinely registered in the client — presence in the function list is the reliable diagnostic, not skill file accessibility
- Supabase status page (`status.supabase.com`) is the reliable source for live availability checks
- Desktop Commander MCP: `get_config` serves as a reliable liveness check for whether the DC server is actually responding
