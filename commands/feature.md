---
description: (TÙY CHỌN) Wrapper chạy trọn vòng đời feature với doc-gate. Chỉ dùng nếu team KHÔNG có vòng đời riêng — nếu đã dùng plugin/skill khác cho plan-code-review, hãy dùng các command lẻ thay vì command này.
argument-hint: [mô tả feature]
---

# /doc-flow:feature (wrapper tùy chọn)

> ⚠️ Command này giả định doc-flow SỞ HỮU vòng đời. Nếu team bạn đã có quy trình
> plan → code → review riêng (plugin/skill khác), ĐỪNG dùng command này — nó sẽ
> giẫm chân. Thay vào đó dựa vào cơ chế event-driven (xem cuối file).

Điều phối viên cho một task feature trọn gói. Feature: **$ARGUMENTS**

## Bước 1 — Nạp context
- Đọc `CLAUDE.md`, `llms.txt`, handoff active trong `.doc-flow/handoffs/` (nếu có).
- Có handoff `status: active` → tiếp tục từ đó thay vì bắt đầu mới.

## Bước 2 — Truy vấn tài liệu
- Ủy thác subagent `doc-retriever` tìm ADR + reference liên quan (just-in-time).

## Bước 3 — Plan + ghi living spec
- Lập plan ngắn. Gọi `/doc-flow:handoff` để chốt living-spec (`status: active`).

## Bước 4 — Implement
- Code theo plan. Bám quyết định đã chốt trong ADR liên quan.

## Bước 5 — Doc-gate (BẮT BUỘC)
- Nếu chạm file kiến trúc (schema, navigation, dependency, pattern) →
  gọi subagent `adr-writer` tạo ADR. KHÔNG merge nếu thiếu.

## Bước 6 — Verify + đóng spec
- Chạy test. Gọi `/doc-flow:sync`. Gọi `/doc-flow:handoff close` để đóng spec.

---

## Nếu team có vòng đời riêng — dùng các mảnh này thay vì wrapper

doc-flow đảm bảo tài liệu qua 3 tầng ĐỘC LẬP với vòng đời coding của bạn:

1. **Hook (tự động, không cần làm gì)** — `PostToolUse` nhắc ADR khi chạm file
   kiến trúc; `Stop` chặn kết thúc nếu thiếu tài liệu; `SessionStart` nạp context.
   Ba hook này chạy bất kể code đến từ plugin nào hay gõ tay.
2. **CI gate (`doc-gate.yml`)** — chặn ở ranh giới PR, phòng tuyến chắc nhất.
3. **Command lẻ chèn vào đúng bước của bạn:**
   - Sau khi plan (plugin khác) → `/doc-flow:handoff`
   - Vừa ra quyết định kiến trúc → `/doc-flow:adr`
   - Sau review/merge → `/doc-flow:sync`
   - Định kỳ → `/doc-flow:audit`
