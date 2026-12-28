#!/bin/bash
skogcli config get "$1" --raw | "$SKOGPARSE"
