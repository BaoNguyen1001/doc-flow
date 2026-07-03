#!/usr/bin/env bash
# Quét docs/ và in bảng metadata (đầu vào cho việc tái tạo _index.md và llms.txt).
# Nhận biết 4 doctype: adr | spec | spike | diataxis. Mỗi dòng:
#   doctype | category | path | title | owner | status | reviewed
set -euo pipefail
ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"

field() { # field <regex-key> <file> -> giá trị frontmatter, rỗng nếu không có
  grep -m1 "^$1:" "$2" 2>/dev/null | sed "s/^$1: *//; s/^[\"']//; s/[\"']$//" || true
}

find "$ROOT/docs" -name '*.md' 2>/dev/null | sort | while read -r f; do
  REL="${f#$ROOT/}"

  # Xác định doctype theo vị trí + frontmatter.
  case "$REL" in
    */adr/*)    DOCTYPE="adr" ;;
    */specs/*)  DOCTYPE="spec" ;;
    */spikes/*) DOCTYPE="spike" ;;
    *)         DOCTYPE="$(field diataxis "$f")"; DOCTYPE="${DOCTYPE:+diataxis}"; DOCTYPE="${DOCTYPE:-diataxis}" ;;
  esac

  # Category: loại Diátaxis, hoặc chính doctype cho adr/spec.
  case "$DOCTYPE" in
    diataxis) CATEGORY="$(field diataxis "$f")"; CATEGORY="${CATEGORY:-?}" ;;
    *)        CATEGORY="$DOCTYPE" ;;
  esac

  TITLE="$(grep -m1 '^# ' "$f" 2>/dev/null | sed 's/^# *//' || true)"
  [[ -z "$TITLE" ]] && TITLE="$(basename "$REL" .md)"
  OWNER="$(field owner "$f")"; OWNER="${OWNER:-?}"
  REVIEWED="$(field reviewed "$f")"; REVIEWED="${REVIEWED:-?}"

  # Status: spec lấy từ frontmatter; adr lấy dòng dưới '## Status'; diataxis bỏ trống.
  case "$DOCTYPE" in
    spec)  STATUS="$(field status "$f")"; STATUS="${STATUS:-draft}" ;;
    spike) STATUS="$(field status "$f")"; STATUS="${STATUS:-open}" ;;
    adr)  STATUS="$(awk '/^## *Status/{getline; gsub(/^[ \t]+|[ \t]+$/,""); print; exit}' "$f" 2>/dev/null)"; STATUS="${STATUS:-?}" ;;
    *)    STATUS="-" ;;
  esac

  echo "$DOCTYPE | $CATEGORY | $REL | $TITLE | owner=$OWNER | status=$STATUS | reviewed=$REVIEWED"
done
