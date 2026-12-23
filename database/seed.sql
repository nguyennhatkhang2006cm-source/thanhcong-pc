-- =====================================================================
-- DỮ LIỆU KHỞI TẠO SẠCH — CÔNG TY TNHH MTV TMDV TIN HỌC THÀNH CÔNG
-- Giữ nguyên 10 danh mục, 12 quy tắc tương thích, tài khoản Admin & 1 tài khoản demo sạch.
-- Không chứa sản phẩm mẫu, đơn hàng cũ hay user thường ngoài tài khoản demo.
-- =====================================================================
SET NAMES utf8mb4;
SET time_zone = '+07:00';
SET FOREIGN_KEY_CHECKS = 0;

-- 1. ROLES
INSERT INTO roles (role_id, role_name, display_name, description) VALUES
(1, 'admin', 'Quản trị viên', 'Toàn quyền quản lý sản phẩm, danh mục, đơn hàng, khách hàng, khuyến mãi, quy tắc tương thích và báo cáo thống kê.'),
(2, 'customer', 'Khách hàng', 'Xem sản phẩm, tìm kiếm, gợi ý tương thích, giỏ hàng, đặt hàng, đánh giá và theo dõi đơn hàng cá nhân.');

-- 2. USERS (Admin + 1 tài khoản khách hàng demo sạch)
-- Admin: admin@thanhcongpc.vn / Admin@123456
-- Demo Customer: khachhang@thanhcongpc.vn / Khach@123456
INSERT INTO users (user_id, role_id, full_name, email, password_hash, phone, address, is_locked, created_at) VALUES
(1, 1, 'Quản trị viên Thành Công', 'admin@thanhcongpc.vn', '$2y$12$4LwOEy/0cezzstuExKluXuneDQV7U4YlwNQtZWGj8kkNqUdaG33Em', '0909888999', '6, Hùng Vương, Khóm 5, Thành phố Cà Mau', 0, '2026-01-01 08:00:00'),
(2, 2, 'Nguyen Van A', 'khachhang@thanhcongpc.vn', '$2y$12$Oc37mbFH/MzyK0kwd.dxoObD4Gvjw/ov9IeiZUaq4mycxQyuIAxR6', '', 'Khóm 5, Thành phố Cà Mau', 0, '2026-01-01 08:00:00');

-- 3. CATEGORIES (Giữ nguyên 100% 10 danh mục)
INSERT INTO categories (category_id, name, slug, code, description, icon_key, image_url, sort_order, is_active) VALUES
(1, 'CPU (Bộ vi xử lý)', 'cpu', 'CPU', 'Vi xử lý Intel Core & AMD Ryzen chính hãng', 'cpu', 'assets/images/products/cpu-intel.jpg', 1, 1),
(2, 'Mainboard (Bo mạch chủ)', 'mainboard', 'MAINBOARD', 'Bo mạch chủ LGA1700, AM4, AM5 DDR4/DDR5', 'motherboard', 'assets/images/products/mb-atx.jpg', 2, 1),
(3, 'RAM (Bộ nhớ trong)', 'ram', 'RAM', 'Bộ nhớ DDR4 & DDR5 hiệu năng cao', 'memory', 'assets/images/products/ram-ddr5.jpg', 3, 1),
(4, 'VGA (Card màn hình)', 'vga', 'VGA', 'Card đồ họa NVIDIA RTX & AMD Radeon', 'gpu', 'assets/images/products/vga-triple.jpg', 4, 1),
(5, 'SSD/HDD (Ổ cứng)', 'ssd-hdd', 'STORAGE', 'Ổ cứng SSD NVMe M.2, SATA & HDD dung lượng lớn', 'storage', 'assets/images/products/ssd-nvme.jpg', 5, 1),
(6, 'PSU (Nguồn máy tính)', 'psu', 'PSU', 'Nguồn 80 Plus Bronze / Gold chuẩn ATX 3.0', 'power', 'assets/images/products/psu-modular.jpg', 6, 1),
(7, 'Case (Vỏ máy tính)', 'case', 'CASE', 'Vỏ thùng ATX, mATX, Mini-ITX thoáng khí', 'case', 'assets/images/products/case-atx.jpg', 7, 1),
(8, 'Tản nhiệt', 'tan-nhiet', 'COOLER', 'Tản khí tháp đơn & tản nước AIO RGB', 'cooler', 'assets/images/products/cooler-aio-rgb.jpg', 8, 1),
(9, 'Màn hình', 'man-hinh', 'MONITOR', 'Màn hình gaming 180Hz & đồ họa IPS chuẩn màu', 'monitor', 'assets/images/products/monitor-pro.jpg', 9, 1),
(10, 'Bàn phím/Chuột & Phụ kiện', 'ban-phim-chuot-phu-kien', 'ACCESSORY', 'Bàn phím cơ, chuột không dây & phụ kiện PC', 'keyboard', 'assets/images/products/keyboard-mech.jpg', 10, 1);

