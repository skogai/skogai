#!/bin/bash
# Custom script for SkogCLI
cd /home/skogix/skogai || exit

# First argument is the RAG name
rag_name="$1"
shift # Remove first argument

# Remaining arguments are the input/query
query="$*"

# Switch case for different RAG sources
case "$rag_name" in
argc)
  # Use gptme-rag for argc documentation
  gptme-rag search -n 5 --persist-dir /home/skogix/.local/src/argc --max-tokens 2000 --format full --embedding-function modernbert "$query"
  ;;

# Add more RAG sources here as needed
# example)
#     custom_command_here "$query"
#     ;;

*)
  # Default: use aichat for other RAG sources
  aichat --role librarian --rag "$rag_name" -- "$query"
  ;;
esac
