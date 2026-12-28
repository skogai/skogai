## What Steer measured
- Updates, security updates, reboot and failed units are all unknown on local-host.
- Cause: Steer's patch probe only runs on Debian/Ubuntu. This is Arch, so it returns nothing and the check fires every time.
- skogix-laptop is offline; reachability does not tell us about its updates.

## What I could read by hand (read-only)
- Reboot: not needed. Running kernel 7.3.11 matches the installed one; up since 27 Dec 18:26.
- Failed system units: 0. One user unit failed: skogai-health, because 1 of 20 checks failed (mise coverage: smallhours undecided).
- Pending updates: unknown. The package list was last refreshed 2 Dec (26 days ago), so "0 pending" means nothing.

## Proposal
- A: Teach Steer's probe about Arch: pending count from pacman's cached list, reboot from running vs installed kernel, failed units as today. No refresh, no upgrades.
- Then a maintenance window for a full update (pacman -Syu), e.g. Sunday evening, run by you; it has been 26 days.
