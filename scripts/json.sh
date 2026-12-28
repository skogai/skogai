#!/bin/bash
# json executable - pure jq wrapper for JSON operations

if [ -z "$2" ]; then
    if [ -z "$1" ]; then
        # No args - read from stdin and pretty print
        jq '.' 2>/dev/null || cat
    else
        # One arg - could be a jq filter or a file
        # If it starts with . or contains jq operators, treat as filter
        if [[ "$1" =~ ^\. ]] || [[ "$1" =~ \| ]]; then
            # It's a jq filter - apply to stdin
            jq -r "$1" 2>/dev/null || cat
        elif [ -f "$1" ]; then
            # It's a file - pretty print it
            jq '.' "$1"
        else
            # Try as a field name (add the dot prefix)
            jq -r ".$1" 2>/dev/null || echo "$1"
        fi
    fi
else
    # Two args - extract field from file
    jq -r ".$1" "$2"
fi