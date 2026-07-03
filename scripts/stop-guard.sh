#!/usr/bin/env bash
# Stop hook: chạy khi agent định kết thúc phiên. Kiểm các điều kiện doc-gate.
#
# Nguyên tắc chống-livelock: chặn kết thúc (exit 2) TỐI ĐA MỘT LẦN cho mỗi chuỗi
# stop. Claude Code truyền "stop_hook_active": true qua stdin khi lần stop này đã
# là hệ quả của một lần Stop-hook chặn trước đó. Khi cờ đó bật, mọi vấn đề còn lại
# được hạ xuống cảnh báo (exit 0) để không kẹt vòng lặp vô hạn.
set -euo pipefail

ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
LIMIT="${DOC_FLOW_CLAUDE_MD_LIMIT:-200}"
# Chế độ cổng ADR: auto = chặn 1 lần & yêu cầu agent TỰ viết ADR (không đợi confirm);
#                  warn = chỉ nhắc, không chặn; off = tắt hẳn kiểm tra ADR.
ADR_GATE="${DOC_FLOW_ADR_GATE:-auto}"

# --- Đọc payload JSON của Stop hook để phát hiện vòng lặp ---
INPUT="$(cat 2>/dev/null || true)"
STOP_ACTIVE="false"
if [[ -n "$INPUT" ]]; then
  if command -v jq >/dev/null 2>&1; then
    STOP_ACTIVE="$(echo "$INPUT" | jq -r '.stop_hook_active // false' 2>/dev/null || echo false)"
  elif echo "$INPUT" | grep -Eq '"stop_hook_active"[[:space:]]*:[[:space:]]*true'; then
    STOP_ACTIVE="true"
  fi
fi

PROBLEMS=()   # chặn Stop (exit 2) — chỉ ở lần đầu
WARNINGS=()   # chỉ nhắc, KHÔNG chặn

# 1. CLAUDE.md phình to — chỉ cảnh báo, không hard-stop (không bắt buộc phải sửa).
if [[ -f "$ROOT/CLAUDE.md" ]]; then
  LINES="$(wc -l < "$ROOT/CLAUDE.md")"
  if (( LINES > LIMIT )); then
    WARNINGS+=("CLAUDE.md có $LINES dòng (> $LIMIT). Nên cắt tỉa những hướng dẫn không còn cần.")
  fi
fi

# 2. Thay đổi kiến trúc chưa kèm ADR.
if [[ "$ADR_GATE" != "off" ]] && git -C "$ROOT" rev-parse >/dev/null 2>&1; then
  # Gộp cả file đã sửa (tracked) LẪN file mới tạo (untracked) — ADR vừa viết
  # thường chưa git add, nên diff HEAD một mình sẽ bỏ sót và gate không bao giờ nhả.
  CHANGED="$(
    { git -C "$ROOT" diff --name-only HEAD 2>/dev/null || true; } ;
    git -C "$ROOT" ls-files --others --exclude-standard 2>/dev/null || true
  )"
  ARCH_HIT="$(echo "$CHANGED" | grep -Eo 'package\.json|schema|migration|navigation|\.mcp\.json' | head -1 || true)"
  if [[ -n "$ARCH_HIT" ]]; then
    ADR_CHANGED="$(echo "$CHANGED" | grep -c 'docs/adr/' || true)"
    if [[ "$ADR_CHANGED" -eq 0 ]]; then
      MSG="Có thay đổi kiến trúc ('$ARCH_HIT') chưa kèm ADR. HÃY TỰ VIẾT ADR NGAY, đừng đợi người dùng xác nhận: ủy thác cho subagent 'doc-flow:adr-writer' viết docs/adr/<ID>-<slug>.md (ID từ scripts/new-doc-id.sh, Status: Proposed) mô tả quyết định vừa rồi, rồi kết thúc. Nếu đây không phải quyết định kiến trúc thật sự thì bỏ qua an toàn."
      if [[ "$ADR_GATE" == "auto" ]]; then
        PROBLEMS+=("$MSG")
      else
        WARNINGS+=("$MSG")
      fi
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

# Cầu dao chống-livelock: nếu đã chặn ở vòng trước mà vấn đề vẫn còn, hạ toàn bộ
# xuống cảnh báo và cho kết thúc — không chặn thêm lần nữa.
if [[ "$STOP_ACTIVE" == "true" && ${#PROBLEMS[@]} -gt 0 ]]; then
  WARNINGS+=("${PROBLEMS[@]}")
  PROBLEMS=()
fi

# Cảnh báo (không chặn): in rồi vẫn cho phiên kết thúc.
if (( ${#WARNINGS[@]} > 0 )); then
  echo "doc-flow lưu ý (không bắt buộc):" >&2
  for w in "${WARNINGS[@]}"; do echo "  - $w" >&2; done
fi

if (( ${#PROBLEMS[@]} > 0 )); then
  echo "doc-flow Stop-gate: hãy xử lý nốt trước khi kết thúc (tự động, không cần hỏi người dùng):" >&2
  for p in "${PROBLEMS[@]}"; do echo "  - $p" >&2; done
  exit 2   # chặn Stop — chỉ một lần (xem cầu dao ở trên)
fi

exit 0
