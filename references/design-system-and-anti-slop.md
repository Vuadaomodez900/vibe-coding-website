# Design System & Anti-AI-Slop Rules

## Nguyên tắc trích xuất Design Tokens
- Luôn định nghĩa CSS Variables ở `:root` (`--bg`, `--bg-deep`, `--panel`, `--panel-head`, `--line`, `--text`, `--dim`, accent).
- Dùng 1px hairline border (`--line`) thay vì lạm dụng drop-shadow nặng.
- Typography: ưu tiên system sans (`-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto`) và monospace (`SF Mono, Cascadia Code, Consolas`).

## 20 Dấu hiệu AI Slop cần tránh
1. Không dùng hero căn giữa khổng lồ + badge viên thuốc + 2 nút CTA mẫu.
2. Không nhuộm gradient tím-xanh mặc định lên tiêu đề.
3. Không giữ font Inter mặc định hay bo góc `rounded-3xl` khắp nơi (`8px`–`10px` là vừa).
4. Không phủ `backdrop-blur` lên mọi thẻ tĩnh; không hover nhấc thẻ tĩnh không bấm được.
5. Không làm số liệu tự đếm từ 0 hay scroll-reveal đồng loạt.
6. Không viết câu chữ marketing sáo rỗng; footer phải có đầy đủ liên kết pháp lý & thông tin thật.
