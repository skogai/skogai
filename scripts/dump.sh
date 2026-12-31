#!/bin/bash
# Dump a note for later review
echo "$(date -Iseconds): $*" >> "$SKOGAI_CLAUDE_DUMP/$(date +%Y-%m-%d).md"
