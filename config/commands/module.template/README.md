# {{name}}

{{name}}: one line on what this module is (shown by `skogai {{name}}`).

| verb | what |
|---|---|
| `skogai {{name}} health` | every check in `health.d/`: `ok|FAIL <check>[: detail]` lines, exit 1 if one failed |
| `skogai {{name}} test` | every test in `tests/` |

Add a verb by dropping an executable in this folder, or a `<verb>.d/` folder
of parts. The first `# ` comment line after the shebang is its help, and
`# effect: read|write|destructive` labels it for agents.
