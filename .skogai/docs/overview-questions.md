# SkogAI overview questions

Questions to the owner about where SkogAI is going, with the answers from 2026-12-12 in the owner's own words. The resulting order of work is in [the roadmap decision](../knowledge/decisions/roadmap-testable-setup-first.md).

## Status on 2026-12-12

- **Hub bootstrap.** All seven issues in the milestone (#7–#13) are closed, and `skogai doctor` has the checks. The clean-container run was not repeated for this page. [Bootstrap issues](https://github.com/skogai/skogai/issues?q=is%3Aissue+milestone%3A%22Hub+bootstrap%22)
- **CLI.** v0.4.1 is the latest release. [Releases](https://github.com/skogai/cli/releases)

## Your overview

**1. What are you building?** Walk me through one real task as you would like to do it, from opening a shell or starting an agent to getting a result. What should the hub, CLI, mail, and T3 each do along the way? What has the current roadmap missed or misunderstood?

**Your answer**

> t3+mail=communication in "skogai threads" used by all agents - not following "how the provider like it" but instead made for actual useability -- think "issue -> discussion -> implementation -> act on input/comments/newi information -> pull request" as being a thread which can have branches, different agents handing over state and procedures to other agents etc etc.

**2. What should work first?** The recorded order is bootstrap, CLI mail, hub as one command, then orchestration with herdr and work orders. Is that still the order you want? What would count as a useful first milestone on your own machine, and what can wait?

**Your answer**

> 1. bootstrap our enviroment to be a testable setup which we expect to work the same time - every time regardless of agent or use-case
> 2. create work-orders (like github issues) which takes the intention of the user/other agents and explain the why and what in such a way that it can be considered self-sustainable
> 3. get to a point where i, the user, are involved as little as possible

**3. Where should work live and how should it move?** The hub installs the CLI through Packslip and pins the submodule sources. CLI and Agentmail work currently has hub issues. Should the hub remain the backlog for cross-repo work, or should implementation issues and T3 threads live with their owning repos? Describe how you want a work order to go from issue to thread to PR, release, and hub pin update. Which steps should wait for you?

**Your answer**

> "t3" is currently the "implementation we are using for working with threads".
>
> research in the skogai-repos of old what "skogai/skogai", "skogai-core", "dash-skogai" and "dot-skogai" means and how it works

Research: [What the old skogai repos mean](research/old-skogai-repos.md).

## Bootstrap and doctor

The original plans put the fresh-machine guide first (hub #7), the checks in the CLI (#8–#12), and the rootless Podman proof last (#13). One thread reproduced missing hub config discovery in a T3 session. With the milestone closed on GitHub, the questions below focus on what you want bootstrap and doctor to guarantee going forward.

**4. What environments must bootstrap cover?** Is Linux/zsh the first supported setup? Which of desktop login, T3, Claude Code, SSH, and containers should work on day one? Should the clean-container run prove a usable CLI with a disposable age fixture, or is provisioning a real operator identity part of your definition of done?

**Your answer**

> it should be the absolute basics to have a workable environment from "wsl --install archlinux" or doing a fresh and clean "archinstaller"-setup on real hardware

**5. What does healthy mean?** Should an initialized detached checkout at the pinned commit pass, with branch drift handled by a separate sync command? Should `doctor --strict` require secret decryption and completion generation in every hub session, or only in the sessions that need them? The plans propose a scoped fixture to prove decryption and a separate interactive check to prove that Tab completion works.

**Your answer**

> that things are running as they are expected to

## Agent mail

**6. What is the first mail workflow you need?**

**Your answer**

> this is put on the back-burner in favor of "simple agent-to-agent"-markdown files in the repos that need it. to complex at this moment

## Original T3 plans

- Roadmap and CLI contract in [the decision records](../knowledge/decisions/) and [PROJECT.md](../../PROJECT.md).
- **Bootstrap** · [#7 Doc: fresh-machine setup, one step per reason](t3-thread://v2/62238dbe-cd63-4068-b3c0-37412c65c181/mcp:launch:1188c5eb4d972f1c54708c909d7464971dcbe062b21a7320e93402142e10ca1a) · [#8 doctor: mise reads .skogai/config/mise.toml](t3-thread://v2/62238dbe-cd63-4068-b3c0-37412c65c181/mcp:launch:1bd4ca0c9abfb25744f7453c9f5ff95ee17bfad42ca29118fca881fa576c0017) · [#9 doctor: mise version and installed tools](t3-thread://v2/62238dbe-cd63-4068-b3c0-37412c65c181/mcp:launch:7e73d8a2c480810a862f475d146bb0661d5f2f325bb64f74bddad0066e01723d) · [#10 doctor: submodules initialised and on their tracked branch](t3-thread://v2/62238dbe-cd63-4068-b3c0-37412c65c181/mcp:launch:7af16e57301ca0590ff023a385b4dab2d1896f0bc627e3412a4fbc34ef93ab84) · [#11 doctor: fnox age key present and secrets decryptable](t3-thread://v2/62238dbe-cd63-4068-b3c0-37412c65c181/mcp:launch:a9c713bd5bb579b6266209311e42e99805c445a13af217924a8f415fab9d13cd) · [#12 doctor: shell has mise activated and skogai completions](t3-thread://v2/62238dbe-cd63-4068-b3c0-37412c65c181/mcp:launch:5474aee4855dade8f8cb4e08251d80953eca1337788b8fe3d6482ab487a70001) · [#13 Prove bootstrap in a clean container](t3-thread://v2/62238dbe-cd63-4068-b3c0-37412c65c181/mcp:launch:59792c004a093212db52fb91c6d297d2b492349cceb1c7e6909dba09baecf5d8)
