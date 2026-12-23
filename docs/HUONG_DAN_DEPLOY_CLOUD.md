# Hướng dẫn triển khai Cloud 24/7 (HTTPS, Database bền vững, không cần bật máy tính)

Mã nguồn đã được đóng gói sẵn `Dockerfile`, `docker-entrypoint.sh`, `render.yaml`, `railway.json` và cơ chế tự động nâng cấp / import cơ sở dữ liệu (`database/migrate.php`) với múi giờ chuẩn Việt Nam (`Asia/Ho_Chi_Minh`, GMT+7).

---

## Phương án khuyên dùng (ổn định, miễn phí / chi phí thấp): Render (Web Docker) + TiDB Cloud Serverless (hoặc Aiven MySQL)

### Bước 1: Tạo Cloud MySQL Database bền vững
1. Đăng ký tài khoản miễn phí tại **TiDB Cloud** (gói Serverless MySQL-compatible miễn phí 5GB) hoặc **Aiven.io** (gói MySQL Free).
2. Tạo 1 database tên `thanhcong_pc`.
3. Sao chép chuỗi kết nối **`DATABASE_URL`**, có dạng:
   ```text
   mysql://USER:PASSWORD@HOST:PORT/thanhcong_pc
   ```
   *(Cơ sở dữ liệu này chạy độc lập trên cloud 24/7, tuyệt đối không mất dữ liệu khi web container khởi động lại.)*

### Bước 2: Đẩy mã nguồn lên GitHub
*(Lưu ý: KHÔNG bao giờ commit file `.env` lên GitHub.)*
```bash
cd thanhcong-pc
git add .
git commit -m "Cap nhat tinh nang & chuan hoa he thong"
git push origin main
```

### Bước 3: Biến môi trường cần điền trên Render / Railway
Trong mục **Environment** của Render / Railway, cấu hình đầy đủ các biến sau:

#### Nhóm bắt buộc
- `APP_ENV`: `production`
- `APP_DEBUG`: `false`
- `APP_KEY`: chuỗi ngẫu nhiên 64 ký tự (Render tự sinh nếu dùng Blueprint)
- `APP_URL`: URL HTTPS thật của ứng dụng (ví dụ `https://thanhcong-pc.onrender.com`)
- `DATABASE_URL`: `mysql://USER:PASSWORD@HOST:PORT/thanhcong_pc`
- `DB_SSL_MODE`: `required`
- `AUTO_MIGRATE`: `true`

#### Nhóm cấu hình ngân hàng / VietQR động (mặc định nếu chưa điền)
- `BANK_NAME`: `VietinBank (CN Cà Mau - PGD Đề Thám)`
- `BANK_BIN`: `970415`
- `BANK_CODE`: `ICB`
- `BANK_ACCOUNT_NO`: `102879300672`
- `BANK_ACCOUNT_NAME`: `NGUYEN NHAT KHANG`
- `BANK_TRANSFER_PREFIX`: `THANHCONGPC`
- `VIETQR_TEMPLATE`: `compact2`

> **Lưu ý về ảnh upload**: Ảnh Admin tải lên từ web được lưu trực tiếp dưới dạng `LONGBLOB` trong bảng `product_images` của MySQL/TiDB cloud và phục vụ qua `/media/image/{id}`, nên dù Render/Railway có khởi động lại hay redeploy container thì **không bao giờ bị mất ảnh**.

---

## Cảnh báo quan trọng trước khi chạy migration dọn dẹp trên TiDB Cloud

Từ phiên bản mới, `database/migrate.php` tự động thực thi **1 lần duy nhất** migration dọn dẹp (`2026_12_23_clean_catalog_orders_and_setup_v2`):
- Nâng cấp tương thích ngược cho bảng `orders` (thêm các cột VAT & `transfer_content`) và tạo bảng `chat_messages`, `system_migrations`.
- Xóa toàn bộ sản phẩm cũ, đơn hàng cũ, đánh giá/yêu thích/giỏ hàng cũ và các tài khoản user thường; **giữ nguyên 100% `categories` và `compatibility_rules`**, giữ tài khoản Admin (`admin@thanhcongpc.vn`) và làm sạch tài khoản demo (`khachhang@thanhcongpc.vn`).
- Sau lần chạy đầu tiên, dấu vết migration được ghi vào bảng `system_migrations` nên **các lần restart / redeploy sau sẽ KHÔNG chạy lại bước xóa dữ liệu này**.

**Khuyến nghị trước khi redeploy bản cập nhật này:** Hãy sao lưu (backup) database TiDB Cloud hiện tại trước khi nhấn Deploy!

---

## Quản lý, sao lưu database & cập nhật code (Redeploy)

### 1. Sao lưu (Backup) database cloud
```bash
mysqldump -h <DB_HOST> -P <DB_PORT> -u <DB_USER> -p --ssl-mode=REQUIRED thanhcong_pc > backup_$(date +%Y%m%d).sql
```
Hoặc dùng tính năng **Backup / Export** có sẵn trên trang quản trị TiDB Cloud / Aiven.

### 2. Phục hồi (Restore)
```bash
mysql -h <DB_HOST> -P <DB_PORT> -u <DB_USER> -p --ssl-mode=REQUIRED thanhcong_pc < backup_YYYYMMDD.sql
```

### 3. Cập nhật code & Redeploy trên Render
- Render kết nối trực tiếp nhánh `main` của GitHub: mỗi lần `git push origin main`, Render tự động build Docker image mới và redeploy.
- Hoặc vào **Render Dashboard → Service `thanhcong-pc` → Manual Deploy → Deploy latest commit**.
