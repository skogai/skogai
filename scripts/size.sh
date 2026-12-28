#!/bin/bash
# size executable - get size of files/directories

# Default to current directory if no argument
dir="${1:-.}"
du -sh "$dir" 2>/dev/null | cut -f1
