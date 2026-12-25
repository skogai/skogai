# decisions: base module

The base of `skogai decisions` (`../commands/skogai-decisions`): one decision
record (ADR) per file, Nygard sections, everything the tool needs in the
frontmatter. File names are kebab-case imperative phrases without a date
(`install-mise-from-pacman.md`); the date is a frontmatter field.

| file | what |
|---|---|
| `config.toml` | settings: records dir, statuses, required keys, default status, permalink prefix |
| `template.md` | what `new` writes; `{{title}}`, `{{status}}`, `{{date}}`, `{{deciders}}`, `{{concerns}}` |

## overriding in a repo

Layers, nearest wins, the same order `skogai` finds commands in:
`$SKOGAI_LOCAL_DIR` (`<repo>/.skogai`), `$SKOGAI_CONFIG_DIR` (this dir),
`$SKOGAI_SYSTEM_DIR` (`/etc/skogai`, unused for now).

- Settings: `<repo>/.skogai/decisions/config.toml` with only the keys to
  change; the rest come from here. Arrays are replaced, not merged.
- Template: `<repo>/.skogai/decisions/template.md` replaces this one.
- The whole command: `<repo>/.skogai/commands/skogai-decisions` shadows it.

`skogai decisions config` shows the merged settings and the layers used.

## supersede, don't edit

A decision that replaces another is a new record, then
`skogai decisions supersede <old> <new>` sets `status: superseded` and
`superseded_by` on the old one and `supersedes` on the new one.
`skogai decisions check` fails a link that only goes one way.

Tests: `bash .skogai/tests/skogai-decisions.test.sh` (needs `argc`, `yq`, `jq`).
