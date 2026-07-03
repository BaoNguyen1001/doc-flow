#!/usr/bin/env bash
# Sinh ID tài liệu phi tập trung: <UTC-timestamp>-<random>[-<slug>].
# Không dùng bộ đếm toàn cục -> không race giữa agent/branch song song.
#
# KHUYẾN NGHỊ (dùng ID ngắn làm tham chiếu):
#   ID=$(new-doc-id.sh)            ->  20260703T151044Z-k4f2   (ID để heading + cross-ref)
#   file = docs/adr/$ID-<slug>.md                              (ghép slug vào tên file)
# Tiện dùng (sinh luôn cả stem có slug):
#   new-doc-id.sh "my-slug"        ->  20260703T151044Z-k4f2-my-slug
set -euo pipefail
SLUG="${1:-}"
TS="$(date -u +%Y%m%dT%H%M%SZ)"
# `head -c4` đóng pipe sớm khiến `tr` nhận SIGPIPE (exit 141); `|| true` để pipefail
# không làm hỏng cả script mà vẫn giữ đúng 4 ký tự đã đọc được.
RND="$(LC_ALL=C tr -dc 'a-z0-9' < /dev/urandom 2>/dev/null | head -c4 || true)"
if [[ -n "$SLUG" ]]; then
  printf '%s-%s-%s\n' "$TS" "$RND" "$SLUG"
else
  printf '%s-%s\n' "$TS" "$RND"
fi
