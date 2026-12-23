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

## Kịch bản kiểm thử luồng chính (end-to-end)

1. Mở trang chủ, tìm kiếm/lọc danh mục linh kiện.
2. Nhấp vào Mainboard **ASUS TUF Gaming Z790-PLUS WIFI DDR5** → kiểm tra mục **Linh kiện tương thích gợi ý** hiện đủ tab:
   - **CPU** khớp socket `LGA1700`
   - **RAM** khớp chuẩn `DDR5`
   - **SSD/HDD** hỗ trợ `NVMe M.2` & `SATA III`
   - **Case** gắn vừa chuẩn `ATX`
   - **Tản nhiệt** khớp socket `LGA1700`
3. Nhấp vào VGA **Gigabyte GeForce RTX 4070 SUPER 12GB** → kiểm tra mục PSU chỉ hiện nguồn `>= 700W` còn hàng (`750W`, `850W`), **KHÔNG** hiện `EVGA 900W` (tồn kho `0`).
4. Đăng nhập `khachhang@thanhcongpc.vn` / `Khach@123456` (bật **Ghi nhớ đăng nhập**).
5. Thêm nhanh linh kiện vào giỏ hàng → vào giỏ hàng tăng/giảm số lượng → chuyển sang Thanh toán.
6. Áp mã giảm giá `THANHCONG10` (giảm 10% tối đa 1.500.000₫ cho đơn từ 5.000.000₫) → Đặt hàng.
7. Đăng xuất, đăng nhập Admin `admin@thanhcongpc.vn` / `Admin@123456` → vào **Quản lý đơn hàng** xác nhận đơn & xem **Thống kê & Doanh thu** cập nhật biểu đồ.
