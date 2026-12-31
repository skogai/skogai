#!/usr/bin/env bash

# @describe CLI demo with flags and arguments
# @version 1.0.0

# @cmd Process with flags
# @flag -a --all Process all items
# @flag -v --verbose Verbose output
# @flag -q --quiet Quiet mode
# @option -f --format[json|text|csv]=text Output format
# @option -o --output Output file path
# @arg input! Input to process
# @arg extra... Extra arguments
process() {
    local output=""
    
    # Build output based on flags
    if [ "$argc_verbose" = "1" ]; then
        output+="VERBOSE MODE: "
    elif [ "$argc_quiet" = "1" ]; then
        # Quiet mode - minimal output
        echo "$argc_input"
        return
    fi
    
    output+="Processing '$argc_input'"
    
    if [ "$argc_all" = "1" ]; then
        output+=" (ALL MODE)"
    fi
    
    if [ ${#argc_extra[@]} -gt 0 ]; then
        output+=" with extras: ${argc_extra[@]}"
    fi
    
    # Format output
    case "$argc_format" in
        json)
            echo "{\"input\": \"$argc_input\", \"all\": $argc_all, \"verbose\": $argc_verbose, \"extras\": [\"${argc_extra[@]}\"]}"
            ;;
        csv)
            echo "\"$argc_input\",$argc_all,$argc_verbose,\"${argc_extra[@]}\""
            ;;
        *)
            echo "$output"
            ;;
    esac
    
    # Save to file if specified
    if [ -n "$argc_output" ]; then
        echo "Saved to: $argc_output" >&2
    fi
}

# @cmd List items with filtering
# @flag -l --long Long format
# @flag -h --hidden Show hidden items  
# @option -t --type[file|dir|all]=all Item type filter
# @arg path=. Path to list
list() {
    local cmd="ls"
    
    if [ "$argc_long" = "1" ]; then
        cmd+=" -l"
    fi
    
    if [ "$argc_hidden" = "1" ]; then
        cmd+=" -a"
    fi
    
    case "$argc_type" in
        file)
            cmd+=" -p | grep -v /"
            ;;
        dir)
            cmd+=" -d */"
            ;;
    esac
    
    eval "$cmd $argc_path 2>/dev/null || echo 'Path not found'"
}

eval "$(argc --argc-eval "$0" "$@")"
