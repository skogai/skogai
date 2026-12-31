#!/bin/bash
# ip executable - get IP addresses

case "$1" in
  "local")
    ip -4 addr show | grep -oP '(?<=inet\s)\d+(\.\d+){3}' | grep -v 127.0.0.1 | head -1
    ;;
  "public")
    curl -s ifconfig.me
    ;;
  *)
    # Default: show local IP
    ip -4 addr show | grep -oP '(?<=inet\s)\d+(\.\d+){3}' | grep -v 127.0.0.1 | head -1
    ;;
esac