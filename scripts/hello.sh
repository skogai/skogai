#!/bin/bash
# hello executable

if [ -n "$1" ]; then
    echo "Hello $1!"
else
    echo "Hello World!"
fi