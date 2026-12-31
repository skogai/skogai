#!/bin/bash
if [ -z "$1" ]; then
    echo $((RANDOM % 100 + 1))
else
    echo $((RANDOM % $1 + 1))
fi