---
name: use-cf-cli-for-cloudflare
description: "For Cloudflare changes (tunnels, DNS, Access) use the `cf` CLI (mise), not dashboard instructions"
metadata:
  node_type: memory
  type: feedback
  originSessionId: cd5b2e37-1186-44bb-b884-e7abcefe87aa
  modified: 2026-11-28T01:31:35.348Z
---

Use the `cf` CLI (mise-managed) to inspect and change Cloudflare resources, e.g. `cf tunnels config get|update <tunnel-id>`. Discover commands with `cf cli search "<task>"`. It sees multiple accounts, so set `CLOUDFLARE_ACCOUNT_ID`; the workstation tunnel `skogix-workstation-service` (91d687d7-…) lives in account ae931e24…. Run it from ~ (not inside a project without mise activation).

**Why:** The user rejected "go do it in the dashboard" instructions with "do not work. use cf".
**How to apply:** Never hand the user dashboard steps for Cloudflare; read current config with cf, then update it (config update replaces the whole ingress list, so always merge onto the current one).
