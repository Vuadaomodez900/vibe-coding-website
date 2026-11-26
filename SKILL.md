---
name: vibe-coding-website
description: End-to-end full-stack website engineering skill synthesizing open-design aesthetics, anti-AI-slop & legal/security checklists, OAuth (Google/Discord/GitHub), OmniRoute AI streaming, per-user rate limiting, separate admin subdomain architecture, and autonomous Checkpoint & Auto-Resume workflows.
---

# Vibe Coding Website (`vibe-coding-website`)

Kỹ năng hợp nhất toàn diện để thiết kế, xây dựng, bảo mật và triển khai hệ thống website hiện đại (đặc biệt là ứng dụng AI SaaS có trang chính + subdomain Admin riêng).

## Quy trình 5 Giai đoạn Chuẩn

### 1. Checkpoint & Auto-Resume (Làm đầu tiên cho dự án lớn)
- Tạo `STATE/TASKS.json`, `STATE/CHECKPOINT.md` và `scripts/auto-resume.mjs` / `scripts/auto-resume.sh`.
- Sau mỗi sub-task: cập nhật checkpoint và `git commit && git push`.
- Khi chạy dài hạn, khởi chạy watchdog trong `tmux`/`nohup` để tự động tiếp tục khi limits reset.

### 2. Design System & Anti-AI-Slop (tham chiếu `references/design-system-and-anti-slop.md`)
- Trích xuất Design Tokens (bảng màu, typography, spacing, border-radius, motion) từ tài liệu/mẫu thiết kế gốc trước khi code UI.
- Tuân thủ 20 quy tắc Anti-AI-Slop: không lạm dụng font Inter mặc định, không gradient tím-xanh đại trà, không bo góc `rounded-3xl` tràn lan, không thẻ tĩnh hover nhấc lên đổ bóng, không câu chữ sáo rỗng.

### 3. Kiến trúc Monorepo & Core (`packages/db`, `packages/core`)
- Tách `apps/web` (domain chính) và `apps/admin` (`admin.<domain>`).
- **OAuth + RBAC:** Hỗ trợ Google, Discord, GitHub; cookie phiên `HttpOnly` + `SameSite=Lax` + `Secure` (production); phân quyền `USER` / `ADMIN` / `SUPER_ADMIN` chặn ở cả middleware và API.
- **AI Gateway (OmniRoute):** Tự động phát hiện cấu hình cục bộ (`~/.omniroute/.env`, port `20128`), đồng bộ model động, stream SSE và đếm token.
- **Per-User Rate Limit Engine:** Kiểm tra `msg_per_day`, `msg_per_month`, `tokens_per_day`, `tokens_per_month`, `rpm_limit`, `allowed_models` **trước khi** gọi AI Gateway.

### 4. Pháp lý & Bảo mật (tham chiếu `references/legal-and-security-checklist.md`)
- Đủ 4 trang pháp lý (`/legal/privacy`, `/legal/terms`, `/legal/cookies`, `/legal/refund`), checkbox đồng ý **không tick sẵn**, Banner Cookie, và trang `/settings` cho phép xuất & xóa dữ liệu cá nhân.
- Chống IDOR, validate payload server-side, whitelist MIME đính kèm, Security Headers, và backup DB tự động (`scripts/backup-db.sh`).

### 5. Kiểm thử & Triển khai Subdomain
- Kiểm chứng production build cho cả 2 app và chạy test suite (`node --test`).
- Cấu hình Reverse Proxy (Nginx / Caddy / Cloudflare Tunnel) map domain chính và `admin.<domain>`.
