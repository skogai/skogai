#!/bin/bash
# transform-message: text in, text out
#
# input:  $1 - path to a plain text file
# output: stdout - transformed plain text
skogparse < "$1"
