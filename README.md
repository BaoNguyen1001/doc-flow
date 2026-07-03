# doc-flow

Plugin Claude Code tự động hóa vòng đời tài liệu cho team dùng AI coding.
Đóng gói ADR, Diátaxis, living-spec handoff, llms.txt retrieval và doc-gate
enforcement thành một đơn vị cài đặt được, versioned, cả team chạy chung.

## Vấn đề nó giải quyết
Khi AI sinh code nhanh, tài liệu phình to và lệch đồng bộ. doc-flow biến việc
"viết doc" từ tùy hứng thành workflow có gate: chỉ ghi cái đáng ghi, lưu đúng chỗ,
truy vấn nhanh, và tự chặn khi thiếu tài liệu bắt buộc.

## Thành phần

### Slash commands
| Lệnh | Chức năng |
|---|---|
| `/doc-flow:init` | Dựng cấu trúc docs-as-code trong repo (chạy 1 lần) |
| `/doc-flow:handoff` | Ghi/đóng living-spec — chèn vào bất kỳ vòng đời nào sau bước plan |
| `/doc-flow:spike <câu hỏi>` | Tạo spike (điều tra time-boxed) trước khi thiết kế |
| `/doc-flow:adr <tiêu đề>` | Tạo ADR mới, ID timestamp phi tập trung, supersede tự động |
| `/doc-flow:spec <tên>` | Tạo tech spec mới (thiết kế feature/hệ thống), ID timestamp |
| `/doc-flow:serve [cổng]` | Dựng + mở local web viewer để xem/filter/review docs |
| `/doc-flow:sync` | Đồng bộ `llms.txt` + `docs/_index.md` + viewer |
| `/doc-flow:audit` | Kiểm tra sức khỏe tài liệu |
| `/doc-flow:feature <mô tả>` | (TÙY CHỌN) Wrapper trọn gói — chỉ khi team KHÔNG có vòng đời riêng |

### Ba tầng đảm bảo tài liệu — ĐỘC LẬP với vòng đời coding
doc-flow không cần sở hữu vòng đời để đảm bảo tài liệu. Dù team dùng plugin/skill
nào cho plan-code-review, ba tầng sau vẫn hoạt động:
1. **Hook (event-driven, tự động)** — phản ứng với sự kiện (sửa file, kết thúc phiên,
   mở phiên) bất kể ai gây ra. Không cần team làm gì.
2. **CI gate** — chặn ở ranh giới PR, chỗ chung mà mọi vòng đời đều đi qua.
3. **Command lẻ** — team tự gọi `/doc-flow:handoff`, `/doc-flow:adr`, `/doc-flow:sync`
   vào đúng bước của mình.
Dùng `/doc-flow:feature` chỉ khi bạn muốn doc-flow điều phối trọn gói.

### Bốn genre tài liệu (bốn trục tách biệt)
Chuỗi vòng đời: **Spike (điều tra) → Spec (thiết kế) → ADR (quyết định) → Diátaxis (dạy lại)**.
- **Spike** — điều tra *time-boxed* để giảm bất định, đứng ĐẦU chuỗi. `docs/spikes/`,
  `doctype: spike`, có `status: open|done|abandoned` và `disposition` (→adr / →spec / →drop).
  Spike được giữ **vĩnh viễn** làm *bộ nhớ ngõ cụt*: kể cả khi kết luận là "drop", nó ghi lại
  thứ đã thử và tại sao không đi tiếp, để không ai điều tra lại từ đầu.
- **Tech Spec** — tài liệu *thiết kế* SỐNG, mô tả CÁCH xây một feature/hệ thống,
  tiến hóa qua draft → review → approved → implemented. Khi một phương án trong spec
  được chốt, nó kết tinh thành một ADR (`related-adr`). Spec bàn phương án; ADR ghi quyết định.
- **ADR** — *quyết định* bất biến, một quyết định/file, chuẩn Nygard.
- **Diátaxis** (4 loại) — tài liệu *sản phẩm* dạy lại: tutorial, how-to, reference, explanation.

### Local web viewer
Biểu diễn mọi doc `.md` như một web local đơn giản (html + css, offline) để con người
xem/filter/review. `scripts/build-viewer.sh` sinh `docs/.viewer/` gồm manifest JSON +
`viewer.html` + `marked.min.js` vendored. Chạy `/doc-flow:serve` rồi mở
`http://localhost:8000/docs/.viewer/`. Filter theo doctype/nhóm/owner, sort theo
tên/ngày/status, click để render chi tiết, sidebar liệt kê heading của doc đang mở.
Viewer là bản biểu diễn cho *người* của cùng index mà `llms.txt` là bản cho *agent*.

