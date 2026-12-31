#!/bin/bash
# Custom script for SkogCLI
all_args="$*"
opencode --agent "argc-docs-commenter" /home/skogix/.local/src/argc/docs/ --prompt="$all_args"