-- 4. COMPATIBILITY_RULES (Giữ nguyên 100% 12 quy tắc động)
INSERT INTO compatibility_rules (rule_id, source_category_id, source_spec_key, target_category_id, target_spec_key, match_type) VALUES
(1, 2, 'SOCKET', 1, 'SOCKET', '='),
(2, 2, 'RAM_TYPE', 3, 'RAM_TYPE', '='),
(3, 2, 'STORAGE_INTERFACE', 5, 'STORAGE_INTERFACE', '='),
(4, 2, 'FORM_FACTOR_TIER', 7, 'MAX_FORM_FACTOR_TIER', '>='),
(5, 2, 'SOCKET', 8, 'SUPPORTED_SOCKET', '='),
(6, 1, 'SOCKET', 2, 'SOCKET', '='),
(7, 1, 'SOCKET', 8, 'SUPPORTED_SOCKET', '='),
(8, 3, 'RAM_TYPE', 2, 'RAM_TYPE', '='),
(9, 4, 'MIN_PSU', 6, 'WATTAGE', '>='),
(10, 5, 'STORAGE_INTERFACE', 2, 'STORAGE_INTERFACE', '='),
(11, 7, 'SUPPORTED_FORM_FACTOR', 2, 'FORM_FACTOR', '='),
(12, 8, 'SUPPORTED_SOCKET', 1, 'SOCKET', '=');

-- 5. COUPONS (Mã khuyến mãi sẵn sàng kiểm thử)
INSERT INTO coupons (coupon_id, code, description, discount_type, discount_value, max_discount, min_order_amount, usage_limit, used_count, start_at, end_at, is_active) VALUES
(1, 'THANHCONG10', 'Giảm 10% tối đa 1.500.000₫ cho đơn từ 5.000.000₫', 'percent', 10, 1500000, 5000000, 100, 0, '2025-01-01 00:00:00', '2028-12-31 23:59:59', 1),
(2, 'BUILDPC500', 'Giảm ngay 500.000₫ cho đơn build linh kiện từ 10.000.000₫', 'fixed', 500000, NULL, 10000000, 50, 0, '2026-01-01 00:00:00', '2028-12-31 23:59:59', 1),
(3, 'CHAOHE200', 'Giảm 200.000₫ cho đơn từ 2.000.000₫', 'fixed', 200000, NULL, 2000000, 200, 0, '2026-01-01 00:00:00', '2028-12-31 23:59:59', 1),
(4, 'HETHAN2025', 'Mã khuyến mãi đã hết hạn (kiểm thử validate)', 'fixed', 300000, NULL, 1000000, 50, 0, '2025-01-01 00:00:00', '2025-12-31 23:59:59', 1);

-- 6. CARTS (Giỏ hàng trống cho tài khoản demo)
INSERT INTO carts (cart_id, user_id) VALUES (1, 2);

-- 7. SITE_BANNERS (Banner trang chủ & thẻ gợi ý cạnh banner mặc định — Admin có thể sửa/thêm/xóa)
INSERT INTO site_banners (banner_id, placement, badge_text, badge_variant, title, subtitle, image_url, overlay_theme, cta_primary_text, cta_primary_link, cta_secondary_text, cta_secondary_link, sort_order, is_active) VALUES
(1, 'hero_slide', 'Tin học Thành Công • Chính hãng 100%', 'primary', 'Nâng cấp PC chuẩn xác với gợi ý tương thích tự động', 'Hệ thống linh kiện CPU, Mainboard, RAM, VGA, SSD, Nguồn & Case chuẩn hóa thông số. Tự động lọc linh kiện lắp vừa, đủ nguồn, còn hàng ngay trên từng sản phẩm.', 'assets/images/banners/hero-pc.jpg', 'dark', 'Mua sắm linh kiện', 'san-pham', 'Build PC theo ngân sách', 'build-pc', 1, 1),
(2, 'hero_slide', 'Ưu đãi mùa mua sắm 2026', 'primary', 'Giảm ngay 10% tối đa 1.500.000₫ khi nhập mã THANHCONG10', 'Áp dụng cho đơn linh kiện từ 5.000.000₫. Miễn phí lắp ráp, kiểm tra tương thích và giao hàng nhanh từ 3.000.000₫ toàn quốc.', 'assets/images/banners/hero-build.jpg', 'light-side', 'Thử gợi ý từ Mainboard', 'san-pham?category=mainboard', 'Xem giá khuyến mãi', 'san-pham?sale_only=1', 2, 1),
(3, 'hero_side', 'Gợi ý tương thích', 'primary', 'Chọn Mainboard → Tự lọc CPU cùng socket & RAM chuẩn DDR4/DDR5', 'Kiểm tra tự động CPU, RAM, SSD, Case & Tản nhiệt còn hàng.', NULL, 'dark', 'Xem danh mục Mainboard →', 'san-pham?category=mainboard', NULL, NULL, 1, 1),
(4, 'hero_side', 'Kiểm tra nguồn VGA', 'success', 'Chọn VGA → Gợi ý PSU công suất thực đạt chuẩn', 'Đảm bảo an toàn công suất thực trước khi đặt mua.', NULL, 'light', 'Xem danh mục VGA →', 'san-pham?category=vga', NULL, NULL, 2, 1),
(5, 'mid_banner', 'Tư vấn cấu hình tự động', 'primary', 'Chưa biết phối linh kiện sao cho tương thích?', 'Chỉ cần nhập ngân sách (VD: 25.000.000₫) và chọn nền tảng Intel LGA1700 / AMD AM4 / AM5. Hệ thống tự động đề xuất bộ 8 linh kiện khớp chuẩn 100% còn hàng trong kho.', NULL, 'dark', 'Xây dựng cấu hình ngay', 'build-pc', NULL, NULL, 1, 1);

-- 8. Đánh dấu migration khởi tạo sạch
INSERT INTO system_migrations (migration_key) VALUES
('2026_12_23_clean_catalog_orders_and_setup_v2'),
('2026_12_24_admin_banners_and_suggestions_v3');

SET FOREIGN_KEY_CHECKS = 1;
