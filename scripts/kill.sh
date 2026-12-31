#!/bin/bash
# kill executable - kill process by name

# This needs an argument - no sensible default
if [ -z "$1" ]; then
    echo "Usage: @kill:processname"
    exit 1
fi

pkill -f "$1"