#!/bin/bash
# base64 executable - encode/decode base64

# Default: if no args, read from stdin and encode
if [ -z "$1" ]; then
    base64
else
    case "$1" in
      "encode")
        if [ -z "$2" ]; then
            base64  # Read from stdin
        else
            echo "$2" | base64
        fi
        ;;
      "decode")
        if [ -z "$2" ]; then
            base64 -d  # Read from stdin
        else
            echo "$2" | base64 -d
        fi
        ;;
      *)
        # Default: encode the argument
        echo "$1" | base64
        ;;
    esac
fi