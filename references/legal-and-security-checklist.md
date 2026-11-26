# Legal (Nghị Định 13 / GDPR) & Security Checklist

## Pháp lý bắt buộc
- 4 trang: `/legal/privacy`, `/legal/terms`, `/legal/cookies`, `/legal/refund`.
- Chỉ thu thập dữ liệu tối thiểu; checkbox đồng ý **tuyệt đối không tick sẵn**.
- Banner Cookie cho phép từ chối cookie không thiết yếu.
- Trang `/settings` cho phép người dùng tải xuống dữ liệu JSON và xóa vĩnh viễn tài khoản.

## Bảo mật bắt buộc
- Rate limit trên `/api/auth/*` chống brute force.
- Cookie session có `expiresAt`, `HttpOnly`, `SameSite=Lax`, `Secure` (production).
- Không lộ API Key / Secret ra client bundle; lỗi trả về frontend không phơi stack trace.
- Chống IDOR: mọi truy vấn resource đều kiểm tra `resource.user_id === session.user.id`.
- Chặn role `USER` truy cập `apps/admin` ở cả middleware và API handler.
- Parameterized SQL queries, Security Headers (`X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, `HSTS`), và backup DB định kỳ.
