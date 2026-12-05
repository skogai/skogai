---
name: "skogparse"
description: "The skogparse custom notation/parsing system — recursive symbolic grammar"
---

- Custom notation/parsing system for SkogAI
- Recursive symbolic grammar formalized through years of iteration
- v2 in active development: formal notation with operators ($, *, |, @, ->, =, _, [@cmd:arg], [expr], {expr})
- _ defined as zero/null/wildcard identity element (v1 was silently discarding it)
- Lexer architecture problem: lexer reads from a mutable live JSON file, creating snapshot issues mid-lex; fix is to pin to an immutable copy captured at parse-start
- v1 handles up to 12 levels of backslash escaping without issue
- Claude Code CLI confirmed as a "dumb pipe" passing verbatim bytes to hooks with zero transformation
- Part of a recursive symbolic system with custom syntax ($, @, :, ., *, etc.), emphasizing that no grammar is impossible
