#!/usr/bin/env bash
# Kiểm tra CLAUDE.md có vượt ngưỡng dòng không. Chỉ CẢNH BÁO, luôn exit 0
# (không bắt buộc phải sửa). Đổi ngưỡng qua env DOC_FLOW_CLAUDE_MD_LIMIT.
set -euo pipefail
ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
LIMIT="${DOC_FLOW_CLAUDE_MD_LIMIT:-200}"
F="$ROOT/CLAUDE.md"
[[ -f "$F" ]] || { echo "Không tìm thấy CLAUDE.md"; exit 0; }
LINES="$(wc -l < "$F")"
if (( LINES > LIMIT )); then
  echo "WARN: CLAUDE.md có $LINES dòng (> $LIMIT). Nên cắt tỉa (không bắt buộc)."
  exit 0
fi
echo "OK: CLAUDE.md có $LINES dòng."
