---
description: Khởi tạo cấu trúc docs-as-code trong repo hiện tại (chạy 1 lần)
argument-hint: (không cần tham số)
---

# /doc-flow:init

Dựng bộ khung tài liệu chuẩn trong repo hiện tại. Chỉ chạy nếu chưa tồn tại.

## Việc cần làm
1. Tạo cây thư mục:
   ```
   docs/adr/  docs/specs/  docs/spikes/  docs/tutorials/  docs/how-to/  docs/reference/  docs/explanation/
   .doc-flow/handoffs/  .doc-flow/skills/
   ```
2. Tạo `docs/adr/0001-record-architecture-decisions.md` (ADR khởi đầu, Status: Accepted).
   Để `docs/specs/` và `docs/spikes/` rỗng — spec tạo khi cần qua `/doc-flow:spec`,
   spike tạo khi cần qua `/doc-flow:spike`.
3. Tạo `CLAUDE.md` gốc từ `templates/claude-md.md` — dưới 100 dòng, chỉ gồm stack,
   lệnh build/test, quy ước đặt tên, các lỗi AI hay mắc.
4. Tạo `llms.txt` rỗng có cấu trúc, và `docs/_index.md` rỗng.
5. Tạo `.github/workflows/doc-gate.yml` từ `templates/doc-gate.yml`.
6. Thêm PR template có checkbox "Thay đổi này ảnh hưởng kiến trúc? Nếu có, đính kèm ADR".

Sau khi xong, in hướng dẫn 3 bước tiếp theo cho team.
