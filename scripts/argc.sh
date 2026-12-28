#!/usr/bin/env bash
set -e

# @describe
# @env LLM_OUTPUT=/dev/stdout

main() {
  argc --argc-run "$(argc --argc-script-path)" "$@" &
  2 &>1 >"$LLM_OUTPUT"
  # argc --argc-run "${PWD}/Argcfile.sh" "$@"
  # file=$(argc --argc-script-path)
  # if [ $# -eq 1 ] && [ "$1" = "help" ]; then
  #   argc --argc-run "${PWD}/Argcfile.sh" "$@" --help
  # elif [ "${!#}" = "help" ]; then
  #   argc --argc-run "${PWD}/Argcfile.sh" --help
  # else
  #   argc --argc-run "${PWD}/Argcfile.sh" "$@"
  # fi
}

eval "$(argc --argc-eval "$0" "$@")"
