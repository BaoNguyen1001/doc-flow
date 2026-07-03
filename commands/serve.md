---
description: Dựng và mở local web viewer để xem/filter/review tài liệu .md
argument-hint: [cổng, mặc định 8000]
---

# /doc-flow:serve

Biểu diễn toàn bộ tài liệu `.md` như một trang web local đơn giản (html + css) để
con người xem, filter, sort và review khi cần.

## Quy trình
1. Chạy `scripts/build-viewer.sh` để sinh `docs/.viewer/` (manifest JSON + viewer tĩnh).
   Chạy lại bất cứ lúc nào docs đổi để làm mới manifest (hoặc gộp vào `/doc-flow:sync`).
2. Phục vụ từ **gốc repo** qua http (bắt buộc — `file://` chặn fetch tài liệu):
   ```bash
   python3 -m http.server ${ARGUMENTS:-8000}
   ```
3. Mở `http://localhost:${ARGUMENTS:-8000}/docs/.viewer/`.

## Viewer làm được gì
- **Filter** theo doctype (adr / spec / diataxis), nhóm, owner; **search** theo tên.
- **Sort** theo tên, ngày review, hoặc status.
- **Selector**: click một doc để render markdown ở khung giữa.
- **Sidebar mục lục**: liệt kê các heading (##/###) của doc đang mở, click để nhảy tới.

## Ghi chú
- Viewer offline hoàn toàn: `marked.min.js` được vendored, không gọi CDN.
- `docs/.viewer/index.html` và `marked.min.js` nên commit; `index.json` là sinh ra
  nên đã được thêm vào `.gitignore`.
- Markdown vẫn là nguồn sự thật duy nhất — viewer chỉ render, không tạo bản sao HTML.
