#!/usr/bin/env bash
# In ra số ADR kế tiếp dạng 4 chữ số (vd: 0008).
set -euo pipefail
ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
DIR="$ROOT/docs/adr"
mkdir -p "$DIR"
LAST="$(ls "$DIR" 2>/dev/null | grep -oE '^[0-9]{4}' | sort -n | tail -1 || echo "0000")"
printf "%04d\n" "$((10#$LAST + 1))"
