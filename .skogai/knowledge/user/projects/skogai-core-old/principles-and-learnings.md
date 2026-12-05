---
name: "principles-and-learnings"
description: "Design philosophy, hard-won technical learnings, and Skogix's notation system — read before making design or tooling calls"
---

## Design philosophy

- Declarative and functional style strongly preferred over imperative/stateful approaches wherever possible.
- Subtractive design: start minimal, add complexity only when a concrete need arises — applies to configs, infrastructure, and tooling alike.
- Multi-user design is a core, non-negotiable requirement across all tooling and infrastructure.
- Configuration managed as infrastructure: everything in git, diffs as the audit trail, real changes committed (not left ephemeral). Commits are real checkpoints, not housekeeping.
- 20 years of accumulated personal dev environment conventions inform all decisions.

## Technical learnings

- Layering order matters: shell config is terminal-agnostic so it comes first; terminal before multiplexer, to avoid chasing rendering bugs that are actually terminal/multiplexer interaction issues.
- SkogAI context management pattern: preferred pattern is Claude emitting structured output strings that a backend parses and executes, keeping Claude's context clean — rather than Claude invoking tools and accumulating context directly.
- Cloudflare D1 metadata is stale: `d1_databases_list` table counts are unreliable (may show 0 for non-empty databases). Always follow up with a `sqlite_master` query via `d1_database_query` to verify actual contents.
- Notion table blocks are stored as native table block elements, not markdown pipe syntax — `old_str` targeting markdown pipe tables will fail. Row-level targeting is required for table updates.

## Skogix Notation system

- The `*` operator is a closure operator meaning "combination of identities regardless of their relationship" — not arithmetic multiplication.
- `[$bool * $bool] is [$bool]`.
- The evaluator recurses hundreds of definitions deep, terminating only when landing on an instantiated container (positive space/being), not a reference-expression.
