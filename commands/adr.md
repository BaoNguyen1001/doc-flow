---
description: Tạo một Architecture Decision Record mới với số thứ tự tự tăng
argument-hint: [tiêu đề quyết định]
---

# /doc-flow:adr

Tạo một ADR mới cho quyết định: **$ARGUMENTS**

## Quy trình
1. Chạy `scripts/next-adr-number.sh` để lấy số ADR kế tiếp (dạng 4 chữ số).
2. Kích hoạt skill `adr-authoring` để lấy đúng format Nygard.
3. Tạo file `docs/adr/<NNNN>-<slug>.md` từ `templates/adr.md`.
4. Điền: Status = Proposed, Date = hôm nay, Context, Decision, Consequences.
5. Nếu quyết định này thay thế một ADR cũ:
   - Đánh dấu ADR cũ `Status: Superseded by ADR-<NNNN>` (KHÔNG sửa nội dung khác).
   - Thêm link 2 chiều giữa 2 ADR.
6. Gọi `/doc-flow:sync` để đưa ADR mới vào index.

## Nguyên tắc bất biến
- ADR ở trạng thái Accepted KHÔNG được sửa nội dung. Muốn đổi → viết ADR mới supersede.
- Mỗi ADR chỉ ghi MỘT quyết định. Đừng gộp nhiều quyết định.
