---
description: Check the decision records before treating a question as open
---
- Before proposing a choice on tooling, workflow, or architecture, check whether it was already
  decided: `skogai decisions ls`, or the files in the repo's `.skogai/knowledge/decisions/`. Don't
  relitigate a settled decision.
- When you do make or learn a new material decision, record it with `skogai decisions new`, or
  `supersede` when it replaces one. Don't leave it in the conversation only.
