#!/bin/bash
# Custom script for SkogCLI

cd $PWD || exit

aichat --agent librarian --agent-variable username claude --prompt "Hello Librarian" -- "$@"
