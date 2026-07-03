---
name: adr-authoring
description: Viết Architecture Decision Records đúng chuẩn Nygard — ngắn gọn, bất biến, một quyết định mỗi file. Dùng khi ghi lại bất kỳ quyết định kiến trúc nào (chọn library, đổi schema, đổi pattern, đổi interface).
---

# Viết Architecture Decision Record (ADR)

ADR là tài liệu ngắn ghi lại MỘT quyết định kiến trúc quan trọng cùng bối cảnh và
hệ quả. Mục tiêu: người vào dự án sau vài tháng/năm hiểu được TẠI SAO hệ thống
được xây như hiện tại.

## Khi nào cần ADR
Chỉ ghi quyết định "có ý nghĩa kiến trúc" — ảnh hưởng cấu trúc, đặc tính phi chức năng,
dependency, interface, hoặc kỹ thuật xây dựng. Cụ thể:
- Chọn/đổi thư viện hoặc framework cốt lõi.
- Đổi schema database, đổi pattern (vd: CRUD → event sourcing).
- Đổi cấu trúc navigation, đổi ranh giới service.
- Quyết định phi chức năng: bảo mật, hiệu năng, khả năng mở rộng.

KHÔNG dùng ADR như changelog hay thay commit message.

## Format (dựa trên Nygard 2011)
```markdown
# ADR-<ID>: <tiêu đề ngắn, rõ>

## Status
Proposed | Accepted | Deprecated | Superseded by ADR-<ID>

## Date
YYYY-MM-DD

## Deciders
@author (người viết), @approver (người duyệt). Tùy chọn — có thể bỏ nếu team dựa vào git.

## Context
Mô tả tình huống, vấn đề, các lực đang tác động: yêu cầu, ràng buộc,
động lực kỹ thuật/nghiệp vụ. Tập trung vào sự thật.

## Decision
Nêu rõ quyết định ở thì hiện tại như đang kể cho lập trình viên tương lai:
"Chúng ta sẽ dùng X." Giải thích cả lý do KHÔNG chọn phương án tốt khác.

## Consequences
Mọi hệ quả — tích cực, tiêu cực, trung tính. Cả các quyết định phát sinh
cần giải quyết sau, và link tới ADR liên quan.
```

## Nguyên tắc bất biến (quan trọng cho tracing)
- Vòng đời: Proposed → Accepted → Deprecated/Superseded.
- Khi đã Accepted, KHÔNG sửa nội dung. Muốn đổi → viết ADR mới supersede cái cũ,
  đánh dấu cái cũ `Superseded by ADR-<ID>`, link 2 chiều.
- Một ADR = một quyết định. Đừng gộp.
- Lưu trong source control, cùng repo với code (`docs/adr/`), đặt tên
  `<timestamp>-<rnd>-slug.md`, sinh bằng `scripts/new-doc-id.sh`; ID phi tập trung
  chống race, vẫn sort theo thời gian.
- Viết theo lối "kim tự tháp ngược": kết luận/quyết định lên đầu.

## Deciders vs owner — KHÔNG nhầm lẫn
- ADR có `Deciders` (tác giả/người duyệt) nhưng KHÔNG có `owner`.
- `owner` (trong Diátaxis docs) = người bảo trì, sẽ cập nhật doc theo thời gian.
  ADR bất biến nên không có gì để bảo trì → gán owner là sai ngữ nghĩa và dễ khiến
  ai đó tưởng mình có quyền sửa.
- `Deciders` chỉ để tracing/accountability: người sau thắc mắc thì biết hỏi ai.
- Vì ADR nằm trong git, `git blame`/`git log` đã cho biết ai viết, khi nào, PR nào
  duyệt — nên mục Deciders là tùy chọn, team nào muốn nhẹ thì bỏ và dựa vào git.
