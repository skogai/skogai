#!/usr/bin/env bash
set -e

# @describe read files with support for absolute paths, offsets, not images and not pdfs or notebooks
# @arg file_path path to file
# @arg offset=0 line number to start reading from
# @arg limit=2000 number of lines to read

# @env LLM_OUTPUT=/dev/stdout The output path

main() {
  bat "$argc_file_path" --line-range "$argc_offset":"$argc_limit" >>"$LLM_OUTPUT"
}

eval "$(argc --argc-eval "$0" "$@")"
