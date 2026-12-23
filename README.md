# Website Thương Mại Điện Tử Linh Kiện Máy Tính — Thành Công PC

Đơn vị: **Công ty TNHH MTV Thương mại Dịch vụ Tin học Thành Công**

Hệ thống thương mại điện tử bán linh kiện máy tính xây dựng bằng **PHP 8.2 (MVC/REST API sạch) + MySQL/MariaDB (15 bảng chuẩn hóa) + HTML5/CSS3/Vanilla JS**, tích hợp **động cơ gợi ý linh kiện tương thích tự động** đọc trực tiếp từ cơ sở dữ liệu.

## 1. Tài khoản demo

| Vai trò | Email | Mật khẩu | Ghi chú |
| --- | --- | --- | --- |
| **Quản trị viên (Admin)** | `admin@thanhcongpc.vn` | `Admin@123456` | Truy cập `/admin` (không đặt hàng/giỏ hàng/đánh giá như khách) |
| **Khách hàng demo** | `khachhang@thanhcongpc.vn` | `Khach@123456` | Có sẵn giỏ hàng, lịch sử đơn hàng & sản phẩm yêu thích |

## 2. Cấu trúc thư mục

```text
thanhcong-pc/
├── backend/
│   ├── bootstrap.php             # Nạp .env, autoload PSR-4, HTTPS Session & Remember Me
│   ├── config/app.php            # Cấu hình động theo biến môi trường / DATABASE_URL
│   ├── core/                     # Database (PDO SSL), Security (CSRF/bcrypt/HMAC), Auth (RBAC), Router
│   ├── services/                 # CompatibilityService, CartService, OrderService, UploadService
│   └── controllers/              # Auth, Product, Compatibility, Cart, Order, Engagement, Admin, Media
├── frontend/
│   └── views/app.php             # HTML shell tiếng Việt + CSRF meta + dynamic base href
├── public/
│   ├── index.php                 # Front controller duy nhất (API + Media + SPA)
│   ├── .htaccess                 # Apache rewrite, gzip, cache
│   └── assets/                   # CSS thiết kế xanh/đen/trắng, JS modules, hình ảnh sản phẩm/banner
├── database/
│   ├── schema.sql                # 15 bảng chuẩn hóa (13 cốt lõi + ProductSpecs + CompatibilityRules)
│   ├── seed.sql                  # 10 danh mục, 37 sản phẩm, 12 quy tắc tương thích, 12 đơn hàng mẫu
│   ├── schema_and_seed.sql       # File gộp import 1 lần qua phpMyAdmin
│   └── migrate.php               # Script tự động migrate/seed an toàn cho Cloud container
├── docs/
│   ├── HUONG_DAN_CAI_DAT.md      # Chạy local (XAMPP / PHP / Docker)
│   └── HUONG_DAN_DEPLOY_CLOUD.md # Deploy 24/7 lên Render/Railway + Aiven/TiDB Cloud MySQL
├── Dockerfile                    # Đóng gói PHP 8.2 + Apache (PORT động + auto-migrate)
├── docker-entrypoint.sh
├── docker-compose.yml
├── render.yaml
└── railway.json
```

## 3. Điểm nổi bật kỹ thuật

- **Đủ 15 bảng CSDL**: `roles`, `users`, `categories`, `products`, `product_images`, `carts`, `cart_details`, `orders`, `order_details`, `payments`, `reviews`, `coupons`, `favorites`, `product_specs`, `compatibility_rules`.
- **Gợi ý tương thích tự động**: Đọc 100% động từ bảng `compatibility_rules` & `product_specs` (`=` và `>=`), lọc cứng `stock > 0` và `status = 'active'`. (Có sẵn sản phẩm hết hàng `PSU-EVGA-900-OOS` để kiểm chứng!)
- **Bảo mật & đồng bộ cloud 24/7**:
  - `password_hash(..., PASSWORD_BCRYPT)` + `PDO` prepared statements + CSRF header + Security headers.
  - Cookie `HttpOnly`, `SameSite=Lax`, tự động bật `Secure` qua HTTPS/reverse proxy (`X-Forwarded-Proto`).
  - **Ghi nhớ đăng nhập 30 ngày** bằng HMAC token lưu trên database cloud, hỗ trợ dùng song song điện thoại & máy tính.
  - Ảnh tải lên từ Admin được lưu bền vững dạng `LONGBLOB` trong `product_images` phục vụ qua `/media/image/{id}`, **không bị mất khi server restart/redeploy**.

## 4. Chạy nhanh

Xem chi tiết tại [docs/HUONG_DAN_CAI_DAT.md](docs/HUONG_DAN_CAI_DAT.md) và hướng dẫn đưa lên Internet 24/7 tại [docs/HUONG_DAN_DEPLOY_CLOUD.md](docs/HUONG_DAN_DEPLOY_CLOUD.md).
