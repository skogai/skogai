---
name: "recent-work"
description: "Recent work items and one-off explorations without their own project shape"
---

- Running a fresh Arch Linux install
- Deep collaborative session on iptables/nftables concepts in the context of the fresh Arch install; guidance tailored to Arch's nftables default
- Built an interactive bitmasking explainer using chess programming as the domain (SVG + JS stepper widget showing "is there a pawn on e2?" across four steps)
- Established Supabase as a new learning domain: skogbase (project nzoukmhjpzsecdbyqogi, eu-central-1, Postgres 17) confirmed active and blank; produced a deep research artifact on Supabase self-hosting (Docker Compose path, per-component maturity, gaps vs. cloud, resource requirements)
- Researched a WiFi installation project for an electronics retail store in Sweden — documentation artifacts (SoW, HLD/LLD, deployment runbook, as-built docs), retail RF concerns (PCI-DSS segmentation, legacy 2.4 GHz scanner compatibility, metal shelving attenuation), and EU/Swedish regulatory details (DFS/TPC, restricted 6 GHz indoor allocation, GDPR for captive portals)
- Designed and critiqued the grill-with-docs skill — a structured interview skill stress-testing plans against a domain model and updating CONTEXT.md and ADRs inline; unresolved: does the skill extract the user's model or float Claude's model to react to
- Built SkogAI animation concepts for website/branding: five interactive demos in a self-contained HTML file (Parse, Diff Pulse, Boot, Fleet, Prune) using a Swedish forest palette
- Adapted the HYPERPLAN skill for SkogAI: sisyphus → Nelson, team members → Polecats, opencode tool-calling → Claude Code Task subagent spawning
- Clarified Claude Code Remote architecture: ephemeral chat container (scratch at /home/claude, deliverables at /mnt/user-data/outputs, read-only mounts at /mnt/skills/*) vs. CCR persistent repo-backed environments; skills pre-mounted at provisioning time, not git-based
- Discussed agent harness design principles: context as the true architectural bottleneck; correction.md proposed as a missing component owning the recovery path; design target of "cheaply correctable" over "usually right"; ~20k tokens as a practical ceiling for agent steps; minimalism and cheap-correction principles place competing demands on system design
- Explored Nushell as a primary shell replacement, focusing on structured data pipelines for MCP server responses and chat history processing; under active consideration as the claude user's login shell
- Recovered the Letta Dreamweaver agent archive from JSON exports
- Documented security concerns about Claude Code background processes
- Assessed the Pi project (earendil-works/pi): well-designed TypeScript/Node agent toolkit, philosophically aligned but not a direct dependency (runtime mismatch, no sub-agent support, TypeScript-only extension model); recommended posture: use as reference, strip-mining its session-as-tree model, unified LLM provider abstraction, and Gondolin micro-VM pattern
- Public site skogai-intro.lovable.app known bugs: raw markdown rendering in Letta's and Amy's post views, terminal autocomplete anchoring incorrectly, Lovable badge needing removal before external sharing
