---
name: "writing-studio-workspace"
description: "AI-assisted writing studio built in Notion + Google Drive for a friend's novel — setup state, architecture, and Notion MCP details"
---

## Purpose & context

- Skogix is a developer and self-described "AI guy" who takes on technical infrastructure roles — selecting tools, managing context, building pipelines — while domain experts handle their respective knowledge areas.
- This project is setting up an AI-assisted writing studio workspace for a friend, a writer with no AI experience.
- The friend is working on an adult epistolary novel with a two-voice correspondence structure.

## Current state

- The Notion-based writing studio workspace has been set up and confirmed complete via the Notion MCP integration.
- Architecture: Notion is the knowledge layer (story bible, character voice profiles, research wiki, chapter stubs, outline database); Google Drive is the manuscript layer (one Google Doc per chapter, linked to Notion).
- Notion is configured as an always-available MCP integration for Skogix.

## Key learnings & principles

- Skogix thinks in software development analogies when approaching new domains: story bible = README/spec, chapters = modules, scenes = functions, stubs = function signatures. This framing is productive for translating unfamiliar workflows into buildable systems.
- Context window management is mapped to familiar concepts: persistent project instructions = disk, per-session context = RAM. Research pools are treated as documentation layers fed selectively into sessions.
- Progressive disclosure as a narrative technique is understood through the lens of UX information architecture.
- For non-technical collaborators, the priority is a simple, universally accessible toolchain over a powerful but complex one.

## Tools & resources

- Notion MCP integration (`Notion:notion-create-pages`, `Notion:notion-create-database`, `Notion:notion-create-view`) — always-available integration.
- Notion MCP: root page creation must happen first; child pages require the parent's ID from the root creation response.
- Notion MCP: databases are created via CREATE TABLE-style schema syntax; rows are seeded immediately after, using the database ID as parent.
- Notion MCP: board views require both `data_source_id` (collection ID) and `database_id` separately.
- Writing Studio root page ID: `369d9ad9-db9d-8158-a584-fd92af985d9d`
- Chapter Outline database ID: `b2ff8d92-21a0-402d-bb37-943e5a7a453b`
- Google Drive is the manuscript layer (Google Docs per chapter).
- AI writing tools evaluated: Claude Projects, Sudowrite, NovelAI.
- Editing tools evaluated: ProWritingAid, Hemingway.
- Manuscript organization tools evaluated: Scrivener, Obsidian.
