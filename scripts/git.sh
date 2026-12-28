#!/bin/bash
# $1 is `status` if not set:
if [ -z "$1" ]; then
  set -- status
fi

git "$1"
