# Domain Docs

How the engineering skills should consume this repo's domain documentation when exploring the codebase.

This repo is **single-context**: one `GLOSSARY.md` at the root once the first term is resolved, and decisions in the root `DECISIONS.md`.

## Before exploring, read these

- **`GLOSSARY.md`** at the repo root.
- **`DECISIONS.md`** at the repo root: the settled choices. It takes the place of `docs/adr/`. When a skill says to read or write an ADR, use this file and add new entries at the bottom as `## <date> <title>`.

If any of these files don't exist, **proceed silently**. Don't flag their absence; don't suggest creating them upfront. The `/domain-modeling` skill (reached through the grilling flows, `/triage`, `/wayfinder`, and `/improve-architecture`, or directly) creates them lazily when terms or decisions actually get resolved.

## File structure

```
/
├── GLOSSARY.md
├── DECISIONS.md
└── docs -> .skogai/docs
```

## Use the glossary's vocabulary

When your output names a domain concept (in an issue title, a refactor proposal, a hypothesis, a test name), use the term as defined in `GLOSSARY.md`. Don't drift to synonyms the glossary explicitly avoids.

If the concept you need isn't in the glossary yet, that's a signal: either you're inventing language the project doesn't use (reconsider) or there's a real gap (note it for `/domain-modeling`).

## Flag decision conflicts

If your output contradicts an entry in `DECISIONS.md`, surface it explicitly rather than silently overriding:

> _Contradicts "2026-12-04 Agent mail identity", but worth reopening because…_
