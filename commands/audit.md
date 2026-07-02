---
description: Kiểm tra sức khỏe toàn bộ tài liệu (CLAUDE.md phình to, ADR quá hạn, doc lệch loại)
argument-hint: (không cần tham số)
---

# /doc-flow:audit

Ủy thác cho subagent `doc-auditor` chạy full kiểm tra và trả về báo cáo.

Các mục kiểm tra:
1. **CLAUDE.md phình to** — chạy `scripts/check-claude-md.sh`. Chỉ cảnh báo (không bắt buộc) nếu > 200 dòng.
   Đề xuất dòng nào nên cắt (thứ AI đã tự làm đúng mà không cần nhắc).
2. **ADR quá hạn / mồ côi** — ADR ở trạng thái Proposed quá 30 ngày, hoặc bị code
   thay đổi nhưng chưa Superseded.
3. **Doc lệch loại Diátaxis** — file trong `how-to/` chứa quá nhiều đoạn giải thích "why"
   (dấu hiệu lẫn explanation), hoặc reference chứa hướng dẫn từng bước.
4. **Handoff spec bị bỏ quên** — file trong `.doc-flow/handoffs/` còn `status: active`
   nhưng branch đã merge.
5. **Doc orphan** — doc không được link từ `llms.txt` hay `_index.md`.

Trả về báo cáo có mức độ ưu tiên (blocker / nên sửa / tùy chọn), KHÔNG tự động sửa.
