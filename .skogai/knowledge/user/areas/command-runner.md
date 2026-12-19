---
name: "command-runner"
description: "Skogix's command runner / module system project, at spec-and-brainstorm stage; evaluating mise and usage"
---

- speccing/brainstorming a command runner project; goal is modularity and repo-wide connectivity across projects
- intent: install/copy modules to disk, each module becomes a subcommand of the runner; a module is a small program with its own runner, settings and scripts
- currently looking at mise and usage as tools for this
- best case: use mise as the heart of each module; host-vs-module config inheritance follows mise's behaviour
