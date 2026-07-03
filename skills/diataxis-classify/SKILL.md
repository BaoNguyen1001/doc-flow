---
name: diataxis-classify
description: Áp dụng framework Diátaxis để phân loại và cấu trúc tài liệu vào 4 loại (tutorial, how-to, reference, explanation). Dùng khi tạo doc mới, tổ chức lại docs, hoặc quyết định một nội dung nên đặt ở đâu.
---

# Phân loại tài liệu theo Diátaxis

Diátaxis chia mọi tài liệu kỹ thuật thành 4 loại dựa trên nhu cầu người đọc.
Trộn lẫn các loại là nguyên nhân số một khiến tài liệu khó dùng.

## Bảng quyết định nhanh

| Người đọc muốn... | Loại | Thư mục | Giọng văn |
|---|---|---|---|
| Học từ đầu, làm quen | Tutorial | `docs/tutorials/` | Sư phạm, cầm tay chỉ việc |
| Giải quyết 1 việc cụ thể | How-to | `docs/how-to/` | Hướng công việc, giả định đã biết cơ bản |
| Tra cứu sự thật | Reference | `docs/reference/` | Khô, trung tính, đầy đủ |
| Hiểu tại sao | Explanation | `docs/explanation/` | Tường thuật, bàn đánh đổi |

## Phân biệt hai cặp dễ nhầm

**Tutorial vs How-to** — cả hai đều "từng bước". Khác ở ý định:
- Tutorial: người đọc "trên đường ray", có đích cố định do bạn chọn, học qua trải nghiệm.
- How-to: người đọc tự chọn đích, bạn chỉ đường để họ giải quyết vấn đề của họ.

**Reference vs Explanation** — cả hai đều "mô tả hệ thống". Khác ở mục tiêu:
- Reference: cung cấp sự thật để tra. Không quan tâm người đọc đang làm gì.
- Explanation: xây dựng mental model. Bàn lý do, bối cảnh, phương án thay thế.

## Dấu hiệu doc bị trộn loại (cần tách)
- How-to có nhiều đoạn "sở dĩ... là vì..." → phần explanation nên tách ra.
- Reference có các bước "đầu tiên hãy..., sau đó..." → phần how-to nên tách ra.
- Tutorial có bảng tra cứu tham số dài → phần reference nên tách ra.

## Metadata frontmatter chuẩn cho mỗi doc
```yaml
---
diataxis: how-to        # tutorial | how-to | reference | explanation
owner: "@ten-nguoi"
reviewed: 2026-07-01
related-adr: [20260703T151044Z-k4f2, 20260703T152233Z-m9x1]
---
```
