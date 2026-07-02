#!/usr/bin/env bash
# Quét docs/ và in bảng metadata (đầu vào cho việc tái tạo _index.md và llms.txt).
set -euo pipefail
ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
find "$ROOT/docs" -name '*.md' 2>/dev/null | while read -r f; do
  REL="${f#$ROOT/}"
  TYPE="$(grep -m1 '^diataxis:' "$f" 2>/dev/null | sed 's/diataxis: *//' || echo '?')"
  OWNER="$(grep -m1 '^owner:' "$f" 2>/dev/null | sed 's/owner: *//' || echo '?')"
  echo "$TYPE | $REL | owner=$OWNER"
done
