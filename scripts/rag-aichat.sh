#!/bin/bash
# Custom script for SkogCLI
cd /home/skogix/skogai || exit

# First argument is the RAG name
rag_name="$1"
shift  # Remove first argument

# Remaining arguments are the input/query
query="$*"

aichat --rag "$rag_name" --no-stream -- "$query"
