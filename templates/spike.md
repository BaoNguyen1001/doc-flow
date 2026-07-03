---
doctype: spike
status: open            # open | done | abandoned
timebox: <vd: 2 ngày>
question: <câu hỏi cần trả lời>
owner: "@ten-nguoi"
reviewed: YYYY-MM-DD
disposition:            # để trống khi open; khi đóng: adr:<ID> | spec:<ID> | drop
related-adr: []
related-spec: []
---

# SPIKE-<ID>: <tên ngắn>

> Spike là điều tra CÓ THỜI HẠN để trả lời một câu hỏi kỹ thuật / giảm bất định
> TRƯỚC khi thiết kế. Kết quả là findings + disposition (hướng đi tiếp), KHÔNG phải
> tài liệu sống. Giữ lại kể cả khi bỏ — để khỏi điều tra lại thứ đã thử.

## Question
<Câu hỏi cụ thể, trả lời được. "Redis có đáp ứng <yêu cầu> không?">

## Timebox
<Giới hạn thời gian đã cam kết. Hết giờ thì dừng và kết luận với thông tin đang có.>

## Method
<Cách điều tra: prototype, benchmark, đọc tài liệu, thử nghiệm. Đủ để người sau lặp lại.>

## Findings
<Điều phát hiện — cả tích cực lẫn tiêu cực. Số liệu nếu có. Đây là phần giá trị nhất.>

## Recommendation
<Dựa trên findings, nên làm gì.>

## Disposition
<Kết cục BẮT BUỘC khi đóng spike:
- → ADR: kết tinh quyết định thành ADR nào (gọi /doc-flow:adr), điền vào related-adr.
- → Spec: mở/ cập nhật spec nào (gọi /doc-flow:spec), điền vào related-spec.
- → Drop: bỏ, kèm LÝ DO. Vẫn giữ file này làm bộ nhớ ngõ cụt.>
