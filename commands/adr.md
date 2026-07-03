---
description: Tạo một Architecture Decision Record mới với ID timestamp phi tập trung
argument-hint: [tiêu đề quyết định]
---

# /doc-flow:adr

Tạo một ADR mới cho quyết định: **$ARGUMENTS**

## Quy trình
1. Chạy `scripts/new-doc-id.sh` (KHÔNG tham số) để lấy **ID ngắn** `<ts>-<rnd>`
   (vd `20260703T151044Z-k4f2`). Đây là ID để đặt tên file, heading VÀ tham chiếu.
2. Kích hoạt skill `adr-authoring` để lấy đúng format Nygard.
3. Tạo file `docs/adr/<ID>-<slug>.md` từ `templates/adr.md` (ID ngắn + slug do bạn đặt).
   Heading: `# ADR-<ID>: <tiêu đề>`.
4. Điền: Status = Proposed, Date = hôm nay, Context, Decision, Consequences.
5. Nếu quyết định này thay thế một ADR cũ:
   - Đánh dấu ADR cũ `Status: Superseded by ADR-<ID>` (KHÔNG sửa nội dung khác).
   - Thêm link 2 chiều giữa 2 ADR.
6. Gọi `/doc-flow:sync` để đưa ADR mới vào index.

## Nguyên tắc bất biến
- ADR ở trạng thái Accepted KHÔNG được sửa nội dung. Muốn đổi → viết ADR mới supersede.
- Mỗi ADR chỉ ghi MỘT quyết định. Đừng gộp nhiều quyết định.
- Cross-reference (`related-adr`, `Superseded by ADR-<ID>`) dùng **ID ngắn** `<ts>-<rnd>`,
  KHÔNG kèm slug. Muốn mở file từ ID: glob `docs/adr/<ID>-*.md`.
