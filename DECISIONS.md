# DECISIONS

Settled choices, one file each in [`.skogai/knowledge/decisions/`](.skogai/knowledge/decisions/). Check them before proposing an alternative.

```sh
skogai decisions ls                                  # all of them, by date
skogai decisions show <name>
skogai decisions new <name> --status accepted --decider skogix
skogai decisions supersede <old> <new>               # when one fully replaces another
skogai decisions check                               # frontmatter and links
```

Without the command, list the directory: the file names say what was decided. The command is `config/commands/skogai-decisions`. Decisions about the CLI itself are in [skogai/cli](https://github.com/skogai/cli/tree/master/.skogai/knowledge/decisions).
