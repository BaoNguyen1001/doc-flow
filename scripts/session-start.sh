#!/usr/bin/env bash
# SessionStart hook: đưa bản đồ điều hướng + handoff active vào đầu context.
# In ra stdout để nội dung được inject vào ngữ cảnh phiên.
set -euo pipefail

ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"

echo "## doc-flow: context khởi tạo"

if [[ -f "$ROOT/llms.txt" ]]; then
  echo ""
  echo "### Bản đồ tài liệu (llms.txt) — dùng để định vị trước khi fetch chi tiết:"
  # Chỉ nạp phần đầu để tiết kiệm token; agent tự fetch chi tiết khi cần.
  head -n 60 "$ROOT/llms.txt"
fi

# Cảnh báo handoff đang active của branch hiện tại.
if [[ -d "$ROOT/.doc-flow/handoffs" ]]; then
  BRANCH="$(git -C "$ROOT" rev-parse --abbrev-ref HEAD 2>/dev/null || echo '')"
  if [[ -n "$BRANCH" ]]; then
    SLUG="$(echo "$BRANCH" | tr '/' '-')"
    HANDOFF="$ROOT/.doc-flow/handoffs/${SLUG}.md"
    if [[ -f "$HANDOFF" ]] && grep -q "status: active" "$HANDOFF"; then
      echo ""
      echo "### ⚠️ Có handoff ACTIVE cho branch '$BRANCH' — đọc và tiếp tục từ đây:"
      echo "$HANDOFF"
    fi
  fi
fi

exit 0
