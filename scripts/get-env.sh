#!/bin/bash
# Get environment variable value

if [ -z "$1" ]; then
    echo "No variable specified"
else
    VALUE="${!1}"
    if [ -z "$VALUE" ]; then
        echo "Variable $1 not set"
    else
        echo "$VALUE"
    fi
fi
