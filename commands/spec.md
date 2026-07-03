---
description: Tạo một Technical Spec mới (thiết kế feature/hệ thống) với ID timestamp phi tập trung
argument-hint: [tên feature / hệ thống]
---

# /doc-flow:spec

Tạo một tech spec mới cho: **$ARGUMENTS**

## Tech spec khác gì ADR
- **Spec**: tài liệu SỐNG, mutable, mô tả CÁCH xây một feature/hệ thống. Gộp nhiều
  quyết định, tiến hóa qua draft → review → approved → implemented.
- **ADR**: bất biến, MỘT quyết định/file. Khi spec chốt một lựa chọn → viết ADR
  supersede-able và trỏ ở `related-adr`.
Đừng nhét quyết định bất biến vào spec, cũng đừng nhét cả thiết kế vào một ADR.

## Quy trình
1. Chạy `scripts/new-doc-id.sh` (KHÔNG tham số) để lấy **ID ngắn** `<ts>-<rnd>`
   (vd `20260703T151044Z-k4f2`) — dùng cho tên file, heading và tham chiếu.
2. Tạo file `docs/specs/<ID>-<slug>.md` từ `templates/spec.md`. Heading: `# SPEC-<ID>: <tên>`.
3. Điền frontmatter: `status: draft`, `owner`, `reviewed` = hôm nay, `related-adr: []`.
4. Điền các mục: Context, Goals & Non-Goals, Design, Alternatives, Risks, Rollout.
5. Khi một phương án trong "Alternatives" được chốt → gọi `/doc-flow:adr` để kết tinh
   thành ADR, rồi thêm **ID ngắn** của ADR vào `related-adr` của spec (vd `[20260703T151044Z-k4f2]`).
6. Gọi `/doc-flow:sync` để đưa spec vào index.

## Chuyển trạng thái
- `draft` → đang viết. `review` → gửi duyệt. `approved` → chốt, sẵn sàng code.
- `implemented` → đã build xong (cập nhật khi merge). `superseded` → có spec mới thay.
- Cập nhật `status` và `reviewed` mỗi lần đổi. Spec `approved`/`implemented` nên ổn định;
  thay đổi lớn → viết spec mới supersede thay vì viết lại.
