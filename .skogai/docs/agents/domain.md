# Domain Docs

How the engineering skills should consume this repo's domain documentation when exploring the codebase.

This repo is **single-context**: one `GLOSSARY.md` at the root once the first term is resolved, and decisions in `.skogai/knowledge/decisions/`.

## Before exploring, read these

- **`GLOSSARY.md`** at the repo root.
- **`.skogai/knowledge/decisions/`**: the settled choices, one file each. It takes the place of `docs/adr/`. When a skill says to read or write an ADR, use `skogai decisions ls`, `show`, `new` and `supersede`.

If any of these files don't exist, **proceed silently**. Don't flag their absence; don't suggest creating them upfront. The `/domain-modeling` skill (reached through the grilling flows, `/triage`, `/wayfinder`, and `/improve-architecture`, or directly) creates them lazily when terms or decisions actually get resolved.

## File structure

```
/
├── GLOSSARY.md
├── .skogai/knowledge/decisions/
└── docs -> .skogai/docs
```

## Use the glossary's vocabulary

When your output names a domain concept (in an issue title, a refactor proposal, a hypothesis, a test name), use the term as defined in `GLOSSARY.md`. Don't drift to synonyms the glossary explicitly avoids.

If the concept you need isn't in the glossary yet, that's a signal: either you're inventing language the project doesn't use (reconsider) or there's a real gap (note it for `/domain-modeling`).

## Flag decision conflicts

If your output contradicts a decision record, surface it explicitly rather than silently overriding:

> _Contradicts `agent-mail-identity` (2026-12-04), but worth reopening because…_
