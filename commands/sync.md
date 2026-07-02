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
   - Nhóm theo loại: Tutorials, How-to, Reference, Explanation, ADR.
   - Mỗi mục là 1 dòng: `- [tên](đường-dẫn): mô tả 1 câu để agent quyết định có fetch không`.
   - KHÔNG dump mọi file. Chỉ liệt kê doc có giá trị điều hướng.
5. Báo cáo: doc mới thêm vào index, doc bị orphan (không ai link tới), doc quá hạn review.
