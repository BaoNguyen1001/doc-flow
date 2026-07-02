#!/usr/bin/env bash
# Kiểm tra CLAUDE.md có vượt ngưỡng dòng không. Exit 1 nếu vượt (dùng trong CI).
set -euo pipefail
ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
LIMIT="${DOC_FLOW_CLAUDE_MD_LIMIT:-150}"
F="$ROOT/CLAUDE.md"
[[ -f "$F" ]] || { echo "Không tìm thấy CLAUDE.md"; exit 0; }
LINES="$(wc -l < "$F")"
if (( LINES > LIMIT )); then
  echo "FAIL: CLAUDE.md có $LINES dòng (giới hạn $LIMIT). Hãy cắt tỉa."
  exit 1
fi
echo "OK: CLAUDE.md có $LINES dòng."
