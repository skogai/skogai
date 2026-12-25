---
name: podman-repo-workstation-only
description: the skogai/podman quadlet repo currently runs only on skogix-workstation
metadata:
  type: project
---

As of 2026-12-25 Skogix says the podman repo (`~/.config/containers/systemd`) runs only on `skogix-workstation`.

**Why:** its docs (PLAN.md phase 7, fleet-converge) describe several machines, including `skogix-1080`, which reads as if they are live.
**How to apply:** don't present pushing as needed to update other machines, and don't count `skogix-1080` or Strata being down as a fleet fault. Check with Skogix before assuming this has changed. See [[podman-remote-connections]].
