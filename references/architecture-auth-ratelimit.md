# Architecture: Monorepo, OAuth, OmniRoute & Rate Limiting

- **Monorepo:** `apps/chat` (port 3000) + `apps/admin` (port 3001) + `packages/db` + `packages/core`.
- **OAuth:** Google (`accounts.google.com`), Discord (`discord.com`), GitHub (`github.com`) với `oauth_state` cookie chống CSRF.
- **OmniRoute:** Đọc `OMNIROUTE_BASE_URL` / `~/.omniroute/.env` (mặc định `http://127.0.0.1:20128`), sync `/v1/models`, stream SSE `/v1/chat/completions`.
- **Rate Limit Engine:** Kiểm tra `is_blocked`, `is_enabled`, `allowed_models`, `rpm_limit`, `msg_per_day`, `msg_per_month`, `tokens_per_day`, `tokens_per_month` trước khi gọi AI.
