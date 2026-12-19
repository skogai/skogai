---
name: "overview"
description: "Purpose, philosophy, and current state of the lightweight LLM harness project"
---

## Purpose & philosophy

- Skogix is building a lightweight "harness" — minimalist scaffolding for running and evaluating LLM interactions
- Philosophical core: "prompt in -> prompt out" is the true underlying workflow for all LLMs, and scaffolding should preserve that simplicity rather than accumulate features
- Explicit anti-model: large, full-featured agentic tools; the goal is the leanest possible agentic loop, shell-first
- Build up only when concrete use cases demand it — structure should be pull-based rather than anticipatory
- The harness is designed to work alongside existing tools rather than replace them
- Skogix has a strong grounding in Domain-Driven Design and applies a "harness project" philosophy to software modeling broadly: domain models should be validated before they're allowed to propagate through a codebase, because load-bearing refactors remain expensive regardless of AI tooling availability

## Current state

- The harness project is scaffolded at `/home/claude/harness` as a working fallback
- The fallback was needed because the Basic Memory MCP connector (skogmcp) failed due to a misconfigured endpoint — it returns a web page instead of a valid MCP result
- A `PRINCIPLES.md` file exists in the project capturing decisions, philosophy, and current status
- Intended target once the connector is fixed: Basic Memory project named "harness" at `/home/skogix/skogharness`
- A proof-of-concept GitHub repository at `https://github.com/skogai/skogwork/tree/master` was logged as a reference to revisit but has not yet been reviewed

## On the horizon

- Fix the skogmcp Basic Memory MCP connector misconfiguration and migrate working state to `/home/skogix/skogharness`
- Review the skogwork GitHub repo — use `raw.githubusercontent.com` URLs for individual files, as GitHub blocks automated access to tree URLs

## Tools & resources

- Basic Memory MCP (skogmcp) — intended persistent memory store; currently misconfigured (endpoint returns HTML, not a valid MCP response)
- Sandbox filesystem at `/home/claude/harness` — active working fallback
- GitHub: `https://github.com/skogai/skogwork` — reference repo; access raw files via `raw.githubusercontent.com`

## Ways of working

- Skogix engages critically and directly — pushes back when reasoning doesn't hold, and expects substantive engagement rather than capitulation or surface agreement
- Technically confident communication style; brings domain context and challenges Claude's framing when warranted
- Prefers establishing philosophical/architectural foundations (e.g., `PRINCIPLES.md`) early in a project before building out
