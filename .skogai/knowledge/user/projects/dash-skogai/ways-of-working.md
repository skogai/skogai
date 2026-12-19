---
name: "ways-of-working"
description: "How Skogix works on SkogAI — planning style, setup discipline — and the tools and repos in use"
---

## Approach and patterns

- Structured, incremental planning: Skogix prefers one clarifying question at a time before action, then deliberate execution
- Surface-by-surface capability mapping as a setup discipline — understanding what each Claude interaction surface (mobile chat, Claude Code Remote, Desktop Commander) can and cannot do before attempting work on it
- Logging known gaps and deferred decisions explicitly (e.g. `skogai-routing-todo.md`) rather than forcing resolution mid-session
- Schema validation is used actively as a quality gate during skill development

## Tools and resources

- Claude surfaces: claude.ai (web/mobile) for connectors, research, conversation; Claude Code Remote and Desktop Commander for filesystem/terminal work (require respective MCP servers to be live)
- Supabase MCP connector: accessed via `/supabase:supabase` skill path; tools include `list_projects`, `list_extensions`, `list_migrations`, `execute_sql`, `get_advisors`
- GitHub: `skogai` org; repos include `skogai/skogai` and `skogai/skills` (private — requires GitHub MCP connector enabled in session)
- skill-creator: `scripts/package_skill.py` used to package skills into `.skill` artifacts
