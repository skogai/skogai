---
name: "skogmcp"
description: "The skogmcp integration, its AI search tool, and skogportal (Cloudflare MCP portal) testing"
---

- skogmcp integration and its AI search tool (skogai-ai-search-search) were tested
- The tool returns "success":true even when no results are found — always check the chunks array explicitly
- Empty results likely indicate an unpopulated index rather than a query error
- Diagnostics confirmed basic-memory-list_directory works reliably at root depth but subdirectory traversal and depth > 1 are broken system-wide
- Tests skogmcp alongside skogportal (Cloudflare MCP portal fronting cloudflare-api); skogmcp resources like skogai://test1 are manually added tests; plans to pipe everything via a reduced-access claude-user
