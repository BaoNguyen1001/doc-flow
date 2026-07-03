#!/usr/bin/env bash
# Dựng local web viewer cho docs/. Sinh manifest JSON + copy viewer tĩnh vào
# docs/.viewer/. Manifest là chính index mà llms.txt biểu diễn ở dạng text —
# ở đây là dạng người xem/filter/sort được.
#
#   docs/.viewer/index.html      (single-page viewer, inline CSS)
#   docs/.viewer/marked.min.js   (markdown renderer, vendored, offline)
#   docs/.viewer/index.json      (manifest — gitignored)
set -euo pipefail
ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATES="$SCRIPT_DIR/../templates"
OUT="$ROOT/docs/.viewer"
mkdir -p "$OUT"

# Copy phần tĩnh (idempotent).
cp "$TEMPLATES/viewer.html" "$OUT/index.html"
cp "$TEMPLATES/vendor/marked.min.js" "$OUT/marked.min.js"

json_escape() { # escape một chuỗi cho JSON string literal
  local s="$1"
  s="${s//\\/\\\\}"; s="${s//\"/\\\"}"; s="${s//$'\t'/ }"; s="${s//$'\n'/ }"
  printf '%s' "$s"
}

# Sinh index.json từ build-index.sh (một nguồn quét duy nhất).
{
  echo "["
  FIRST=1
  bash "$SCRIPT_DIR/build-index.sh" | while IFS='|' read -r doctype category rel title owner status reviewed; do
    doctype="$(echo "$doctype" | xargs)"
    category="$(echo "$category" | xargs)"
    rel="$(echo "$rel" | xargs)"
    title="$(echo "$title" | xargs)"
    owner="$(echo "$owner" | sed 's/.*owner=//' | xargs)"
    status="$(echo "$status" | sed 's/.*status=//' | xargs)"
    reviewed="$(echo "$reviewed" | sed 's/.*reviewed=//' | xargs)"
    [[ $FIRST -eq 0 ]] && echo ","
    FIRST=0
    printf '  {"doctype":"%s","category":"%s","path":"%s","title":"%s","owner":"%s","status":"%s","reviewed":"%s"}' \
      "$(json_escape "$doctype")" "$(json_escape "$category")" "$(json_escape "$rel")" \
      "$(json_escape "$title")" "$(json_escape "$owner")" "$(json_escape "$status")" "$(json_escape "$reviewed")"
  done
  echo ""
  echo "]"
} > "$OUT/index.json"

# Đảm bảo manifest sinh ra không lọt vào git (viewer.html/marked thì nên commit).
GI="$ROOT/.gitignore"
if ! grep -qxF 'docs/.viewer/index.json' "$GI" 2>/dev/null; then
  printf '\n# doc-flow viewer (generated manifest)\ndocs/.viewer/index.json\n' >> "$GI"
fi

COUNT="$(grep -c '"path"' "$OUT/index.json" || echo 0)"
echo "doc-flow: viewer sẵn sàng — $COUNT doc trong $OUT/index.json"
echo "Xem: chạy /doc-flow:serve  (hoặc: python3 -m http.server 8000 rồi mở http://localhost:8000/docs/.viewer/)"
