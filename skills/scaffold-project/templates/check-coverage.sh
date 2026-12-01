#!/usr/bin/env bash
# Fail if line coverage in an LCOV file is below a threshold.
# Usage: check-coverage.sh <path/to/lcov.info> <min-percent>
# Works with any tool that writes LCOV (flutter test --coverage, dart coverage, jest).
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "usage: $0 <lcov.info> <min-percent>" >&2
  exit 2
fi

lcov_file="$1"
min_percent="$2"

if [[ ! -f "$lcov_file" ]]; then
  echo "error: coverage file not found: $lcov_file (run the tests with coverage first)" >&2
  exit 2
fi

# LF = lines found, LH = lines hit, summed over all source files.
read -r found hit < <(awk -F: '
  /^LF:/ { lf += $2 }
  /^LH:/ { lh += $2 }
  END { print lf + 0, lh + 0 }
' "$lcov_file")

if [[ "$found" -eq 0 ]]; then
  echo "error: no instrumented lines in $lcov_file" >&2
  exit 1
fi

percent=$(awk -v h="$hit" -v f="$found" 'BEGIN { printf "%.2f", (h / f) * 100 }')
echo "line coverage: ${percent}% (${hit}/${found}); required: ${min_percent}%"

if awk -v p="$percent" -v m="$min_percent" 'BEGIN { exit !(p + 0 < m + 0) }'; then
  echo "FAIL: coverage below ${min_percent}%" >&2
  exit 1
fi
echo "OK"
