#!/usr/bin/env bash
# Stop hook: chạy khi agent định kết thúc phiên. Kiểm các điều kiện doc-gate.
# Exit code 2 -> chặn kết thúc, buộc agent xử lý nốt.
set -euo pipefail

ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
LIMIT="${DOC_FLOW_CLAUDE_MD_LIMIT:-200}"
PROBLEMS=()   # chặn Stop (exit 2)
WARNINGS=()   # chỉ nhắc, KHÔNG chặn

# 1. CLAUDE.md phình to — chỉ cảnh báo, không hard-stop (không bắt buộc phải sửa).
if [[ -f "$ROOT/CLAUDE.md" ]]; then
  LINES="$(wc -l < "$ROOT/CLAUDE.md")"
  if (( LINES > LIMIT )); then
    WARNINGS+=("CLAUDE.md có $LINES dòng (> $LIMIT). Nên cắt tỉa những hướng dẫn không còn cần.")
  fi
fi

# 2. Thay đổi kiến trúc đã staged nhưng chưa có ADR.
if git -C "$ROOT" rev-parse >/dev/null 2>&1; then
  CHANGED="$(git -C "$ROOT" diff --name-only HEAD 2>/dev/null || true)"
  if echo "$CHANGED" | grep -Eq 'package\.json|schema|migration|navigation|\.mcp\.json'; then
    ADR_CHANGED="$(echo "$CHANGED" | grep -c 'docs/adr/' || true)"
    if [[ "$ADR_CHANGED" -eq 0 ]]; then
      PROBLEMS+=("Có thay đổi kiến trúc chưa kèm ADR. Chạy /doc-flow:adr.")
    fi
  fi
fi

# 3. Handoff active còn sót. Quét cả cây .doc-flow/ (không hardcode handoffs/)
#    để không lệch nếu init đổi cấu trúc thư mục.
if [[ -d "$ROOT/.doc-flow" ]]; then
  ACTIVE="$(grep -rl 'status: active' "$ROOT/.doc-flow" 2>/dev/null || true)"
  if [[ -n "$ACTIVE" ]]; then
    PROBLEMS+=("Còn handoff status:active. Đổi sang done nếu task đã xong: $ACTIVE")
  fi
fi

# Cảnh báo (không chặn): in một lần rồi vẫn cho phiên kết thúc.
if (( ${#WARNINGS[@]} > 0 )); then
  echo "doc-flow lưu ý (không bắt buộc):" >&2
  for w in "${WARNINGS[@]}"; do echo "  - $w" >&2; done
fi

if (( ${#PROBLEMS[@]} > 0 )); then
  echo "doc-flow Stop-gate phát hiện vấn đề cần xử lý trước khi kết thúc:" >&2
  for p in "${PROBLEMS[@]}"; do echo "  - $p" >&2; done
  exit 2   # chặn Stop
fi

exit 0
