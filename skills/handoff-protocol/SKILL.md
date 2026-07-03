---
name: handoff-protocol
description: Tạo và đọc living-spec handoff dạng typed-state để bàn giao trạng thái giữa các phiên/agent làm việc song song. Dùng khi bắt đầu hoặc tiếp tục một task nhiều phiên, hoặc khi nhiều agent cùng làm trên một repo.
---

# Giao thức bàn giao (handoff protocol)

Khi team chạy nhiều phiên/agent song song, handoff trở thành bài toán quản lý
state phân tán — KHÔNG phải ghi chú cá nhân. Handoff phải là **typed state có cấu trúc**,
không phải văn xuôi tự do.

## Vì sao cần
Context window bị reset giữa các phiên. Không có handoff bền, phiên sau sẽ:
- Đề xuất lại phương án đã bị loại bỏ.
- Mặc định chọn khác với quyết định phiên trước (vì không nhớ).
- Trùng lặp công việc với agent song song.

## Vị trí lưu
`.doc-flow/handoffs/<branch-slug>.md` — mỗi branch một file. KHÔNG dùng tên chung
kiểu `HANDOFF.md` ở gốc (dễ nhầm giữa các branch).

## Format bắt buộc
```markdown
---
status: active           # active | done | blocked
branch: feature/xxx
goal: <mục tiêu 1 câu>
next-action: <hành động cụ thể kế tiếp>
depends-on-adr: [20260703T151044Z-k4f2]   # ADR ràng buộc task này
updated: 2026-07-01
---

## Context
- Đã xong: <các bước hoàn thành>
- Blocker: <vướng mắc hiện tại, nếu có>

## Do-not
- <ràng buộc: điều KHÔNG được làm, kèm lý do/ADR>

## Evidence
- Test command: <lệnh verify>
- File liên quan: <đường dẫn>
```

## Quy tắc xác thực trước khi tin một handoff
Trước khi tốn token theo một handoff, kiểm 3 điều:
1. `branch` khớp branch hiện tại?
2. `status: active` (không phải done/blocked)?
3. `updated` gần đây, không phải file cũ từ branch đã đóng?

Nếu không pass cả 3 → coi như không có handoff hợp lệ, bắt đầu mới.

## Ba tầng persistence (đừng nhầm lẫn)
- `CLAUDE.md` = kiến thức cố định team đã thống nhất (tầng 1).
- Session memory = bài học từng phiên, promote lên tầng 1 nếu đủ giá trị (tầng 2).
- Handoff spec này = trạng thái task đang chạy (tầng 3).
