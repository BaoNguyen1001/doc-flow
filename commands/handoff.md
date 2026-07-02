---
description: Ghi hoặc cập nhật living-spec handoff cho task hiện tại (dùng độc lập, chèn vào bất kỳ vòng đời nào sau bước plan)
argument-hint: [mô tả task | "close" để đóng spec]
---

# /doc-flow:handoff

Quản lý living-spec handoff cho branch hiện tại. Command này ĐỘC LẬP với vòng đời
coding — gọi nó sau khi bạn (hoặc plugin/skill khác) đã plan xong, để trạng thái
task được ghi lại và bàn giao được giữa các phiên/agent.

Đối số: **$ARGUMENTS**

## Chế độ
- Nếu đối số là `close` (hoặc `done`): tìm handoff active của branch hiện tại,
  đổi `status: active` → `status: done`. Dừng.
- Ngược lại: tạo/cập nhật handoff cho task được mô tả.

## Quy trình tạo/cập nhật
1. Kích hoạt skill `handoff-protocol` để lấy đúng format typed-state.
2. Xác định branch hiện tại (`git rev-parse --abbrev-ref HEAD`), slug hóa `/` thành `-`.
3. Nếu đã có `.doc-flow/handoffs/<slug>.md`:
   - Đọc, cập nhật các field (`next-action`, `updated`, mục Context/Do-not/Evidence).
   - GIỮ nguyên `status: active`.
4. Nếu chưa có: tạo mới từ `templates/handoff.md`, điền:
   - `status: active`, `branch`, `goal` (1 câu), `next-action`, `depends-on-adr`
     (hỏi/tra ADR ràng buộc nếu có), `updated` = hôm nay.
5. Ghi rõ mục `Do-not` — các quyết định KHÔNG được đảo ngược (kèm ADR liên quan).

## Vì sao tách riêng
Bạn có thể plan bằng plugin/skill khác, rồi chỉ gọi `/doc-flow:handoff` để chốt
living-spec. Không cần chạy trọn `/doc-flow:feature`. Đây là điểm chèn tầng 3 —
team tự gọi vào đúng bước của mình.