### Subagents (chạy context riêng)
- `doc-retriever` — truy vấn ADR + reference, just-in-time, read-heavy.
- `adr-writer` — viết ADR chuẩn Nygard khi phát hiện thay đổi kiến trúc.
- `spec-writer` — viết tech spec cho feature đủ lớn cần bàn thiết kế trước khi code.
- `doc-auditor` — audit doc rot và vi phạm quy ước.
- `doc-classifier` — phân loại doc theo Diátaxis (model haiku, nhẹ).

### Skills (nạp on-demand)
- `diataxis-classify` — quy tắc 4 loại tài liệu.
- `adr-authoring` — cách viết ADR bất biến, đúng chuẩn.
- `handoff-protocol` — typed-state handoff giữa các phiên/agent.

### Hooks (tự động, deterministic)
- `SessionStart` → nạp bản đồ `llms.txt` + handoff active vào đầu context.
- `PostToolUse` (Edit/Write) → phát hiện thay đổi kiến trúc, nhắc tạo ADR.
- `Stop` → kiểm doc-gate khi kết thúc phiên. Chặn **tối đa một lần** (đọc
  `stop_hook_active` để chống lặp vô hạn); khi thiếu ADR cho thay đổi kiến trúc,
  yêu cầu agent **tự viết ADR** (qua subagent `adr-writer`) thay vì đợi người dùng.

Biến môi trường tinh chỉnh Stop hook:
- `DOC_FLOW_CLAUDE_MD_LIMIT` (mặc định `200`) — ngưỡng dòng CLAUDE.md (chỉ cảnh báo).
- `DOC_FLOW_ADR_GATE` (mặc định `auto`) — `auto`: chặn 1 lần & tự viết ADR; `warn`:
  chỉ nhắc, không chặn; `off`: tắt kiểm tra ADR.

### MCP servers
- `filesystem` — truy cập có phạm vi vào `docs/` và `.doc-flow/`.
- `git` — đọc lịch sử để tracing quyết định, đối chiếu handoff với branch.

## Cài đặt
```bash
# Từ marketplace local (khi phát triển)
/plugin marketplace add .
/plugin install doc-flow@doc-flow-dev

# Từ GitHub (khi phát hành cho team)
/plugin marketplace add your-org/doc-flow
/plugin install doc-flow@doc-flow-dev
```

Sau khi cài, chạy `/doc-flow:init` một lần để dựng cấu trúc trong repo.

## Ba tầng persistence
1. `CLAUDE.md` — kiến thức cố định team đã thống nhất.
2. Session memory — bài học từng phiên, promote lên tầng 1 nếu đủ giá trị.
3. Handoff spec (`.doc-flow/handoffs/`) — trạng thái task đang chạy.

## Lưu ý
- **Scheme ID tài liệu**: ADR/Spec/Spike đặt tên `docs/<kind>/<ID>-<slug>.md` với
  ID = timestamp UTC + rnd4 (vd `20260703T151044Z-k4f2`), sinh phi tập trung bằng
  `scripts/new-doc-id.sh` thay cho số tăng dần. Mục đích: chống race condition khi nhiều
  agent/branch tạo doc song song. Cross-ref dùng ID đầy đủ. ADR cũ số 4 chữ số
  (`0001-...`) vẫn hợp lệ, giữ nguyên.
- Hook và `.mcp.json` cần `/reload-plugins` hoặc khởi động lại để có hiệu lực.
  Sửa `SKILL.md` thì có hiệu lực ngay.

## Xử lý sự cố
- **`Permission denied` khi chạy hook**: script mất bit thực thi khi ship qua zip/git.
  Hook đã được gọi qua `bash "..."` nên KHÔNG cần `+x`, nhưng nếu vẫn muốn chắc:
  ```bash
  chmod +x doc-flow/scripts/*.sh
  git update-index --chmod=+x doc-flow/scripts/*.sh   # để git nhớ vĩnh viễn
  ```
- **Đường dẫn có `doc-flow/doc-flow/` (lặp) hoặc `//`**: do plugin bị đặt lồng
  một cấp khi giải nén. Đảm bảo thư mục plugin (chứa `.claude-plugin/`) nằm đúng
  nơi bạn khai báo trong marketplace, không lồng thêm một thư mục `doc-flow/` nữa.
  Dấu `//` bản thân vô hại vì hook gọi qua `bash`.
- `templates/doc-gate.yml` inline phần check CLAUDE.md nên KHÔNG phụ thuộc vị trí
  cài plugin — chạy được ngay dù cài qua marketplace hay vendored.
- Toàn bộ artifact của repo (handoffs, skills tùy dự án) nằm dưới `.doc-flow/` để
  tránh nhầm với chuẩn `AGENTS.md` cross-tool và các thư mục `.cursor/`, `.claude/`.
