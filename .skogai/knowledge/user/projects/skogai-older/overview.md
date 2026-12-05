---
name: "overview"
description: "SkogAI agent ecosystem — purpose, components, integrations, tooling, and current state of work in motion"
---

## Purpose and scope

- Skogix is building a personal AI agent ecosystem called SkogAI — a multi-agent, plugin-driven architecture centered on autonomous operation, tool integration, and a custom formal notation system
- The project spans three dimensions: agent orchestration (harness engineering, MCP integration, NATS.io messaging), tooling infrastructure (CLI tools, plugins, hooks, devcontainer configuration), and a formal/philosophical project (Skogix notation) underpinning the system's conceptual architecture

## Components

- SkogAI — the main agent ecosystem; Linear is the system of record (team prefix `SKO-xxx`), Slack for communication (`#skogai`, `#dot-skogai`, `#all-skogai`), Notion as a lightweight rollup target
- dot-skogai / dash-skogai — supporting project directories on the local Linux system at `/home/skogix/`
- Skogix notation — a personal formal system of eleven (now twelve) ASCII operators mapping simultaneously onto phenomenology, category theory, type theory, and programming paradigms; the twelfth operator `?` (structured uncertainty) is the conceptual culmination, expressed as `@ + ? = $`
- skogcli / skogparse — CLI tooling for kv-store config and notation parsing; skogparse is being rewritten from Python to F#
- Amy, Goose, and Dot are named agent entities within the ecosystem
- Bridge harness — integration layer using `@cocodrino/bridge-harness` (TypeScript/NATS.io) for bidirectional Claude Code ↔ Pi agent communication

## Tools and environment

- Local environment: Linux system, username `skogix`, project dirs at `/home/skogix/{skogai,dash-skogai,dot-skogai}`
- MCP tool scopes: `bash_tool` runs inside Claude's own sandbox container (home `/root`); `Filesystem` and `Desktop Commander` tools access the local machine restricted to the three `/home/skogix/` project dirs
- Desktop Commander `[NOT_FOUND]` means a path is outside configured allowed-directory scope, not necessarily absent from the system
- Linear (team: SkogAI, prefix SKO-xxx), Slack (`#skogai`, `#dot-skogai`, `#all-skogai`), Notion (currently empty)
- NATS.io — message transport for agent communication
- `@cocodrino/bridge-harness` (npm, TypeScript) — NATS bridge between Claude Code and Pi agents
- Claude Code devcontainer: reference implementation in `anthropics/claude-code`; Dev Container Feature at `ghcr.io/anthropics/devcontainer-features/claude-code`
- F# toolchain: parser combinators, discriminated unions (`Expr`, `Literal`, `GroupKind`), `Result<'a>` / `Parser<'T>` types
- OpenSpec — change management workflow tooling used in the ecosystem
- Basic Memory — knowledge capture tool (not always connected; fallback to local file creation when unavailable)

## Current state (verify freshness)

- Linear ↔ Slack integration is partially live: `#dot-skogai` already receives Linear bot updates; next step is either inspecting what's currently posting there or designing the Notion rollup layer
- Notion workspace is essentially empty — no SkogAI content migrated yet; best used as a lightweight changelog rather than a duplicate tracker
- Claude Code devcontainer architecture has been deeply researched; clarification established that `/mnt/skills/public`, `/mnt/skills/user`, `/mnt/user-data` are Anthropic-managed microVM paths, not present in the Claude Code devcontainer — skills there are plain filesystem directories
- MCP integration for the harness is in early planning: the harness should expose its own tools *as* an MCP server (not consume external ones); the process topology question (per-session stdio bridge vs. standalone endpoint) was open at last check
- skogai-plugin scaffold for `@cocodrino/bridge-harness` was completed, including manifest, MCP registration, hooks, skill doc, and helper scripts
- Flagged integration concerns for the scaffold: MCP server key must remain `bridge-harness`, `BRIDGE_NATS_URL` must never be empty, `npm install` must be run manually via `scripts/install.sh`
- Hook/TDD work was initiated using `/skill-creator` with real example hooks (`validate-write.sh`, `validate-bash.sh`, `load-context.sh`) as foundations; clarifying questions were posed but not yet answered

## On the horizon

- Completing Notion rollup/changelog design as the third integration leg (Linear → Slack + Notion)
- Resolving MCP server process topology for the harness
- Continuing or completing the hook TDD implementation session
- F# rewrite of skogparse — ongoing; F# discriminated unions and parser combinators are the chosen approach
- Potential expansion of the Skogix notation interactive web series (three parts built so far)
