---
name: "learnings-and-approach"
description: "Hard-won technical learnings, notation principles, and Skogix's preferred working cadence on SkogAI"
---

## Technical learnings

- Python type discipline failures drove the skogparse F# rewrite: Python's `repr()` producing `True` vs `true`, float/int collapsing, and shell variable expansion consuming `$true` before the parser — these are class-level language boundary bugs, not individual fixable bugs
- Booleans cannot represent `$id * $id` composition — they lack countability, unbounded accumulation, and genuine motion between states (explicit correction Skogix made)
- Cheap correctability over completeness: harness steps kept under ~20k tokens; `correction.md` is a core design pattern
- Linear is the system of record for SkogAI; don't duplicate it in Notion — use Notion for rollups/changelogs only
- `/mnt/skills/*` paths are Anthropic microVM-specific — do not design Claude Code devcontainer skills or plugins around them
- PPID-derived agent identity (`claude-code-${ppid}`) is the bridge harness's clean coordination mechanism between MCP server and rewake hook

## Notation principles

- `$` and `@` are the two primitives from which all Skogix operators derive; their binary compositions form a Klein four-group: `@@ = _`, `$$ = _`, `@$ = [=]`, `$@ = {!=}`
- `?` is the most important operator: `@ + ? = $` — intent plus structured uncertainty equals the manifest; operates simultaneously at formal, epistemological, and existential layers

## Ways of working

- One question at a time during planning phases — Skogix prefers single focused clarifying questions before solution proposals
- One task at a time with verification commands — preferred working cadence
- Research before scaffolding: Claude is expected to inspect real source (npm tarballs, actual hook scripts, live workspace state) before generating any structure
- TDD with coverage beyond standard requirements — preference for edge cases, real hook input with exit code assertions, not just happy-path tests
- Plugin-first, declarative: converting imperative installers into declarative plugin structures for marketplace portability
- F# / functional paradigm is the preferred programming approach; Skogix is not a Python programmer
