---
name: owner-mail-must-arrive
description: Top mail priority - every message to Skogix's own skogsund.se address must reach their Gmail; check before touching mail routing
metadata:
  type: feedback
---

All mail to Skogix's personal skogsund.se address must reach their Gmail, every message, "no matter what" (said 2026-12-25). It outranks every other mail goal.

**Why:** it is their main address.

**How to apply:** don't change that address's literal rule, the zone catch-all or its MX/SPF without explicit approval, and verify delivery afterwards. Judge delivery per `messageId`, not per log row: Gmail answers some forwards with a temporary 421 4.7.28, the sender retries, and each retry is its own `deliveryFailed` row in `email:log`. Measured over 30 days to 2026-12-25: 1148 messages, 15 late, 2 never delivered (both Google security alerts).
