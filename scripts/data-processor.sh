#!/usr/bin/env bash

# @describe Process data with structured input/output
# @version 1.0.0
# @meta author Claude

# @cmd Transform text data  
# @flag -u --upper Convert to uppercase
# @flag -l --lower Convert to lowercase
# @flag -r --reverse Reverse the text
# @arg input! Input text to process
transform() {
    local text="$argc_input"
    
    if [ "$argc_upper" = "1" ]; then
        text=$(echo "$text" | tr '[:lower:]' '[:upper:]')
    elif [ "$argc_lower" = "1" ]; then
        text=$(echo "$text" | tr '[:upper:]' '[:lower:]')
    fi
    
    if [ "$argc_reverse" = "1" ]; then
        text=$(echo "$text" | rev)
    fi
    
    echo "$text"
}

# @cmd Calculate statistics
# @flag -v --verbose Show detailed stats
# @arg file! File to analyze
stats() {
    if [ ! -f "$argc_file" ]; then
        echo "Error: File not found"
        exit 1
    fi
    
    lines=$(wc -l < "$argc_file")
    words=$(wc -w < "$argc_file")
    chars=$(wc -c < "$argc_file")
    
    if [ "$argc_verbose" = "1" ]; then
        echo "{\"lines\": $lines, \"words\": $words, \"chars\": $chars, \"file\": \"$argc_file\"}"
    else
        echo "$lines lines, $words words, $chars chars"
    fi
}

# Run argc
eval "$(argc --argc-eval "$0" "$@")"
