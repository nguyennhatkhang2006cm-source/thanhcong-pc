# Hướng dẫn triển khai Cloud 24/7 (HTTPS, Database bền vững, không cần bật máy tính)

Mã nguồn đã được đóng gói sẵn `Dockerfile`, `docker-entrypoint.sh`, `render.yaml`, `railway.json` và cơ chế tự động import 15 bảng (`database/migrate.php`).

---

## Phương án khuyên dùng (ổn định, miễn phí / chi phí rất thấp): Render (Web Docker) + Aiven MySQL (hoặc TiDB Cloud Serverless)

### Bước 1: Tạo Cloud MySQL Database bền vững
1. Đăng ký tài khoản miễn phí tại **Aiven.io** (gói MySQL Free) hoặc **TiDB Cloud** (gói Serverless MySQL-compatible miễn phí 5GB).
2. Tạo 1 database tên `thanhcong_pc`.
3. Sao chép chuỗi kết nối **Service URI / `DATABASE_URL`**, có dạng:
   ```text
   mysql://USER:PASSWORD@HOST:PORT/thanhcong_pc
   ```
   *(Cơ sở dữ liệu này chạy độc lập trên cloud 24/7, tuyệt đối không mất dữ liệu khi web container khởi động lại.)*

### Bước 2: Đẩy mã nguồn lên GitHub
```bash
cd thanhcong-pc
git init
git add .
git commit -m "Release Thanh Cong PC e-commerce"
git branch -M main
git remote add origin https://github.com/<tai-khoan-cua-ban>/thanhcong-pc.git
git push -u origin main
```

### Bước 3: Deploy Web Server trên Render.com (hoặc Railway.app)
- **Trên Render**:
  1. Vào **Dashboard → New → Blueprint** (hoặc **Web Service → Docker**), chọn repo `thanhcong-pc`.
  2. Điền biến môi trường bắt buộc:
     - `DATABASE_URL`: dán chuỗi `mysql://...` từ Bước 1.
     - `APP_URL`: để trống lần đầu, sau khi có domain `https://thanhcong-pc.onrender.com` thì cập nhật vào.
     - `DB_SSL_MODE`: `required` (nếu dùng Aiven / TiDB Cloud).
     - `AUTO_MIGRATE`: `true` (tự động import đủ 15 bảng + 37 sản phẩm mẫu + 12 quy tắc tương thích ngay lần boot đầu tiên).
     - `APP_KEY`: tự sinh ngẫu nhiên 64 ký tự.
  3. Nhấn **Apply / Deploy**. Render tự động cấp chứng chỉ **HTTPS (SSL)** miễn phí.
- **Trên Railway**:
  1. Tạo project mới → **Add MySQL** (persistent volume) + **Deploy from GitHub Repo** (`thanhcong-pc`).
  2. Đặt `DATABASE_URL=${{MySQL.MYSQL_URL}}`, `AUTO_MIGRATE=true`, `DB_SSL_MODE=preferred`, `APP_ENV=production`, `APP_DEBUG=false`.
  3. Vào **Settings → Networking → Generate Domain** để lấy URL HTTPS công khai 24/7.

> **Lưu ý về ảnh upload**: Ảnh Admin tải lên từ web được lưu trực tiếp dưới dạng `LONGBLOB` trong bảng `product_images` của MySQL cloud và phục vụ qua `/media/image/{id}`, nên dù Render/Railway có khởi động lại hay redeploy container thì **không bao giờ bị mất ảnh**.

---

## Phương án thay thế: Hosting PHP/MySQL (cPanel / InfinityFree)
1. Nén mã nguồn upload lên `public_html` (nếu host không cho đổi DocumentRoot sang `public/`, file `.htaccess` & `index.php` ở thư mục gốc sẽ tự động chuyển tiếp an toàn).
2. Tạo MySQL database trên cPanel/InfinityFree → mở phpMyAdmin → Import `database/schema_and_seed.sql`.
3. Tạo file `.env` điền `DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASS`, `APP_URL=https://ten-mien-cua-ban`.
4. Bật HTTPS/SSL miễn phí (Let's Encrypt) trong bảng điều khiển hosting.

---

## Quản lý, sao lưu database & cập nhật code (Redeploy)

### 1. Sao lưu (Backup) database cloud
```bash
mysqldump -h <DB_HOST> -P <DB_PORT> -u <DB_USER> -p --ssl-mode=REQUIRED thanhcong_pc > backup_$(date +%Y%m%d).sql
```
Hoặc bật tính năng **Automated Backups** có sẵn trong trang quản trị của Aiven / TiDB Cloud / Railway.

### 2. Phục hồi (Restore)
```bash
mysql -h <DB_HOST> -P <DB_PORT> -u <DB_USER> -p --ssl-mode=REQUIRED thanhcong_pc < backup_YYYYMMDD.sql
```

### 3. Cập nhật code sau khi chỉnh sửa
Chỉ cần push commit mới lên GitHub — Render / Railway sẽ tự động build lại Docker image và redeploy mà **không làm mất dữ liệu hay ảnh upload** trên cloud database:
```bash
git add .
git commit -m "Cap nhat tinh nang"
git push origin main
```
