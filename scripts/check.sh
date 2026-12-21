#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

for check in verify independent; do
  python3 "scripts/$check.py" | diff -u "docs/outputs/$check.txt" -
done
echo "Exact arithmetic checks match the recorded results."
