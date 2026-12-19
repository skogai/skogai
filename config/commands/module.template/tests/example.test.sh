#!/usr/bin/env bash
# health.d/example prints one ok line and exits 0.
# effect: read
set -u

check=${SKOGAI_MODULE_DIR:-$(cd "$(dirname "$0")/.." && pwd)}/health.d/example
rc=0
out=$("$check" 2>&1) || rc=$?
if [[ $rc == 0 && $out == "ok {{name}}-example" ]]; then
  echo "ok   example check passes"
else
  echo "FAIL example check passes: exit $rc, output: $out"
  exit 1
fi
