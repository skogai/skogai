#!/bin/bash
# Get detailed file information

if [ -z "$1" ]; then
    echo "No file specified"
    exit 1
fi

if [ ! -e "$1" ]; then
    echo "File not found: $1"
    exit 1
fi

# Get file stats
SIZE=$(stat -f%z "$1" 2>/dev/null || stat -c%s "$1" 2>/dev/null)
LINES=""
if [ -f "$1" ]; then
    LINES=$(wc -l < "$1")
    TYPE="file"
elif [ -d "$1" ]; then
    TYPE="directory"
    LINES=$(ls -1 "$1" | wc -l)
else
    TYPE="other"
fi

# Output JSON-like format
echo "{\"path\": \"$1\", \"type\": \"$TYPE\", \"size\": $SIZE, \"lines\": \"$LINES\"}"
