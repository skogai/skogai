#!/bin/bash
# date executable

case "$1" in
"now")
  date "+%Y-%m-%d %H:%M:%S"
  ;;
"unix")
  date +%s
  ;;
"utc")
  echo "claude wtf is system.datetime(utc) i will NOT write that function just to prove a point use now and unix for the example instead"
  ;;
"")
  date "+%Y-%m-%d"
  ;;
*)
  date "+%Y-%m-%d"
  ;;
esac
