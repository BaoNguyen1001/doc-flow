---
description: Đồng bộ llms.txt và docs/_index.md với trạng thái docs hiện tại
argument-hint: (không cần tham số)
---

# /doc-flow:sync

Cập nhật lớp truy vấn tài liệu cho khớp với thực tế trên đĩa.

## Quy trình
1. Chạy `scripts/build-index.sh` để quét toàn bộ `docs/**` và `.doc-flow/skills/**`.
2. Với mỗi doc, đọc frontmatter (type Diátaxis, owner, ngày review, adr liên quan).
3. Tạo lại `docs/_index.md` — bảng metadata đầy đủ, sắp theo loại Diátaxis.
4. Tạo lại `llms.txt` ở gốc repo:
   - H1 = tên project, blockquote = mô tả ngắn.
   - Nhóm theo loại: Tutorials, How-to, Reference, Explanation, ADR, **Specs**, **Spikes**.
   - Mỗi mục là 1 dòng: `- [tên](đường-dẫn): mô tả 1 câu để agent quyết định có fetch không`.
   - Với spec, kèm `status` (draft/review/approved/implemented) để agent biết độ tin cậy.
   - Với spike, kèm `status` (open/done/abandoned) + `disposition` để agent biết đây là
     điều tra đã kết luận (dẫn tới ADR/spec nào) hay còn đang mở.
   - KHÔNG dump mọi file. Chỉ liệt kê doc có giá trị điều hướng.
5. Báo cáo: doc mới thêm vào index, doc bị orphan (không ai link tới), doc quá hạn review.
6. Làm mới local viewer: chạy `scripts/build-viewer.sh` để cập nhật `docs/.viewer/index.json`
   (viewer là bản biểu diễn cho người của cùng index mà `llms.txt` là bản cho agent).
