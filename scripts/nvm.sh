#!/usr/bin/env bash
# Automatic generated, DON'T MODIFY IT.

# @env LLM_OUTPUT=/dev/stdout The output path
# @env SKOGAI_AGENT_NAME[=skogix|claude]
# @flag --help       Show help for command
# @flag --version    Show gh version

main() {
  argc --argc-run /home/skogix/.local/src/argc-completions/completions/nvm.sh "$@"
}

command eval "$(argc --argc-eval "$0" "$@")"
