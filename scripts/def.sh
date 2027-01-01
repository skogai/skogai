#!/usr/bin/env bash
skogcli config get $1 --raw | skogparse
