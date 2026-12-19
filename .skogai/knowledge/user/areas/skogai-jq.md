---
name: "skogai-jq"
description: "The skogai-jq library — tested jq transform library with fixed contracts"
---

- Audited the library: schema-validation/transform.jq has a syntax error; validate-types has a spec/implementation mismatch; the compose example silently returns empty due to inconsistent arg naming (array_field vs array); validate-required documented with --arg fields but expects --arg required_fields
- Rationale: AI systems consistently fail to produce reliable jq inline, making a tested transform library with fixed contracts genuinely valuable
- Schema is the single source of truth; test-generator consumes schema and emits test.sh from examples (confirmed functional)
- Committed test.sh files contain substantially more cases than schema examples — unresolved fork: whether edges come from enumerating additional schema examples or from the generator synthesizing from type declarations
- ~400 jq files built to handle structured data in bash
