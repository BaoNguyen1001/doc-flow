---
description: Tạo một spike (điều tra time-boxed) mới để giảm bất định trước khi thiết kế
argument-hint: [câu hỏi / chủ đề cần điều tra]
---

# /doc-flow:spike

Tạo một spike mới để điều tra: **$ARGUMENTS**

## Spike khác gì spec/adr
- **Spike**: ĐIỀU TRA có thời hạn để trả lời một câu hỏi kỹ thuật / giảm bất định
  TRƯỚC khi thiết kế. Kết quả là findings + disposition (hướng đi tiếp), KHÔNG phải
  tài liệu sống. Vòng đời: **Spike (điều tra) → Spec (thiết kế) → ADR (quyết định)**.
- **Spec**: THIẾT KẾ một feature/hệ thống — tài liệu sống, mutable.
- **ADR**: QUYẾT ĐỊNH bất biến, một quyết định/file.
Đừng nhét điều tra dở dang vào spec, cũng đừng ghi quyết định chưa chốt thành ADR.

## Quy trình
1. Chạy `scripts/new-doc-id.sh` (KHÔNG tham số) để lấy **ID ngắn** `<ts>-<rnd>`
   (vd `20260703T151044Z-k4f2`) — dùng cho tên file, heading và tham chiếu.
2. Tạo file `docs/spikes/<ID>-<slug>.md` từ `templates/spike.md`.
3. Điền frontmatter: `status: open`, `question`, `timebox`, `owner`, `reviewed` = hôm nay.
   Điền heading `# SPIKE-<ID>: <tên ngắn>`.
4. Điều tra trong giới hạn `timebox`. Hết giờ thì DỪNG và kết luận với thông tin đang có.
5. Khi xong: đổi `status` sang `done` (đã trả lời được) hoặc `abandoned` (bỏ dở), và
   điền `disposition` — BẮT BUỘC khi đóng spike:
   - `→ ADR`: gọi `/doc-flow:adr` để kết tinh quyết định, điền ID ngắn ADR vào `related-adr`.
   - `→ Spec`: gọi `/doc-flow:spec` để mở/cập nhật thiết kế, điền ID ngắn vào `related-spec`.
   - `→ Drop`: bỏ, kèm LÝ DO ngay trong mục Disposition.
6. Gọi `/doc-flow:sync` để đưa spike vào index.

## Nguyên tắc
- Time-boxed: hết giờ thì dừng, kết luận với thông tin đang có — đừng để spike trôi mãi.
- Giữ spike VĨNH VIỄN kể cả khi `abandoned`/`drop` — đó là bộ nhớ ngõ cụt để khỏi
  điều tra lại thứ đã thử.
- Đóng spike PHẢI có `disposition`; spike mở quá `timebox` sẽ bị doc-auditor cảnh báo.
