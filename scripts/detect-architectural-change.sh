#!/usr/bin/env bash
# PostToolUse hook (Edit|Write|MultiEdit): sau mỗi lần sửa file, kiểm xem có chạm
# tới file "nhạy cảm kiến trúc" không. Nếu có mà chưa có ADR mới trong lần thay đổi
# này -> nhắc (không chặn cứng ở đây; chặn cứng để dành cho CI doc-gate).
#
# Đọc payload JSON của hook từ stdin, lấy đường dẫn file vừa sửa.
set -euo pipefail

INPUT="$(cat)"
ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"

# Lấy file_path từ payload (tolerant: dùng grep nếu không có jq).
if command -v jq >/dev/null 2>&1; then
  FILE="$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')"
else
  FILE="$(echo "$INPUT" | grep -o '"file_path"[^,}]*' | head -1 | sed 's/.*: *"//; s/"$//')"
fi

[[ -z "${FILE:-}" ]] && exit 0

# Các mẫu file được coi là "có ý nghĩa kiến trúc".
ARCH_PATTERNS=(
  "package.json" "requirements.txt" "go.mod" "Cargo.toml" "Podfile"
  "schema" "migration" "navigation" "docker-compose" "Dockerfile"
  ".mcp.json" "tsconfig.json"
)

MATCH=""
for p in "${ARCH_PATTERNS[@]}"; do
  if [[ "$FILE" == *"$p"* ]]; then MATCH="$p"; break; fi
done

[[ -z "$MATCH" ]] && exit 0

# Có chạm file kiến trúc. Kiểm xem trong phiên có ADR mới chưa (heuristic: ADR
# được sửa/tạo gần đây).
RECENT_ADR="$(find "$ROOT/docs/adr" -name '*.md' -newermt '-10 minutes' 2>/dev/null | head -1 || true)"

if [[ -z "$RECENT_ADR" ]]; then
  # In cảnh báo qua stderr — hiển thị cho agent nhưng không chặn tool.
  echo "doc-flow: '$FILE' có vẻ là thay đổi kiến trúc (khớp '$MATCH') nhưng chưa thấy ADR mới. Cân nhắc chạy /doc-flow:adr trước khi kết thúc task." >&2
fi

exit 0
