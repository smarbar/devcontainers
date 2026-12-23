#!/usr/bin/env bash
# Helpers for images/*/test.sh. scripts/build.sh sends both into the container together.
set -uo pipefail

fail=0

check() {
  local name=$1 out
  shift
  # The script itself arrives on stdin, so keep commands from reading it
  if out=$("$@" 2>&1 </dev/null); then
    printf '  ok    %-12s %s\n' "$name" "$(head -n 1 <<<"$out")"
  else
    printf '  FAIL  %-12s %s\n' "$name" "$(head -n 5 <<<"$out")"
    fail=1
  fi
}

finish() {
  if [ "$fail" -ne 0 ]; then
    echo "Checks FAILED"
    exit 1
  fi
  echo "All checks passed"
}
