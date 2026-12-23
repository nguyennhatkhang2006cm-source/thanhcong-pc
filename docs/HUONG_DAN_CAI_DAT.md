# Hướng dẫn cài đặt & chạy local (XAMPP / PHP CLI / Docker)

## Cách 1: Chạy bằng XAMPP (tiện demo & chụp báo cáo thực tập)

1. Copy toàn bộ thư mục `thanhcong-pc` vào `C:\xampp\htdocs\thanhcong-pc`.
2. Khởi động **Apache** và **MySQL** trong XAMPP Control Panel.
3. Mở `http://localhost/phpmyadmin`, tạo database mới tên `thanhcong_pc` (collation `utf8mb4_unicode_ci`).
4. Chọn database `thanhcong_pc` → tab **Import** → chọn file `database/schema_and_seed.sql` → nhấn **Go**.
5. Sao chép `.env.example` thành `.env`, cấu hình:
   ```env
   APP_ENV=development
   APP_DEBUG=true
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_NAME=thanhcong_pc
   DB_USER=root
   DB_PASS=
   ```
6. Mở trình duyệt truy cập: `http://localhost/thanhcong-pc/` (trang Admin: `http://localhost/thanhcong-pc/admin`).

## Cách 2: Chạy bằng PHP CLI (nhanh nhất trên Linux/macOS/Windows)

```bash
cp .env.example .env
# Sửa thông tin DB_* trong .env rồi chạy:
php database/migrate.php
php -S 127.0.0.1:8080 -t public public/index.php
```

Truy cập `http://127.0.0.1:8080`.

## Cách 3: Chạy bằng Docker Compose (1 lệnh có sẵn cả MariaDB bền vững)

```bash
docker compose up -d --build
```

Truy cập `http://localhost:8080`. Dữ liệu database được lưu lâu dài trong volume `db_data`.

## Kịch bản kiểm thử luồng chính sau khi làm sạch dữ liệu

1. Đăng nhập Admin (`admin@thanhcongpc.vn` / `Admin@123456`) → vào **Quản lý sản phẩm** thêm các linh kiện thật (Mainboard/CPU cùng socket, RAM cùng chuẩn, VGA/PSU cùng mức công suất...).
2. Mở trang chủ / trang chi tiết sản phẩm → kiểm tra khu vực **Linh kiện tương thích gợi ý** hiển thị đúng các linh kiện vừa tạo còn hàng.
3. Đăng nhập Khách hàng (`khachhang@thanhcongpc.vn` / `Khach@123456`) → thêm linh kiện vào giỏ hàng → vào Thanh toán.
4. Kiểm tra phương thức nhận tại cửa hàng (`6, Hùng Vương, Khóm 5, Thành phố Cà Mau`), chọn **Chuyển khoản ngân hàng (VietQR VietinBank)**, bật **Xuất hóa đơn công ty (VAT)** và áp mã giảm giá (ví dụ `THANHCONG10`) → Đặt hàng.
5. Xác nhận:
   - Thời gian đặt đơn khớp đúng giờ thực tế Việt Nam (GMT+7).
   - Mã QR động VietinBank (`102879300672` - `NGUYEN NHAT KHANG`) hiển thị đúng số tiền & nội dung `THANHCONGPC <MA_DON>`.
   - Có thể mở bản **Xem / In hóa đơn (PDF)** đầy đủ thông tin VAT.
6. Bấm nút **Hỗ trợ trực tiếp** góc dưới phải để gửi tin nhắn cho Admin → vào Admin `/admin/chat` kiểm tra nhận & phản hồi tin nhắn hai chiều, đồng thời xác nhận đã thanh toán / xác nhận đơn hàng.
