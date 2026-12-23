# Website Thương Mại Điện Tử Linh Kiện Máy Tính — Thành Công PC

Đơn vị: **Công ty TNHH MTV Thương mại Dịch vụ Tin học Thành Công**  
Địa chỉ cửa hàng: **6, Hùng Vương, Khóm 5, Thành phố Cà Mau**

Hệ thống thương mại điện tử bán linh kiện máy tính xây dựng bằng **PHP 8.2 (MVC/REST API sạch) + MySQL/TiDB Cloud + HTML5/CSS3/Vanilla JS**, tích hợp **động cơ gợi ý linh kiện tương thích tự động**, **VietQR VietinBank động**, **xuất hóa đơn công ty (VAT)**, **trò chuyện trực tiếp Khách hàng ↔ Admin** và đồng bộ múi giờ thực tế **Việt Nam (`Asia/Ho_Chi_Minh`, GMT+7)**.

## 1. Tài khoản demo

| Vai trò | Email | Mật khẩu | Ghi chú |
| --- | --- | --- | --- |
| **Quản trị viên (Admin)** | `admin@thanhcongpc.vn` | `Admin@123456` | Truy cập `/admin` (quản lý SP, danh mục, đơn hàng, khách hàng, khuyến mãi, quy tắc tương thích & nhắn tin hỗ trợ) |
| **Khách hàng demo** | `khachhang@thanhcongpc.vn` | `Khach@123456` | Hồ sơ sạch (`Nguyen Van A`, `Khóm 5, Thành phố Cà Mau`), không có đơn hàng sẵn |

## 2. Cấu trúc thư mục

```text
thanhcong-pc/
├── backend/
│   ├── bootstrap.php             # Nạp .env, TZ=Asia/Ho_Chi_Minh, autoload, HTTPS Session & Remember Me
│   ├── config/app.php            # Cấu hình động theo biến môi trường (DB, cửa hàng, VietQR VietinBank)
│   ├── core/                     # Database (PDO SSL + SET time_zone='+07:00'), Security, Auth (RBAC), Router
│   ├── services/                 # CompatibilityService, CartService, OrderService (VAT/VietQR), UploadService
│   └── controllers/              # Auth, Product, Compatibility, Cart, Order, Engagement, Admin, Chat, Media
├── frontend/
│   └── views/app.php             # HTML shell tiếng Việt + CSRF meta + cấu hình ngân hàng VietQR
├── public/
│   ├── index.php                 # Front controller duy nhất (API + Media + SPA)
│   ├── .htaccess                 # Apache rewrite, gzip, cache
│   └── assets/                   # CSS thiết kế xanh/đen/trắng + print hóa đơn, JS modules, hình ảnh banner
├── database/
│   ├── schema.sql                # 15 bảng TMĐT cốt lõi/tương thích + chat_messages + system_migrations
│   ├── seed.sql                  # Trạng thái sạch: 10 danh mục, 12 quy tắc tương thích, 4 mã giảm giá, Admin + demo user
│   ├── schema_and_seed.sql       # File gộp import 1 lần qua phpMyAdmin
│   └── migrate.php               # Script tự động nâng cấp schema tương thích ngược & dọn dẹp 1 lần an toàn
├── docs/
│   ├── HUONG_DAN_CAI_DAT.md      # Chạy local (XAMPP / PHP / Docker)
│   └── HUONG_DAN_DEPLOY_CLOUD.md # Deploy 24/7 lên Render/Railway + TiDB Cloud / Aiven MySQL
├── Dockerfile                    # Đóng gói PHP 8.2 + Apache (TZ Asia/Ho_Chi_Minh, PORT động, auto-migrate)
├── docker-entrypoint.sh
├── docker-compose.yml
├── render.yaml
└── railway.json
```

## 3. Điểm nổi bật kỹ thuật

- **Chuẩn 15 bảng TMĐT + mở rộng chat/banner/gợi ý**: `roles`, `users`, `categories`, `products`, `product_images`, `carts`, `cart_details`, `orders`, `order_details`, `payments`, `reviews`, `coupons`, `favorites`, `product_specs`, `compatibility_rules`, kèm `chat_messages`, `site_banners`, `homepage_suggestions` và `system_migrations`.
- **Quản trị Banner & Gợi ý sản phẩm (`/admin/banners`)**: Admin có thể chỉnh sửa/thêm/xóa/ẩn-hiện banner trượt trang chủ (kèm upload ảnh lưu bền vững vào DB qua `/media/banner/{id}`), các thẻ gợi ý cạnh banner, banner giữa trang và ghim danh sách sản phẩm gợi ý trên trang chủ.
- **Chuẩn múi giờ Việt Nam (`Asia/Ho_Chi_Minh`, GMT+7)**: Đồng bộ xuyên suốt từ OS/PHP (`TZ=Asia/Ho_Chi_Minh`), PDO session (`SET time_zone = '+07:00'`), API JSON đến hiển thị Frontend/Admin/Hóa đơn.
- **Gợi ý tương thích tự động**: Đọc 100% động từ `compatibility_rules` & `product_specs` (`=` và `>=`), lọc `stock > 0` và `status = 'active'`.
- **Thanh toán VietQR VietinBank & Hóa đơn VAT**:
  - Tự tạo mã QR VietQR động theo đúng số tiền và nội dung `THANHCONGPC <MA_DON>` khi chọn thanh toán khác COD (`bank_transfer`, `momo_qr`, `vnpay`).
  - Hỗ trợ nhập thông tin xuất hóa đơn công ty (Tên công ty, MST, Địa chỉ, Email) khi đặt hàng và xem/in hóa đơn HTML/PDF gọn đẹp.
- **Trò chuyện trực tiếp User ↔ Admin**: Lưu lịch sử trên MySQL, phân quyền RBAC chặt chẽ (Khách chỉ xem/gửi hội thoại của mình; Admin quản lý toàn bộ hội thoại tại `/admin/chat`), có trạng thái đã đọc/chưa đọc.
- **Bảo mật & đồng bộ cloud 24/7**: `PASSWORD_BCRYPT`, PDO prepared statements, CSRF header, cookie `HttpOnly` + `Secure` tự động qua HTTPS, Ghi nhớ đăng nhập 30 ngày, ảnh sản phẩm lưu bền vững dạng `LONGBLOB` qua `/media/image/{id}`.

## 4. Chạy nhanh

Xem chi tiết tại [docs/HUONG_DAN_CAI_DAT.md](docs/HUONG_DAN_CAI_DAT.md) và hướng dẫn đưa lên Internet 24/7 tại [docs/HUONG_DAN_DEPLOY_CLOUD.md](docs/HUONG_DAN_DEPLOY_CLOUD.md).
