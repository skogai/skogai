---
name: "skogai-routing"
description: "The skogai-routing skill — schema validation, visibility, and file validation"
---

- Ran a schema validation audit: validate-schema.sh had a set -e bug causing silent abort on first FAIL; three files had missing type fields; two templates had YAML-unsafe bracket placeholders and missing <template> XML wrappers
- Fixes brought the validator from non-functional to 15 passed / 0 failed / 3 warned
- A unified diff was produced at /mnt/user-data/outputs/skogai-routing-schema-fixes.diff
- Skill updated with schema visibility and file validation: scripts/validate-schema.sh (shell entry point), _validate_file.py (YAML/jsonschema helper), workflows/validate-schema.md, and schemas/README.md
- Skill updates on claude.ai require copying to /tmp/ before editing; packaging via zip -r from /tmp/
