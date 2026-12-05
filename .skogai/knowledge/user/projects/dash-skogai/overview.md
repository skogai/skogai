---
name: "overview"
description: "SkogAI project purpose, current state of skogai-routing and skogbase, and what's next"
---

- Skogix is building SkogAI, a personal AI ecosystem hosted under the `skogai` GitHub organization
- The project centers on structured agent guidance through a skill and routing framework
- Core work involves designing and maintaining skills — typed documents (routers, workflows, references, templates, scripts, lessons, patterns, decisions) — that organize how AI agents navigate tasks
- Skogix also maintains Supabase infrastructure (projects `SkogAI` and `skogbase`, both in eu-west-1) as part of the ecosystem's backend

## Current state

- The `skogai-routing` skill has been substantially developed: all eight document types are schema-defined, validators updated, and the skill packaged as `skogai-routing.skill`
- Known remaining gaps in `skogai-routing` (missing `type` in certain files, some references lacking frontmatter) were logged to `skogai-routing-todo.md` rather than resolved
- `skogbase` was initialized from Supabase's "Clippy" docs vector-search template
- `skogbase` has a security remediation checklist pending: RLS policies missing, mutable `search_path` on functions, `vector` extension in `public`, public execute grants on `rls_auto_enable()`
- Open architectural question for `skogbase`: build on the template or repurpose for the SkogAI ecosystem
- The `skogai/skills` repository is private and requires authenticated GitHub access — currently unresolved in chat sessions without the GitHub MCP connector explicitly enabled

## On the horizon

- Confirming removal candidates in `skogai-routing` (`create-gh-issue.sh`, `write-hook-tests.md`) — pending Skogix's decision
- Resolving `skogbase` security advisories and deciding on its architectural direction within SkogAI
- Enabling the GitHub MCP connector in relevant chat sessions to allow direct repo access
