#!/bin/bash

# Check if .skogai directory exists in current working directory
if [ -d ".skogai" ]; then
    echo ".skogai already exists"
else
    echo "Adding .skogai submodule..."
    git submodule add -b develop https://github.com/skogai/.skogai ./.skogai
fi