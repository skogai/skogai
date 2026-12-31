---
type: decision
status: accepted
date: 2026-12-31
deciders: [skogix]
supersedes: []
superseded_by: []
concerns: []
---

# Remove Agent Hub

## Context

Skogix has always called `skogai/skogai` the hub. On 2026-12-13 a chat room and file-claim service for agents was added, a third-party project that happened to be called Agent Hub. It was little used, and `skogai hub` controlled it instead of the hub.

## Decision

Agent Hub goes. "Hub" means `skogai/skogai` and nothing else, see `GLOSSARY.md`.

## Consequences

- `skogai hub` and Agent Hub's settings for Claude Code, opencode and Cursor are gone from the hub. `skogai update` takes them out of each machine's settings.
- No file claims between agents: Claude Code no longer asks before an edit whether another agent has claimed the file. Nothing replaces it.
- `config/settings/cursor/base.json` is empty on purpose. Without a file for an agent, `skogai settings install` stops before it cleans any agent.
- The service itself is in `skogai/podman` (`agent-hub/`, and `hub-gate/`, which only serves it), with its public hostname in `skogai/cloudflare`. Removing those is separate work.
