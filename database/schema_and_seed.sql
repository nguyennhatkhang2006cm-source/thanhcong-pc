-- =====================================================================
-- CƠ SỞ DỮ LIỆU WEBSITE THƯƠNG MẠI ĐIỆN TỬ LINH KIỆN MÁY TÍNH
-- Công ty TNHH MTV Thương mại Dịch vụ Tin học Thành Công
-- Đủ 15 bảng chuẩn hóa (13 bảng cốt lõi + 2 bảng gợi ý tương thích)
-- Tương thích MySQL 8.0+ / MariaDB 10.6+ / Aiven / TiDB Cloud / cPanel
-- =====================================================================

SET NAMES utf8mb4;
SET time_zone = '+07:00';
SET FOREIGN_KEY_CHECKS = 0;

-- 1. Roles (Quyền người dùng)
DROP TABLE IF EXISTS compatibility_rules;
DROP TABLE IF EXISTS product_specs;
DROP TABLE IF EXISTS favorites;
DROP TABLE IF EXISTS coupons;
DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_details;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS cart_details;
DROP TABLE IF EXISTS carts;
DROP TABLE IF EXISTS product_images;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS roles;

CREATE TABLE roles (
    role_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE COMMENT 'admin | customer',
    display_name VARCHAR(100) NOT NULL,
    description VARCHAR(255) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Users (Tài khoản người dùng)
CREATE TABLE users (
    user_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    role_id INT UNSIGNED NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(190) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(25) NULL,
    address VARCHAR(500) NULL,
    is_locked TINYINT(1) NOT NULL DEFAULT 0,
    remember_token_hash VARCHAR(128) NULL,
    remember_expires_at DATETIME NULL,
    reset_token_hash VARCHAR(128) NULL,
    reset_expires_at DATETIME NULL,
    last_login_at DATETIME NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_users_role (role_id),
    INDEX idx_users_email (email),
    INDEX idx_users_locked (is_locked),
    CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles(role_id) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Categories (Danh mục sản phẩm)
CREATE TABLE categories (
    category_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    slug VARCHAR(140) NOT NULL UNIQUE,
    code VARCHAR(40) NOT NULL UNIQUE COMMENT 'CPU, MAINBOARD, RAM, VGA, STORAGE, PSU, CASE, COOLER, MONITOR, ACCESSORY',
    description VARCHAR(255) NULL,
    icon_key VARCHAR(50) NULL,
    image_url VARCHAR(500) NULL,
    sort_order INT NOT NULL DEFAULT 0,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_categories_active_sort (is_active, sort_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Products (Thông tin sản phẩm)
CREATE TABLE products (
    product_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    category_id INT UNSIGNED NOT NULL,
    sku VARCHAR(80) NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    slug VARCHAR(255) NOT NULL UNIQUE,
    brand VARCHAR(100) NOT NULL,
    origin VARCHAR(100) NULL DEFAULT 'Chính hãng',
    warranty_months INT UNSIGNED NOT NULL DEFAULT 36,
    price DECIMAL(15,0) NOT NULL,
    sale_price DECIMAL(15,0) NULL,
    stock INT NOT NULL DEFAULT 0,
    short_description VARCHAR(500) NULL,
    description TEXT NULL,
    is_featured TINYINT(1) NOT NULL DEFAULT 0,
    is_new TINYINT(1) NOT NULL DEFAULT 0,
    sold_count INT UNSIGNED NOT NULL DEFAULT 0,
    view_count INT UNSIGNED NOT NULL DEFAULT 0,
    rating_avg DECIMAL(3,2) NOT NULL DEFAULT 0.00,
    review_count INT UNSIGNED NOT NULL DEFAULT 0,
    status ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_products_category (category_id),
    INDEX idx_products_brand (brand),
    INDEX idx_products_price (price),
    INDEX idx_products_status_stock (status, stock),
    INDEX idx_products_featured (is_featured, is_new, sold_count),
    CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories(category_id) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. ProductImages (Hình ảnh sản phẩm — hỗ trợ cả static URL lẫn BLOB bền vững khi redeploy cloud)
CREATE TABLE product_images (
    image_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_id INT UNSIGNED NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    image_data LONGBLOB NULL COMMENT 'Lưu ảnh upload bền vững không bị mất khi restart/redeploy container',
    mime_type VARCHAR(64) NULL,
    alt_text VARCHAR(255) NULL,
    is_primary TINYINT(1) NOT NULL DEFAULT 0,
    sort_order INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_product_images_product (product_id, is_primary, sort_order),
    CONSTRAINT fk_product_images_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Carts (Giỏ hàng)
CREATE TABLE carts (
    cart_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_carts_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. CartDetails (Chi tiết giỏ hàng)
CREATE TABLE cart_details (
    cart_detail_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    cart_id INT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    quantity INT UNSIGNED NOT NULL DEFAULT 1,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_cart_product (cart_id, product_id),
    CONSTRAINT fk_cart_details_cart FOREIGN KEY (cart_id) REFERENCES carts(cart_id) ON DELETE CASCADE,
    CONSTRAINT fk_cart_details_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. Coupons (Mã giảm giá)
CREATE TABLE coupons (
    coupon_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255) NULL,
    discount_type ENUM('percent', 'fixed') NOT NULL DEFAULT 'fixed',
    discount_value DECIMAL(15,0) NOT NULL,
    max_discount DECIMAL(15,0) NULL,
    min_order_amount DECIMAL(15,0) NOT NULL DEFAULT 0,
    usage_limit INT UNSIGNED NULL,
    used_count INT UNSIGNED NOT NULL DEFAULT 0,
    start_at DATETIME NOT NULL,
    end_at DATETIME NOT NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_coupons_active_dates (is_active, start_at, end_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. Orders (Đơn hàng)
CREATE TABLE orders (
    order_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_code VARCHAR(40) NOT NULL UNIQUE,
    user_id INT UNSIGNED NOT NULL,
    coupon_id INT UNSIGNED NULL,
    coupon_code VARCHAR(50) NULL,
    customer_name VARCHAR(150) NOT NULL,
    customer_phone VARCHAR(25) NOT NULL,
    shipping_address VARCHAR(500) NOT NULL,
    note TEXT NULL,
    shipping_method ENUM('standard', 'express', 'pickup') NOT NULL DEFAULT 'standard',
    shipping_fee DECIMAL(15,0) NOT NULL DEFAULT 0,
    subtotal DECIMAL(15,0) NOT NULL,
    discount_amount DECIMAL(15,0) NOT NULL DEFAULT 0,
    total_amount DECIMAL(15,0) NOT NULL,
    status ENUM('pending', 'confirmed', 'shipping', 'delivered', 'cancelled') NOT NULL DEFAULT 'pending',
    cancel_reason VARCHAR(500) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_orders_user (user_id, created_at),
    INDEX idx_orders_status (status, created_at),
    INDEX idx_orders_created (created_at),
    CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON UPDATE CASCADE,
    CONSTRAINT fk_orders_coupon FOREIGN KEY (coupon_id) REFERENCES coupons(coupon_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 10. OrderDetails (Chi tiết đơn hàng)
CREATE TABLE order_details (
    order_detail_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id INT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    product_sku VARCHAR(80) NOT NULL,
    unit_price DECIMAL(15,0) NOT NULL,
    quantity INT UNSIGNED NOT NULL,
    line_total DECIMAL(15,0) NOT NULL,
    INDEX idx_order_details_order (order_id),
    INDEX idx_order_details_product (product_id),
    CONSTRAINT fk_order_details_order FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_order_details_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 11. Payments (Thông tin thanh toán)
CREATE TABLE payments (
    payment_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id INT UNSIGNED NOT NULL UNIQUE,
    method ENUM('cod', 'bank_transfer', 'momo_qr', 'vnpay') NOT NULL DEFAULT 'cod',
    status ENUM('unpaid', 'paid', 'refunded') NOT NULL DEFAULT 'unpaid',
    amount DECIMAL(15,0) NOT NULL,
    transaction_ref VARCHAR(120) NULL,
    paid_at DATETIME NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 12. Reviews (Đánh giá & bình luận sản phẩm)
CREATE TABLE reviews (
    review_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_id INT UNSIGNED NOT NULL,
    user_id INT UNSIGNED NOT NULL,
    rating TINYINT UNSIGNED NOT NULL,
    comment TEXT NOT NULL,
    is_approved TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_reviews_product (product_id, is_approved, created_at),
    CONSTRAINT fk_reviews_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    CONSTRAINT fk_reviews_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 13. Favorites (Sản phẩm yêu thích)
CREATE TABLE favorites (
    favorite_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_user_favorite (user_id, product_id),
    CONSTRAINT fk_favorites_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_favorites_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 14. ProductSpecs (Thông số kỹ thuật chuẩn hóa viết hoa, không khoảng trắng thừa)
CREATE TABLE product_specs (
    spec_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_id INT UNSIGNED NOT NULL,
    spec_key VARCHAR(80) NOT NULL COMMENT 'VD: SOCKET, RAM_TYPE, STORAGE_INTERFACE, FORM_FACTOR, FORM_FACTOR_TIER, MAX_FORM_FACTOR_TIER, MIN_PSU, WATTAGE',
    spec_value VARCHAR(120) NOT NULL COMMENT 'Chuẩn hóa viết hoa, không khoảng trắng thừa: LGA1700, AM5, DDR5, NVME_M2, 750...',
    UNIQUE KEY uq_product_spec_value (product_id, spec_key, spec_value),
    INDEX idx_specs_key_value (spec_key, spec_value),
    CONSTRAINT fk_product_specs_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 15. CompatibilityRules (Quy tắc tương thích giữa các danh mục linh kiện)
CREATE TABLE compatibility_rules (
    rule_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    source_category_id INT UNSIGNED NOT NULL,
    source_spec_key VARCHAR(80) NOT NULL,
    target_category_id INT UNSIGNED NOT NULL,
    target_spec_key VARCHAR(80) NOT NULL,
    match_type ENUM('=', '>=') NOT NULL DEFAULT '=',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_compat_rule (source_category_id, source_spec_key, target_category_id, target_spec_key, match_type),
    INDEX idx_compat_source (source_category_id),
    CONSTRAINT fk_compat_source_cat FOREIGN KEY (source_category_id) REFERENCES categories(category_id) ON DELETE CASCADE,
    CONSTRAINT fk_compat_target_cat FOREIGN KEY (target_category_id) REFERENCES categories(category_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;


-- =====================================================================
-- DỮ LIỆU MẪU THỰC TẾ — CÔNG TY TNHH MTV TMDV TIN HỌC THÀNH CÔNG
-- 10 danh mục, 37 sản phẩm linh kiện PC (1 sản phẩm hết hàng để test lọc stock > 0),
-- thông số chuẩn hóa ProductSpecs, 12 quy tắc CompatibilityRules, đơn hàng, đánh giá.
-- =====================================================================
SET NAMES utf8mb4;
SET time_zone = '+07:00';
SET FOREIGN_KEY_CHECKS = 0;

-- 1. ROLES
INSERT INTO roles (role_id, role_name, display_name, description) VALUES
(1, 'admin', 'Quản trị viên', 'Toàn quyền quản lý sản phẩm, danh mục, đơn hàng, khách hàng, khuyến mãi, quy tắc tương thích và báo cáo thống kê.'),
(2, 'customer', 'Khách hàng', 'Xem sản phẩm, tìm kiếm, gợi ý tương thích, giỏ hàng, đặt hàng, đánh giá và theo dõi đơn hàng cá nhân.');

-- 2. USERS (Demo: admin@thanhcongpc.vn / Admin@123456 | khachhang@thanhcongpc.vn / Khach@123456)
INSERT INTO users (user_id, role_id, full_name, email, password_hash, phone, address, is_locked, created_at) VALUES
(1, 1, 'Quản trị viên Thành Công', 'admin@thanhcongpc.vn', '$2y$12$4LwOEy/0cezzstuExKluXuneDQV7U4YlwNQtZWGj8kkNqUdaG33Em', '0909888999', '128 Nguyễn Thị Minh Khai, Phường Võ Thị Sáu, Quận 3, TP. Hồ Chí Minh', 0, '2025-01-05 08:30:00'),
(2, 2, 'Nguyễn Minh Khang', 'khachhang@thanhcongpc.vn', '$2y$12$Oc37mbFH/MzyK0kwd.dxoObD4Gvjw/ov9IeiZUaq4mycxQyuIAxR6', '0912345678', '45 Lê Lợi, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh', 0, '2025-06-12 10:15:00'),
(3, 2, 'Trần Thảo Linh', 'linh.tran@example.vn', '$2y$12$Oc37mbFH/MzyK0kwd.dxoObD4Gvjw/ov9IeiZUaq4mycxQyuIAxR6', '0987654321', '210 Cầu Giấy, Phường Dịch Vọng, Quận Cầu Giấy, Hà Nội', 0, '2025-09-20 14:20:00'),
(4, 2, 'Lê Quốc Hùng', 'hung.le@example.vn', '$2y$12$Oc37mbFH/MzyK0kwd.dxoObD4Gvjw/ov9IeiZUaq4mycxQyuIAxR6', '0933445566', '78 Nguyễn Văn Linh, Quận Hải Châu, Đà Nẵng', 0, '2026-03-08 09:45:00');

-- 3. CATEGORIES (10 danh mục)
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

-- 4. PRODUCTS (37 sản phẩm linh kiện PC)
INSERT INTO products (product_id, category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, sold_count, view_count, rating_avg, review_count, status, created_at) VALUES
(1, 1, 'CPU-I3-14100F', 'Intel Core i3-14100F (4 nhân 8 luồng, Turbo 4.7GHz)', 'intel-core-i3-14100f', 'Intel', 'Malaysia / Chính hãng', 36, 2690000, 2490000, 28, 'CPU phổ thông socket LGA1700 tối ưu chơi game eSports và văn phòng hiệu năng cao.', 'Intel Core i3-14100F thế hệ 14 mang lại hiệu năng đơn nhân vượt trội cho game eSports và công việc hàng ngày. Sử dụng socket LGA1700, hỗ trợ cả RAM DDR4 lẫn DDR5 tùy bo mạch chủ. Lưu ý: dòng F không tích hợp iGPU, cần gắn kèm card đồ họa rời.', 0, 1, 64, 813, 4.58, 2, 'active', '2026-01-02 00:00:00'),
(2, 1, 'CPU-I5-14600KF', 'Intel Core i5-14600KF (14 nhân 20 luồng, Turbo 5.3GHz)', 'intel-core-i5-14600kf', 'Intel', 'Malaysia / Chính hãng', 36, 6890000, 6290000, 19, 'Bộ vi xử lý quốc dân tầm trung socket LGA1700, cân mượt game 2K và dựng phim.', 'Intel Core i5-14600KF sở hữu kiến trúc lai 6 P-core + 8 E-core (20 luồng), xung nhịp boost lên đến 5.3GHz cùng 24MB bộ nhớ đệm L3. Lý tưởng khi ghép cùng bo mạch chủ B760 hoặc Z790 và tản nhiệt tháp hiệu năng cao.', 1, 1, 118, 1461, 4.66, 2, 'active', '2026-01-03 00:00:00'),
(3, 1, 'CPU-I7-14700K', 'Intel Core i7-14700K (20 nhân 28 luồng, Turbo 5.6GHz)', 'intel-core-i7-14700k', 'Intel', 'Malaysia / Chính hãng', 36, 10490000, 9890000, 12, 'CPU cao cấp 20 nhân socket LGA1700 chuyên render 3D, streaming và gaming 4K.', 'Intel Core i7-14700K nâng cấp lên 8 P-core + 12 E-core (28 luồng) cho sức mạnh đa nhiệm ấn tượng. Tích hợp đồ họa Intel UHD 770 hỗ trợ QuickSync tăng tốc dựng video chuyên nghiệp. Khuyến nghị dùng tản AIO 240mm trở lên.', 1, 0, 52, 669, 4.74, 2, 'active', '2026-01-04 00:00:00'),
(4, 1, 'CPU-R5-5600', 'AMD Ryzen 5 5600 (6 nhân 12 luồng, Turbo 4.4GHz)', 'amd-ryzen-5-5600', 'AMD', 'Trung Quốc / Chính hãng', 36, 3190000, 2890000, 24, 'CPU quốc dân socket AM4 hiệu năng/giá thành tốt nhất phân khúc tiết kiệm.', 'AMD Ryzen 5 5600 dựa trên kiến trúc Zen 3 7nm với 32MB L3 Cache mạnh mẽ, chạy cực mát chỉ 65W TDP. Phù hợp nâng cấp hoặc build PC chơi game kinh tế với mainboard B550 và RAM DDR4.', 0, 0, 145, 1785, 4.82, 2, 'active', '2026-01-05 00:00:00'),
(5, 1, 'CPU-R5-7600', 'AMD Ryzen 5 7600 (6 nhân 12 luồng, Turbo 5.1GHz)', 'amd-ryzen-5-7600', 'AMD', 'Đài Loan / Chính hãng', 36, 5190000, 4790000, 21, 'Bước vào nền tảng AM5 DDR5 bền bỉ với hiệu suất gaming ấn tượng và mát mẻ.', 'AMD Ryzen 5 7600 kiến trúc Zen 4 5nm sử dụng socket AM5 đời mới, hỗ trợ PCIe 5.0 và bộ nhớ DDR5 tốc độ cao. Tích hợp sẵn nhân đồ họa Radeon cơ bản, TDP chỉ 65W rất dễ tản nhiệt.', 1, 1, 89, 1113, 4.9, 2, 'active', '2026-01-06 00:00:00'),
(6, 1, 'CPU-R7-7800X3D', 'AMD Ryzen 7 7800X3D (8 nhân 16 luồng, 3D V-Cache)', 'amd-ryzen-7-7800x3d', 'AMD', 'Đài Loan / Chính hãng', 36, 10990000, 10290000, 9, 'Ông vua gaming socket AM5 với bộ nhớ đệm 96MB L3 3D V-Cache siêu tốc.', 'AMD Ryzen 7 7800X3D được cộng đồng game thủ đánh giá là bộ vi xử lý chơi game hiệu quả nhất nhờ công nghệ 3D V-Cache xếp chồng 96MB L3, tiêu thụ điện thấp và giữ FPS tối thiểu cực ổn định ở mọi tựa game AAA.', 1, 1, 76, 957, 4.5, 2, 'active', '2026-01-07 00:00:00'),
(7, 2, 'MB-MSI-B760M-D4', 'MSI PRO B760M-P DDR4 (LGA1700, mATX)', 'msi-pro-b760m-p-ddr4', 'MSI', 'Việt Nam / Chính hãng', 36, 2790000, NULL, 22, 'Bo mạch chủ mATX socket LGA1700 hỗ trợ RAM DDR4, 2 khe M.2 NVMe và SATA.', 'MSI PRO B760M-P DDR4 là lựa chọn bền bỉ cho cấu hình Intel thế hệ 12/13/14 dùng RAM DDR4 tiết kiệm. Trang bị 4 khe RAM DDR4, 2 khe M.2 PCIe 4.0 NVMe, 4 cổng SATA III, LAN Gigabit và giáp khe PCIe thép chắc chắn.', 1, 0, 94, 1173, 4.58, 2, 'active', '2026-01-08 00:00:00'),
(8, 2, 'MB-ASUS-Z790-D5', 'ASUS TUF Gaming Z790-PLUS WIFI DDR5 (LGA1700, ATX)', 'asus-tuf-gaming-z790-plus-wifi-ddr5', 'ASUS', 'Trung Quốc / Chính hãng', 36, 6990000, 6490000, 14, 'Bo mạch chủ ATX cao cấp socket LGA1700, RAM DDR5, WiFi 6E và 4 khe M.2 NVMe.', 'ASUS TUF Gaming Z790-PLUS WIFI được thiết kế chuẩn quân đội với 16+1 phase nguồn DrMOS, tản nhiệt VRM nhôm phay dày, hỗ trợ DDR5 lên đến 7200MHz, PCIe 5.0 x16, WiFi 6E, 2.5Gb LAN, 4 khe M.2 NVMe và 4 cổng SATA.', 1, 1, 61, 777, 4.66, 2, 'active', '2026-01-09 00:00:00'),
(9, 2, 'MB-GB-B550M-D4', 'Gigabyte B550M AORUS ELITE (AM4, mATX)', 'gigabyte-b550m-aorus-elite', 'Gigabyte', 'Đài Loan / Chính hãng', 36, 2990000, 2690000, 18, 'Bo mạch chủ AM4 mATX quốc dân cho Ryzen 5000, RAM DDR4, M.2 NVMe & SATA.', 'Gigabyte B550M AORUS ELITE sở hữu thiết kế VRM 5+3 phase kỹ thuật số bền bỉ, tản nhiệt lớn, 2 khe M.2 NVMe (1 khe PCIe 4.0) và 4 cổng SATA III. Phù hợp với mọi dòng case mATX và ATX.', 0, 0, 108, 1341, 4.74, 2, 'active', '2026-01-10 00:00:00'),
(10, 2, 'MB-ASUS-B650-D5', 'ASUS ROG STRIX B650-A GAMING WIFI (AM5, ATX)', 'asus-rog-strix-b650-a-gaming-wifi', 'ASUS', 'Trung Quốc / Chính hãng', 36, 5890000, 5390000, 16, 'Bo mạch chủ AM5 ATX hỗ trợ DDR5, PCIe 5.0 M.2, WiFi 6E lý tưởng cho Ryzen 7000.', 'ASUS ROG STRIX B650-A GAMING WIFI kết hợp ngoại hình bạc - đen cao cấp cùng hệ thống nguồn 12+2 phase khỏe khoắn cho Ryzen 5 7600 đến Ryzen 7 7800X3D. Trang bị 3 khe M.2 NVMe, 4 cổng SATA và âm thanh SupremeFX.', 1, 1, 73, 921, 4.82, 2, 'active', '2026-01-11 00:00:00'),
(11, 2, 'MB-ASROCK-B650I', 'ASRock B650I Lightning WiFi (AM5, Mini-ITX)', 'asrock-b650i-lightning-wifi', 'ASRock', 'Việt Nam / Chính hãng', 36, 4990000, NULL, 8, 'Bo mạch chủ nhỏ gọn chuẩn Mini-ITX socket AM5 DDR5 cho dàn PC SFF tinh gọn.', 'ASRock B650I Lightning WiFi gói gọn sức mạnh 8+2+1 phase DrMOS trong kích thước Mini-ITX siêu nhỏ. Gắn vừa hầu hết các vỏ case từ Mini-ITX đến mATX và ATX. Hỗ trợ DDR5 7200MHz, 2 khe M.2 NVMe và 2 cổng SATA III.', 0, 1, 29, 393, 4.9, 0, 'active', '2026-01-12 00:00:00'),
(12, 3, 'RAM-COR-16D4', 'Corsair Vengeance LPX 16GB (2x8GB) DDR4 3200MHz', 'corsair-vengeance-lpx-16gb-ddr4-3200', 'Corsair', 'Đài Loan / Chính hãng', 36, 1090000, 950000, 40, 'Kit RAM DDR4 dual-channel tản nhôm low-profile, tương thích hầu hết tản tháp lớn.', 'Corsair Vengeance LPX 16GB (2x8GB) chạy ổn định XMP 2.0 ở mức bus 3200MHz CL16. Tản nhiệt nhôm đen nguyên khối thấp gọn, không cấn quạt tản nhiệt CPU.', 1, 0, 184, 2253, 4.5, 1, 'active', '2026-01-13 00:00:00'),
(13, 3, 'RAM-KST-32D4', 'Kingston Fury Beast 32GB (2x16GB) DDR4 3600MHz', 'kingston-fury-beast-32gb-ddr4-3600', 'Kingston', 'Đài Loan / Chính hãng', 36, 1990000, NULL, 25, 'Dung lượng lớn 32GB DDR4 bus 3600MHz mượt mà cho đa nhiệm, đồ họa và game nặng.', 'Kingston Fury Beast 32GB (2x16GB) hỗ trợ cả Intel XMP lẫn AMD EXPO/DOCP, độ trễ CL18 tối ưu, nâng cấp đáng giá cho các nền tảng AM4 và LGA1700 DDR4.', 0, 0, 97, 1209, 4.58, 0, 'active', '2026-01-14 00:00:00'),
(14, 3, 'RAM-COR-32D5', 'Corsair Vengeance RGB 32GB (2x16GB) DDR5 6000MHz', 'corsair-vengeance-rgb-32gb-ddr5-6000', 'Corsair', 'Đài Loan / Chính hãng', 36, 3290000, 2990000, 22, 'RAM DDR5 6000MHz tích hợp dải LED RGB mịn, tối ưu cho Z790 và B650.', 'Corsair Vengeance RGB DDR5 32GB mang băng thông vượt trội, tích hợp PMIC điều áp ổn định và kiểm soát LED 10 vùng qua iCUE. Hoạt động hoàn hảo ở bus 6000MHz CL36.', 1, 1, 112, 1389, 4.66, 0, 'active', '2026-01-15 00:00:00'),
(15, 3, 'RAM-GSK-32D5', 'G.Skill Trident Z5 Neo 32GB (2x16GB) DDR5 6000MHz CL30', 'gskill-trident-z5-neo-32gb-ddr5-6000', 'G.Skill', 'Đài Loan / Chính hãng', 36, 3490000, NULL, 15, 'RAM DDR5 CL30 độ trễ siêu thấp tối ưu AMD EXPO & Intel XMP 3.0.', 'G.Skill Trident Z5 Neo là lựa chọn hàng đầu cho Ryzen 7 7800X3D và Intel Core i7 nhờ mức xung vàng 6000MHz CL30 ổn định, thiết kế nhôm phay xước tinh tế.', 0, 1, 68, 861, 4.74, 1, 'active', '2026-01-16 00:00:00'),
(16, 4, 'VGA-ASUS-4060', 'ASUS Dual GeForce RTX 4060 OC Edition 8GB GDDR6', 'asus-dual-rtx-4060-oc-8gb', 'ASUS', 'Trung Quốc / Chính hãng', 36, 8290000, 7790000, 18, 'Card đồ họa Full HD quốc dân hỗ trợ DLSS 3 Frame Generation, chỉ cần nguồn 550W.', 'ASUS Dual RTX 4060 OC 8GB trang bị 2 quạt Axial-tech quay đảo chiều, kích thước gọn gàng 227mm gắn vừa cả case mATX và ITX. Công suất khuyến nghị tối thiểu 550W, tiết kiệm điện và chạy cực êm.', 1, 1, 132, 1629, 4.82, 0, 'active', '2026-01-17 00:00:00'),
(17, 4, 'VGA-GB-4070S', 'Gigabyte GeForce RTX 4070 SUPER Windforce OC 12GB', 'gigabyte-rtx-4070-super-windforce-12gb', 'Gigabyte', 'Đài Loan / Chính hãng', 36, 16990000, 15990000, 11, 'Chiến game 2K max setting & AI/3D mạnh mẽ, khuyến nghị nguồn từ 700W trở lên.', 'Gigabyte RTX 4070 SUPER 12GB sở hữu 7168 nhân CUDA, tản nhiệt 3 quạt Windforce ống đồng tiếp xúc trực tiếp, Ray Tracing mượt mà. Yêu cầu PSU công suất thực tối thiểu 700W.', 1, 1, 84, 1053, 4.9, 0, 'active', '2026-01-18 00:00:00'),
(18, 4, 'VGA-MSI-4080S', 'MSI GeForce RTX 4080 SUPER Gaming X Slim 16GB', 'msi-rtx-4080-super-gaming-x-slim-16gb', 'MSI', 'Trung Quốc / Chính hãng', 36, 28990000, 27490000, 6, 'Flagship 4K & sáng tạo nội dung chuyên nghiệp, yêu cầu nguồn tối thiểu 850W.', 'MSI RTX 4080 SUPER Gaming X Slim mang lại hiệu suất 4K vượt trội với 16GB GDDR6X tốc độ cao, hệ thống tản nhiệt TRI FROZR 3 yên tĩnh. Cần bộ nguồn tối thiểu 850W chuẩn ATX 3.0 để đảm bảo an toàn.', 1, 1, 31, 417, 4.5, 1, 'active', '2026-01-19 00:00:00'),
(19, 4, 'VGA-SAP-7800XT', 'Sapphire Pulse AMD Radeon RX 7800 XT 16GB GDDR6', 'sapphire-pulse-rx-7800-xt-16gb', 'Sapphire', 'Trung Quốc / Chính hãng', 36, 13990000, NULL, 9, 'Lựa chọn 16GB VRAM đáng giá ở độ phân giải 1440p, khuyến nghị nguồn từ 700W.', 'Sapphire Pulse RX 7800 XT 16GB nổi bật với hiệu năng rasterization mạnh mẽ trong tầm giá dưới 14 triệu, VRAM lớn 16GB cho game AAA và dựng hình, yêu cầu nguồn thực tối thiểu 700W.', 0, 0, 46, 597, 4.58, 0, 'active', '2026-01-20 00:00:00'),
(20, 5, 'SSD-SAM-990PRO', 'Samsung 990 PRO 1TB PCIe 4.0 NVMe M.2 2280', 'samsung-990-pro-1tb-nvme-m2', 'Samsung', 'Hàn Quốc / Chính hãng', 60, 2890000, 2590000, 32, 'SSD NVMe Gen 4 tốc độ đọc 7450MB/s, chuẩn M.2 2280 tối ưu Windows và gaming.', 'Samsung 990 PRO 1TB mang lại hiệu năng hàng đầu phân khúc PCIe 4.0 với tốc độ đọc/ghi tuần tự 7450/6900 MB/s, bộ điều khiển Pascal kiểm soát nhiệt độ thông minh, bảo hành 5 năm chính hãng.', 1, 1, 156, 1917, 4.66, 0, 'active', '2026-01-21 00:00:00'),
(21, 5, 'SSD-WD-SN850X', 'WD Black SN850X 2TB PCIe 4.0 NVMe M.2 2280', 'wd-black-sn850x-2tb-nvme-m2', 'Western Digital', 'Malaysia / Chính hãng', 60, 4490000, NULL, 15, 'SSD NVMe 2TB tốc độ 7300MB/s cho thư viện game lớn và dự án video 4K.', 'WD Black SN850X 2TB tích hợp chế độ Game Mode 2.0 tối ưu thời gian nạp màn chơi và giảm giật khung hình. Chuẩn giao tiếp M.2 NVMe PCIe 4.0 x4 tương thích ngược PCIe 3.0.', 0, 1, 63, 801, 4.74, 1, 'active', '2026-01-22 00:00:00'),
(22, 5, 'SSD-CRU-BX500', 'Crucial BX500 1TB 2.5" SATA III SSD', 'crucial-bx500-1tb-sata-iii', 'Crucial', 'Mexico / Chính hãng', 36, 1490000, 1350000, 35, 'SSD SATA III 2.5 inch giá tốt, dễ nâng cấp cho mọi bo mạch chủ có cổng SATA.', 'Crucial BX500 1TB cho tốc độ đọc 540MB/s, nhanh gấp nhiều lần HDD truyền thống, lý tưởng để chứa game phụ, dữ liệu học tập và nâng cấp máy tính cũ.', 0, 0, 102, 1269, 4.82, 0, 'active', '2026-01-23 00:00:00'),
(23, 5, 'HDD-SEA-2TB', 'Seagate Barracuda 2TB 3.5" SATA III 7200rpm', 'seagate-barracuda-2tb-sata-iii', 'Seagate', 'Thái Lan / Chính hãng', 24, 1590000, NULL, 27, 'Ổ cứng HDD dung lượng lớn 2TB, tốc độ quay 7200rpm chuyên lưu trữ lâu dài.', 'Seagate Barracuda 2TB trang bị 256MB bộ nhớ đệm, chuẩn giao tiếp SATA III 6Gb/s ổn định, phù hợp lưu trữ tài liệu, video, ảnh RAW và sao lưu dữ liệu hệ thống.', 0, 0, 88, 1101, 4.9, 0, 'active', '2026-01-24 00:00:00'),
(24, 6, 'PSU-CM-550', 'Cooler Master MWE 550 Bronze V2 550W (80 Plus Bronze)', 'cooler-master-mwe-550-bronze-v2', 'Cooler Master', 'Trung Quốc / Chính hãng', 60, 1290000, 1150000, 26, 'Nguồn công suất thực 550W chuẩn 80+ Bronze, phù hợp cấu hình RTX 4060.', 'Cooler Master MWE 550 Bronze V2 sử dụng mạch DC-to-DC ổn áp chính xác, dây đen dẹt dễ đi dây, quạt HDB êm ái. Bảo vệ đầy đủ OVP/OPP/OTP/SCP.', 0, 0, 114, 1413, 4.5, 1, 'active', '2026-01-25 00:00:00'),
(25, 6, 'PSU-COR-650', 'Corsair CX650 650W (80 Plus Bronze)', 'corsair-cx650-650w-80-plus-bronze', 'Corsair', 'Trung Quốc / Chính hãng', 60, 1690000, NULL, 20, 'Nguồn 650W bền bỉ đến từ Corsair, dư dả điện năng cho i5 + RTX 4060.', 'Corsair CX650 hoạt động với hiệu suất lên tới 88%, thiết kế nhỏ gọn chiều dài 125mm tương thích nhiều vỏ thùng mATX và ATX. Vận hành yên tĩnh ngay cả khi tải nặng.', 1, 0, 96, 1197, 4.58, 0, 'active', '2026-01-26 00:00:00'),
(26, 6, 'PSU-SS-750', 'Seasonic Focus GX-750 750W (80 Plus Gold, Full Modular)', 'seasonic-focus-gx-750-750w-gold', 'Seasonic', 'Trung Quốc / Chính hãng', 120, 2990000, 2690000, 14, 'Nguồn cao cấp 750W Gold Full Modular bảo hành 10 năm, khớp RTX 4070 SUPER / RX 7800 XT.', 'Seasonic Focus GX-750 dùng 100% tụ Nhật Bản 105°C, thiết kế dây rời hoàn toàn giúp thùng máy gọn thoáng. Chế độ quạt lai không quay khi tải nhẹ, lý tưởng cho RTX 4070 SUPER.', 1, 1, 82, 1029, 4.66, 0, 'active', '2026-01-27 00:00:00'),
(27, 6, 'PSU-COR-850', 'Corsair RM850e 850W ATX 3.0 (80 Plus Gold, Full Modular)', 'corsair-rm850e-850w-atx-3-gold', 'Corsair', 'Trung Quốc / Chính hãng', 84, 3490000, NULL, 12, 'Nguồn 850W chuẩn ATX 3.0 có sẵn cáp PCIe 5.0 12VHPWR, kéo mượt RTX 4080 SUPER.', 'Corsair RM850e đạt chuẩn ATX 3.0 và PCIe 5.0, trang bị cáp nguồn 12VHPWR gốc cho card RTX 40 series. Chế độ Zero RPM cực êm, độ ồn thấp khi tải nặng.', 1, 1, 57, 729, 4.74, 1, 'active', '2026-01-28 00:00:00'),
(28, 7, 'CASE-NZXT-H6', 'NZXT H6 Flow ATX Mid Tower Đen (Kính cường lực)', 'nzxt-h6-flow-atx-mid-tower-den', 'NZXT', 'Trung Quốc / Chính hãng', 24, 2890000, 2590000, 14, 'Vỏ thùng 2 buồng thoáng khí, lắp vừa mainboard ATX, mATX và Mini-ITX.', 'NZXT H6 Flow sở hữu kính cường lực toàn cảnh không trụ vướng, kèm sẵn 3 quạt mặt trước hướng trực tiếp vào GPU. Hỗ trợ mainboard ATX / mATX / Mini-ITX, GPU dài tới 365mm và tản nhiệt AIO 360mm.', 1, 1, 79, 993, 4.82, 0, 'active', '2026-01-29 00:00:00'),
(29, 7, 'CASE-DC-CH370', 'DeepCool CH370 mATX Đen (Mặt lưới airflow)', 'deepcool-ch370-matx-den', 'DeepCool', 'Trung Quốc / Chính hãng', 24, 1290000, NULL, 19, 'Vỏ case mATX gọn gàng tối ưu luồng gió, chỉ hỗ trợ main mATX và Mini-ITX.', 'DeepCool CH370 thiết kế mặt lưới mật độ cao cho luồng khí dồi dào, tích hợp giá đỡ tai nghe ẩn và chốt giữ GPU chống xệ. Phù hợp với các bo mạch chủ chuẩn mATX và Mini-ITX (không vừa chuẩn ATX).', 0, 0, 65, 825, 4.9, 0, 'active', '2026-01-30 00:00:00'),
(30, 7, 'CASE-CM-NR200P', 'Cooler Master NR200P Mini-ITX Nhỏ Gọn', 'cooler-master-nr200p-mini-itx', 'Cooler Master', 'Trung Quốc / Chính hãng', 24, 2190000, NULL, 10, 'Vỏ thùng SFF Mini-ITX tinh xảo cho bàn làm việc tối giản, chỉ gắn vừa main ITX.', 'Cooler Master NR200P là chuẩn mực của dòng case nhỏ gọn SFF với thiết kế tháo rời 360 độ cực dễ lắp đặt. Chỉ hỗ trợ bo mạch chủ chuẩn Mini-ITX và nguồn SFX, nhưng vẫn gắn được card đồ họa 3 slot.', 0, 1, 41, 537, 4.5, 1, 'active', '2026-01-31 00:00:00'),
(31, 8, 'COOL-DC-AK400', 'DeepCool AK400 Digital (Tản khí tháp đơn, LED nhiệt độ)', 'deepcool-ak400-digital', 'DeepCool', 'Trung Quốc / Chính hãng', 24, 890000, 790000, 30, 'Tản khí 4 ống đồng kèm màn hình hiển thị nhiệt độ CPU, tương thích LGA1700/AM4/AM5.', 'DeepCool AK400 Digital nâng cấp đỉnh nhôm kèm đồng hồ báo nhiệt độ CPU theo thời gian thực. Đủ sức giữ mát Core i5-14600KF, Ryzen 5 7600 và Ryzen 5 5600 với độ ồn thấp.', 1, 1, 127, 1569, 4.58, 0, 'active', '2026-02-01 00:00:00'),
(32, 8, 'COOL-NZXT-K240', 'NZXT Kraken 240 RGB AIO (Tản nước 240mm LCD)', 'nzxt-kraken-240-rgb-aio', 'NZXT', 'Trung Quốc / Chính hãng', 72, 3690000, NULL, 13, 'Tản nhiệt nước AIO 240mm bơm Asetek gen 7, hỗ trợ LGA1700, AM4 và AM5.', 'NZXT Kraken 240 RGB trang bị màn hình LCD vuông trên block CPU, hai quạt F120 RGB tĩnh áp cao làm mát êm ái cho Core i7-14700K và Ryzen 7 7800X3D.', 0, 1, 49, 633, 4.66, 0, 'active', '2026-02-02 00:00:00'),
(33, 9, 'MON-LG-27GP', 'LG UltraGear 27GP850-B 27" QHD 180Hz Nano IPS', 'lg-ultragear-27gp850-b-27-qhd-180hz', 'LG', 'Việt Nam / Chính hãng', 24, 6990000, 6290000, 14, 'Màn hình gaming 2K 180Hz 1ms GtG tấm nền Nano IPS phủ màu 98% DCI-P3.', 'LG UltraGear 27GP850-B cân bằng hoàn hảo giữa độ mượt eSports 180Hz và chất lượng màu sắc điện ảnh 98% DCI-P3. Tương thích G-Sync và FreeSync Premium, chân đế xoay dọc tiện lợi.', 1, 0, 91, 1137, 4.74, 1, 'active', '2026-02-03 00:00:00'),
(34, 9, 'MON-DELL-U2424H', 'Dell UltraSharp U2424H 24" FHD 120Hz IPS', 'dell-ultrasharp-u2424h-24-fhd-120hz', 'Dell', 'Trung Quốc / Chính hãng', 36, 5990000, NULL, 17, 'Màn hình văn phòng & đồ họa chuẩn màu 100% sRGB, tần số quét mượt 120Hz.', 'Dell UltraSharp U2424H sở hữu viền siêu mỏng 4 cạnh, công nghệ ComfortView Plus giảm ánh sáng xanh bảo vệ mắt khi làm việc dài giờ và hub USB tiện lợi.', 0, 1, 74, 933, 4.82, 0, 'active', '2026-02-04 00:00:00'),
(35, 10, 'ACC-LOG-GPX2', 'Chuột gaming không dây Logitech G Pro X Superlight 2', 'chuot-logitech-g-pro-x-superlight-2', 'Logitech', 'Trung Quốc / Chính hãng', 24, 3490000, 3190000, 23, 'Chuột eSports siêu nhẹ 60g cảm biến HERO 2 32.000 DPI, polling rate 4000Hz.', 'Logitech G Pro X Superlight 2 nâng cấp switch quang-cơ LIGHTFORCE nhạy bén, cổng sạc USB-C và thời lượng pin lên đến 95 giờ liên tục.', 1, 1, 105, 1305, 4.9, 0, 'active', '2026-02-05 00:00:00'),
(36, 10, 'ACC-KEY-K8P', 'Bàn phím cơ Keychron K8 Pro TKL RGB (Hot-swap, Bluetooth)', 'ban-phim-co-keychron-k8-pro-tkl', 'Keychron', 'Trung Quốc / Chính hãng', 12, 2490000, NULL, 18, 'Bàn phím cơ không dây 87 phím hỗ trợ QMK/VIA, keycap PBT double-shot cao cấp.', 'Keychron K8 Pro TKL tương thích Windows/macOS, kết nối Bluetooth 5.1 đa thiết bị hoặc cáp Type-C, mạch hot-swap 5-pin dễ dàng thay switch theo sở thích.', 0, 0, 86, 1077, 4.5, 1, 'active', '2026-02-06 00:00:00'),
(37, 6, 'PSU-EVGA-900-OOS', 'EVGA SuperNOVA 900W 80 Plus Gold (Tạm hết hàng)', 'evga-supernova-900w-tam-het-hang', 'EVGA', 'Đài Loan / Chính hãng', 84, 3890000, NULL, 0, 'Nguồn công suất lớn 900W — tạm hết hàng (dùng kiểm thử ẩn sản phẩm stock = 0).', 'EVGA SuperNOVA 900W hiện đang tạm hết hàng tại kho Thành Công. Hệ thống gợi ý tương thích tự động sẽ KHÔNG hiển thị sản phẩm này cho tới khi Admin cập nhật tồn kho > 0.', 0, 0, 14, 213, 4.58, 0, 'active', '2026-02-07 00:00:00');

-- 5. PRODUCT_IMAGES
INSERT INTO product_images (product_id, image_url, alt_text, is_primary, sort_order) VALUES
(1, 'assets/images/products/cpu-intel.jpg', 'Intel Core i3-14100F (4 nhân 8 luồng, Turbo 4.7GHz)', 1, 0),
(1, 'assets/images/products/mb-matx.jpg', 'Intel Core i3-14100F (4 nhân 8 luồng, Turbo 4.7GHz) - góc khác', 0, 1),
(2, 'assets/images/products/cpu-intel.jpg', 'Intel Core i5-14600KF (14 nhân 20 luồng, Turbo 5.3GHz)', 1, 0),
(2, 'assets/images/products/mb-atx.jpg', 'Intel Core i5-14600KF (14 nhân 20 luồng, Turbo 5.3GHz) - góc khác', 0, 1),
(3, 'assets/images/products/cpu-intel.jpg', 'Intel Core i7-14700K (20 nhân 28 luồng, Turbo 5.6GHz)', 1, 0),
(3, 'assets/images/products/cooler-aio-rgb.jpg', 'Intel Core i7-14700K (20 nhân 28 luồng, Turbo 5.6GHz) - góc khác', 0, 1),
(4, 'assets/images/products/cpu-ryzen-alt.jpg', 'AMD Ryzen 5 5600 (6 nhân 12 luồng, Turbo 4.4GHz)', 1, 0),
(4, 'assets/images/products/cpu-amd.jpg', 'AMD Ryzen 5 5600 (6 nhân 12 luồng, Turbo 4.4GHz) - góc khác', 0, 1),
(5, 'assets/images/products/cpu-amd.jpg', 'AMD Ryzen 5 7600 (6 nhân 12 luồng, Turbo 5.1GHz)', 1, 0),
(5, 'assets/images/products/cpu-ryzen-alt.jpg', 'AMD Ryzen 5 7600 (6 nhân 12 luồng, Turbo 5.1GHz) - góc khác', 0, 1),
(6, 'assets/images/products/cpu-amd.jpg', 'AMD Ryzen 7 7800X3D (8 nhân 16 luồng, 3D V-Cache)', 1, 0),
(6, 'assets/images/products/mb-atx.jpg', 'AMD Ryzen 7 7800X3D (8 nhân 16 luồng, 3D V-Cache) - góc khác', 0, 1),
(7, 'assets/images/products/mb-matx.jpg', 'MSI PRO B760M-P DDR4 (LGA1700, mATX)', 1, 0),
(7, 'assets/images/products/mb-atx.jpg', 'MSI PRO B760M-P DDR4 (LGA1700, mATX) - góc khác', 0, 1),
(8, 'assets/images/products/mb-atx.jpg', 'ASUS TUF Gaming Z790-PLUS WIFI DDR5 (LGA1700, ATX)', 1, 0),
(8, 'assets/images/products/mb-matx.jpg', 'ASUS TUF Gaming Z790-PLUS WIFI DDR5 (LGA1700, ATX) - góc khác', 0, 1),
(9, 'assets/images/products/mb-matx.jpg', 'Gigabyte B550M AORUS ELITE (AM4, mATX)', 1, 0),
(9, 'assets/images/products/cpu-ryzen-alt.jpg', 'Gigabyte B550M AORUS ELITE (AM4, mATX) - góc khác', 0, 1),
(10, 'assets/images/products/mb-atx.jpg', 'ASUS ROG STRIX B650-A GAMING WIFI (AM5, ATX)', 1, 0),
(10, 'assets/images/products/cpu-amd.jpg', 'ASUS ROG STRIX B650-A GAMING WIFI (AM5, ATX) - góc khác', 0, 1),
(11, 'assets/images/products/mb-matx.jpg', 'ASRock B650I Lightning WiFi (AM5, Mini-ITX)', 1, 0),
(11, 'assets/images/products/case-compact.jpg', 'ASRock B650I Lightning WiFi (AM5, Mini-ITX) - góc khác', 0, 1),
(12, 'assets/images/products/ram-ddr4.jpg', 'Corsair Vengeance LPX 16GB (2x8GB) DDR4 3200MHz', 1, 0),
(12, 'assets/images/products/ram-ddr5.jpg', 'Corsair Vengeance LPX 16GB (2x8GB) DDR4 3200MHz - góc khác', 0, 1),
(13, 'assets/images/products/ram-ddr4.jpg', 'Kingston Fury Beast 32GB (2x16GB) DDR4 3600MHz', 1, 0),
(13, 'assets/images/products/ram-ddr5.jpg', 'Kingston Fury Beast 32GB (2x16GB) DDR4 3600MHz - góc khác', 0, 1),
(14, 'assets/images/products/ram-ddr5.jpg', 'Corsair Vengeance RGB 32GB (2x16GB) DDR5 6000MHz', 1, 0),
(14, 'assets/images/products/ram-ddr4.jpg', 'Corsair Vengeance RGB 32GB (2x16GB) DDR5 6000MHz - góc khác', 0, 1),
(15, 'assets/images/products/ram-ddr5.jpg', 'G.Skill Trident Z5 Neo 32GB (2x16GB) DDR5 6000MHz CL30', 1, 0),
(15, 'assets/images/products/ram-ddr4.jpg', 'G.Skill Trident Z5 Neo 32GB (2x16GB) DDR5 6000MHz CL30 - góc khác', 0, 1),
(16, 'assets/images/products/vga-dual.jpg', 'ASUS Dual GeForce RTX 4060 OC Edition 8GB GDDR6', 1, 0),
(16, 'assets/images/products/vga-triple.jpg', 'ASUS Dual GeForce RTX 4060 OC Edition 8GB GDDR6 - góc khác', 0, 1),
(17, 'assets/images/products/vga-triple.jpg', 'Gigabyte GeForce RTX 4070 SUPER Windforce OC 12GB', 1, 0),
(17, 'assets/images/products/vga-dual.jpg', 'Gigabyte GeForce RTX 4070 SUPER Windforce OC 12GB - góc khác', 0, 1),
(18, 'assets/images/products/vga-triple.jpg', 'MSI GeForce RTX 4080 SUPER Gaming X Slim 16GB', 1, 0),
(18, 'assets/images/products/psu-modular.jpg', 'MSI GeForce RTX 4080 SUPER Gaming X Slim 16GB - góc khác', 0, 1),
(19, 'assets/images/products/vga-dual.jpg', 'Sapphire Pulse AMD Radeon RX 7800 XT 16GB GDDR6', 1, 0),
(19, 'assets/images/products/vga-triple.jpg', 'Sapphire Pulse AMD Radeon RX 7800 XT 16GB GDDR6 - góc khác', 0, 1),
(20, 'assets/images/products/ssd-nvme.jpg', 'Samsung 990 PRO 1TB PCIe 4.0 NVMe M.2 2280', 1, 0),
(20, 'assets/images/products/hdd-sata.jpg', 'Samsung 990 PRO 1TB PCIe 4.0 NVMe M.2 2280 - góc khác', 0, 1),
(21, 'assets/images/products/ssd-nvme.jpg', 'WD Black SN850X 2TB PCIe 4.0 NVMe M.2 2280', 1, 0),
(21, 'assets/images/products/hdd-sata.jpg', 'WD Black SN850X 2TB PCIe 4.0 NVMe M.2 2280 - góc khác', 0, 1),
(22, 'assets/images/products/hdd-sata.jpg', 'Crucial BX500 1TB 2.5" SATA III SSD', 1, 0),
(22, 'assets/images/products/ssd-nvme.jpg', 'Crucial BX500 1TB 2.5" SATA III SSD - góc khác', 0, 1),
(23, 'assets/images/products/hdd-sata.jpg', 'Seagate Barracuda 2TB 3.5" SATA III 7200rpm', 1, 0),
(23, 'assets/images/products/ssd-nvme.jpg', 'Seagate Barracuda 2TB 3.5" SATA III 7200rpm - góc khác', 0, 1),
(24, 'assets/images/products/psu-modular.jpg', 'Cooler Master MWE 550 Bronze V2 550W (80 Plus Bronze)', 1, 0),
(24, 'assets/images/products/vga-dual.jpg', 'Cooler Master MWE 550 Bronze V2 550W (80 Plus Bronze) - góc khác', 0, 1),
(25, 'assets/images/products/psu-modular.jpg', 'Corsair CX650 650W (80 Plus Bronze)', 1, 0),
(25, 'assets/images/products/case-atx.jpg', 'Corsair CX650 650W (80 Plus Bronze) - góc khác', 0, 1),
(26, 'assets/images/products/psu-modular.jpg', 'Seasonic Focus GX-750 750W (80 Plus Gold, Full Modular)', 1, 0),
(26, 'assets/images/products/vga-triple.jpg', 'Seasonic Focus GX-750 750W (80 Plus Gold, Full Modular) - góc khác', 0, 1),
(27, 'assets/images/products/psu-modular.jpg', 'Corsair RM850e 850W ATX 3.0 (80 Plus Gold, Full Modular)', 1, 0),
(27, 'assets/images/products/vga-triple.jpg', 'Corsair RM850e 850W ATX 3.0 (80 Plus Gold, Full Modular) - góc khác', 0, 1),
(28, 'assets/images/products/pc-case-alt.jpg', 'NZXT H6 Flow ATX Mid Tower Đen (Kính cường lực)', 1, 0),
(28, 'assets/images/products/case-atx.jpg', 'NZXT H6 Flow ATX Mid Tower Đen (Kính cường lực) - góc khác', 0, 1),
(29, 'assets/images/products/case-atx.jpg', 'DeepCool CH370 mATX Đen (Mặt lưới airflow)', 1, 0),
(29, 'assets/images/products/pc-case-alt.jpg', 'DeepCool CH370 mATX Đen (Mặt lưới airflow) - góc khác', 0, 1),
(30, 'assets/images/products/case-compact.jpg', 'Cooler Master NR200P Mini-ITX Nhỏ Gọn', 1, 0),
(30, 'assets/images/products/case-atx.jpg', 'Cooler Master NR200P Mini-ITX Nhỏ Gọn - góc khác', 0, 1),
(31, 'assets/images/products/cooler-tower.jpg', 'DeepCool AK400 Digital (Tản khí tháp đơn, LED nhiệt độ)', 1, 0),
(31, 'assets/images/products/cooler-aio-rgb.jpg', 'DeepCool AK400 Digital (Tản khí tháp đơn, LED nhiệt độ) - góc khác', 0, 1),
(32, 'assets/images/products/cooler-aio-rgb.jpg', 'NZXT Kraken 240 RGB AIO (Tản nước 240mm LCD)', 1, 0),
(32, 'assets/images/products/cooler-tower.jpg', 'NZXT Kraken 240 RGB AIO (Tản nước 240mm LCD) - góc khác', 0, 1),
(33, 'assets/images/products/monitor-gaming.jpg', 'LG UltraGear 27GP850-B 27" QHD 180Hz Nano IPS', 1, 0),
(33, 'assets/images/products/monitor-pro.jpg', 'LG UltraGear 27GP850-B 27" QHD 180Hz Nano IPS - góc khác', 0, 1),
(34, 'assets/images/products/monitor-pro.jpg', 'Dell UltraSharp U2424H 24" FHD 120Hz IPS', 1, 0),
(34, 'assets/images/products/monitor-gaming.jpg', 'Dell UltraSharp U2424H 24" FHD 120Hz IPS - góc khác', 0, 1),
(35, 'assets/images/products/mouse-gaming.jpg', 'Chuột gaming không dây Logitech G Pro X Superlight 2', 1, 0),
(35, 'assets/images/products/keyboard-mech.jpg', 'Chuột gaming không dây Logitech G Pro X Superlight 2 - góc khác', 0, 1),
(36, 'assets/images/products/keyboard-mech.jpg', 'Bàn phím cơ Keychron K8 Pro TKL RGB (Hot-swap, Bluetooth)', 1, 0),
(36, 'assets/images/products/keyboard.jpg', 'Bàn phím cơ Keychron K8 Pro TKL RGB (Hot-swap, Bluetooth) - góc khác', 0, 1),
(37, 'assets/images/products/psu-modular.jpg', 'EVGA SuperNOVA 900W 80 Plus Gold (Tạm hết hàng)', 1, 0);

-- 6. PRODUCT_SPECS (Thông số chuẩn hóa viết hoa, không khoảng trắng thừa)
INSERT INTO product_specs (product_id, spec_key, spec_value) VALUES
(1, 'SOCKET', 'LGA1700'),
(1, 'CORES', '4C/8T'),
(1, 'TDP', '60'),
(1, 'BASE_CLOCK', '3.5GHZ'),
(1, 'BOOST_CLOCK', '4.7GHZ'),
(1, 'IGPU', 'NO'),
(2, 'SOCKET', 'LGA1700'),
(2, 'CORES', '14C/20T'),
(2, 'TDP', '125'),
(2, 'BASE_CLOCK', '3.5GHZ'),
(2, 'BOOST_CLOCK', '5.3GHZ'),
(2, 'IGPU', 'NO'),
(3, 'SOCKET', 'LGA1700'),
(3, 'CORES', '20C/28T'),
(3, 'TDP', '125'),
(3, 'BASE_CLOCK', '3.4GHZ'),
(3, 'BOOST_CLOCK', '5.6GHZ'),
(3, 'IGPU', 'YES'),
(4, 'SOCKET', 'AM4'),
(4, 'CORES', '6C/12T'),
(4, 'TDP', '65'),
(4, 'BASE_CLOCK', '3.5GHZ'),
(4, 'BOOST_CLOCK', '4.4GHZ'),
(4, 'IGPU', 'NO'),
(5, 'SOCKET', 'AM5'),
(5, 'CORES', '6C/12T'),
(5, 'TDP', '65'),
(5, 'BASE_CLOCK', '3.8GHZ'),
(5, 'BOOST_CLOCK', '5.1GHZ'),
(5, 'IGPU', 'YES'),
(6, 'SOCKET', 'AM5'),
(6, 'CORES', '8C/16T'),
(6, 'TDP', '120'),
(6, 'BASE_CLOCK', '4.2GHZ'),
(6, 'BOOST_CLOCK', '5.0GHZ'),
(6, 'IGPU', 'YES'),
(7, 'SOCKET', 'LGA1700'),
(7, 'RAM_TYPE', 'DDR4'),
(7, 'FORM_FACTOR', 'MATX'),
(7, 'FORM_FACTOR_TIER', '2'),
(7, 'STORAGE_INTERFACE', 'NVME_M2'),
(7, 'STORAGE_INTERFACE', 'SATA'),
(7, 'CHIPSET', 'B760'),
(7, 'RAM_SLOTS', '4'),
(8, 'SOCKET', 'LGA1700'),
(8, 'RAM_TYPE', 'DDR5'),
(8, 'FORM_FACTOR', 'ATX'),
(8, 'FORM_FACTOR_TIER', '3'),
(8, 'STORAGE_INTERFACE', 'NVME_M2'),
(8, 'STORAGE_INTERFACE', 'SATA'),
(8, 'CHIPSET', 'Z790'),
(8, 'RAM_SLOTS', '4'),
(9, 'SOCKET', 'AM4'),
(9, 'RAM_TYPE', 'DDR4'),
(9, 'FORM_FACTOR', 'MATX'),
(9, 'FORM_FACTOR_TIER', '2'),
(9, 'STORAGE_INTERFACE', 'NVME_M2'),
(9, 'STORAGE_INTERFACE', 'SATA'),
(9, 'CHIPSET', 'B550'),
(9, 'RAM_SLOTS', '4'),
(10, 'SOCKET', 'AM5'),
(10, 'RAM_TYPE', 'DDR5'),
(10, 'FORM_FACTOR', 'ATX'),
(10, 'FORM_FACTOR_TIER', '3'),
(10, 'STORAGE_INTERFACE', 'NVME_M2'),
(10, 'STORAGE_INTERFACE', 'SATA'),
(10, 'CHIPSET', 'B650'),
(10, 'RAM_SLOTS', '4'),
(11, 'SOCKET', 'AM5'),
(11, 'RAM_TYPE', 'DDR5'),
(11, 'FORM_FACTOR', 'ITX'),
(11, 'FORM_FACTOR_TIER', '1'),
(11, 'STORAGE_INTERFACE', 'NVME_M2'),
(11, 'STORAGE_INTERFACE', 'SATA'),
(11, 'CHIPSET', 'B650'),
(11, 'RAM_SLOTS', '2'),
(12, 'RAM_TYPE', 'DDR4'),
(12, 'CAPACITY_GB', '16'),
(12, 'SPEED_MHZ', '3200'),
(12, 'KIT', '2X8GB'),
(13, 'RAM_TYPE', 'DDR4'),
(13, 'CAPACITY_GB', '32'),
(13, 'SPEED_MHZ', '3600'),
(13, 'KIT', '2X16GB'),
(14, 'RAM_TYPE', 'DDR5'),
(14, 'CAPACITY_GB', '32'),
(14, 'SPEED_MHZ', '6000'),
(14, 'KIT', '2X16GB'),
(15, 'RAM_TYPE', 'DDR5'),
(15, 'CAPACITY_GB', '32'),
(15, 'SPEED_MHZ', '6000'),
(15, 'KIT', '2X16GB'),
(16, 'MIN_PSU', '550'),
(16, 'VRAM', '8GB'),
(16, 'INTERFACE', 'PCIE_X16'),
(16, 'CHIP_SERIES', 'RTX_4060'),
(16, 'LENGTH_MM', '227'),
(17, 'MIN_PSU', '700'),
(17, 'VRAM', '12GB'),
(17, 'INTERFACE', 'PCIE_X16'),
(17, 'CHIP_SERIES', 'RTX_4070S'),
(17, 'LENGTH_MM', '261'),
(18, 'MIN_PSU', '850'),
(18, 'VRAM', '16GB'),
(18, 'INTERFACE', 'PCIE_X16'),
(18, 'CHIP_SERIES', 'RTX_4080S'),
(18, 'LENGTH_MM', '322'),
(19, 'MIN_PSU', '700'),
(19, 'VRAM', '16GB'),
(19, 'INTERFACE', 'PCIE_X16'),
(19, 'CHIP_SERIES', 'RX_7800XT'),
(19, 'LENGTH_MM', '280'),
(20, 'STORAGE_INTERFACE', 'NVME_M2'),
(20, 'CAPACITY_GB', '1000'),
(20, 'READ_SPEED', '7450MBS'),
(20, 'DRIVE_TYPE', 'SSD'),
(21, 'STORAGE_INTERFACE', 'NVME_M2'),
(21, 'CAPACITY_GB', '2000'),
(21, 'READ_SPEED', '7300MBS'),
(21, 'DRIVE_TYPE', 'SSD'),
(22, 'STORAGE_INTERFACE', 'SATA'),
(22, 'CAPACITY_GB', '1000'),
(22, 'READ_SPEED', '540MBS'),
(22, 'DRIVE_TYPE', 'SSD'),
(23, 'STORAGE_INTERFACE', 'SATA'),
(23, 'CAPACITY_GB', '2000'),
(23, 'RPM', '7200'),
(23, 'DRIVE_TYPE', 'HDD'),
(24, 'WATTAGE', '550'),
(24, 'EFFICIENCY', '80PLUS_BRONZE'),
(24, 'MODULAR', 'NON_MODULAR'),
(25, 'WATTAGE', '650'),
(25, 'EFFICIENCY', '80PLUS_BRONZE'),
(25, 'MODULAR', 'NON_MODULAR'),
(26, 'WATTAGE', '750'),
(26, 'EFFICIENCY', '80PLUS_GOLD'),
(26, 'MODULAR', 'FULL_MODULAR'),
(27, 'WATTAGE', '850'),
(27, 'EFFICIENCY', '80PLUS_GOLD'),
(27, 'MODULAR', 'FULL_MODULAR'),
(28, 'MAX_FORM_FACTOR_TIER', '3'),
(28, 'SUPPORTED_FORM_FACTOR', 'ATX'),
(28, 'SUPPORTED_FORM_FACTOR', 'MATX'),
(28, 'SUPPORTED_FORM_FACTOR', 'ITX'),
(28, 'COLOR', 'DEN'),
(29, 'MAX_FORM_FACTOR_TIER', '2'),
(29, 'SUPPORTED_FORM_FACTOR', 'MATX'),
(29, 'SUPPORTED_FORM_FACTOR', 'ITX'),
(29, 'COLOR', 'DEN'),
(30, 'MAX_FORM_FACTOR_TIER', '1'),
(30, 'SUPPORTED_FORM_FACTOR', 'ITX'),
(30, 'COLOR', 'DEN'),
(31, 'SUPPORTED_SOCKET', 'LGA1700'),
(31, 'SUPPORTED_SOCKET', 'AM4'),
(31, 'SUPPORTED_SOCKET', 'AM5'),
(31, 'COOLER_TYPE', 'AIR'),
(31, 'MAX_TDP', '220'),
(32, 'SUPPORTED_SOCKET', 'LGA1700'),
(32, 'SUPPORTED_SOCKET', 'AM4'),
(32, 'SUPPORTED_SOCKET', 'AM5'),
(32, 'COOLER_TYPE', 'AIO_240'),
(32, 'MAX_TDP', '300'),
(33, 'SIZE_INCH', '27'),
(33, 'RESOLUTION', 'QHD_2K'),
(33, 'REFRESH_RATE', '180HZ'),
(33, 'PANEL', 'IPS'),
(34, 'SIZE_INCH', '24'),
(34, 'RESOLUTION', 'FHD'),
(34, 'REFRESH_RATE', '120HZ'),
(34, 'PANEL', 'IPS'),
(35, 'CONNECTION', 'WIRELESS_2.4GHZ'),
(35, 'WEIGHT_G', '60'),
(35, 'SENSOR', 'HERO_2'),
(36, 'CONNECTION', 'BLUETOOTH_USBC'),
(36, 'LAYOUT', 'TKL_87'),
(36, 'SWITCH', 'HOTSWAP_MECHANICAL'),
(37, 'WATTAGE', '900'),
(37, 'EFFICIENCY', '80PLUS_GOLD'),
(37, 'MODULAR', 'FULL_MODULAR');

-- 7. COMPATIBILITY_RULES (12 quy tắc động điều khiển khu vực Linh kiện tương thích gợi ý)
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

-- 8. COUPONS
INSERT INTO coupons (coupon_id, code, description, discount_type, discount_value, max_discount, min_order_amount, usage_limit, used_count, start_at, end_at, is_active) VALUES
(1, 'THANHCONG10', 'Giảm 10% tối đa 1.500.000₫ cho đơn từ 5.000.000₫', 'percent', 10, 1500000, 5000000, 100, 12, '2025-01-01 00:00:00', '2028-12-31 23:59:59', 1),
(2, 'BUILDPC500', 'Giảm ngay 500.000₫ cho đơn build linh kiện từ 10.000.000₫', 'fixed', 500000, NULL, 10000000, 50, 7, '2026-01-01 00:00:00', '2028-12-31 23:59:59', 1),
(3, 'CHAOHE200', 'Giảm 200.000₫ cho đơn từ 2.000.000₫', 'fixed', 200000, NULL, 2000000, 200, 24, '2026-01-01 00:00:00', '2028-12-31 23:59:59', 1),
(4, 'HETHAN2025', 'Mã khuyến mãi đã hết hạn (kiểm thử validate)', 'fixed', 300000, NULL, 1000000, 50, 50, '2025-01-01 00:00:00', '2025-12-31 23:59:59', 1);

-- 9. CARTS & CART_DETAILS
INSERT INTO carts (cart_id, user_id) VALUES (1, 2), (2, 3), (3, 4);
INSERT INTO cart_details (cart_id, product_id, quantity) VALUES (1, 14, 1);

-- 10. ORDERS, ORDER_DETAILS & PAYMENTS
INSERT INTO orders (order_id, order_code, user_id, coupon_id, coupon_code, customer_name, customer_phone, shipping_address, note, shipping_method, shipping_fee, subtotal, discount_amount, total_amount, status, created_at, updated_at) VALUES
(1, 'TC2025091501', 2, NULL, NULL, 'Nguyễn Minh Khang', '0912345678', '45 Lê Lợi, Q.1, TP.HCM', 'Giao hàng giờ hành chính, kiểm tra trước khi thanh toán.', 'standard', 0, 12780000, 0, 12780000, 'delivered', '2025-09-15 10:20:00', '2025-09-15 10:20:00'),
(2, 'TC2025112002', 3, 1, 'THANHCONG10', 'Trần Thảo Linh', '0987654321', '210 Cầu Giấy, Hà Nội', 'Giao hàng giờ hành chính, kiểm tra trước khi thanh toán.', 'express', 50000, 18680000, 1500000, 17230000, 'delivered', '2025-11-20 15:40:00', '2025-11-20 15:40:00'),
(3, 'TC2026021403', 4, NULL, NULL, 'Lê Quốc Hùng', '0933445566', '78 Nguyễn Văn Linh, Đà Nẵng', 'Giao hàng giờ hành chính, kiểm tra trước khi thanh toán.', 'standard', 30000, 6530000, 0, 6560000, 'delivered', '2026-02-14 09:10:00', '2026-02-14 09:10:00'),
(4, 'TC2026040504', 2, 2, 'BUILDPC500', 'Nguyễn Minh Khang', '0912345678', '45 Lê Lợi, Q.1, TP.HCM', 'Giao hàng giờ hành chính, kiểm tra trước khi thanh toán.', 'pickup', 0, 13170000, 500000, 12670000, 'delivered', '2026-04-05 16:00:00', '2026-04-05 16:00:00'),
(5, 'TC2026061805', 3, NULL, NULL, 'Trần Thảo Linh', '0987654321', '210 Cầu Giấy, Hà Nội', 'Giao hàng giờ hành chính, kiểm tra trước khi thanh toán.', 'standard', 0, 9480000, 0, 9480000, 'delivered', '2026-06-18 11:25:00', '2026-06-18 11:25:00'),
(6, 'TC2026082206', 4, 1, 'THANHCONG10', 'Lê Quốc Hùng', '0933445566', '78 Nguyễn Văn Linh, Đà Nẵng', 'Giao hàng giờ hành chính, kiểm tra trước khi thanh toán.', 'express', 50000, 19170000, 1500000, 17720000, 'delivered', '2026-08-22 14:15:00', '2026-08-22 14:15:00'),
(7, 'TC2026101007', 2, NULL, NULL, 'Nguyễn Minh Khang', '0912345678', '45 Lê Lợi, Q.1, TP.HCM', 'Giao hàng giờ hành chính, kiểm tra trước khi thanh toán.', 'standard', 0, 11530000, 0, 11530000, 'delivered', '2026-10-10 13:50:00', '2026-10-10 13:50:00'),
(8, 'TC2026112508', 3, 2, 'BUILDPC500', 'Trần Thảo Linh', '0987654321', '210 Cầu Giấy, Hà Nội', 'Giao hàng giờ hành chính, kiểm tra trước khi thanh toán.', 'standard', 0, 30980000, 500000, 30480000, 'delivered', '2026-11-25 18:10:00', '2026-11-25 18:10:00'),
(9, 'TC2026121509', 4, NULL, NULL, 'Lê Quốc Hùng', '0933445566', '78 Nguyễn Văn Linh, Đà Nẵng', 'Giao hàng giờ hành chính, kiểm tra trước khi thanh toán.', 'standard', 0, 13580000, 0, 13580000, 'delivered', '2026-12-15 09:30:00', '2026-12-15 09:30:00'),
(10, 'TC2026121910', 2, 3, 'CHAOHE200', 'Nguyễn Minh Khang', '0912345678', '45 Lê Lợi, Q.1, TP.HCM', 'Giao hàng giờ hành chính, kiểm tra trước khi thanh toán.', 'express', 50000, 3840000, 200000, 3690000, 'shipping', '2026-12-19 14:05:00', '2026-12-19 14:05:00'),
(11, 'TC2026122111', 3, NULL, NULL, 'Trần Thảo Linh', '0987654321', '210 Cầu Giấy, Hà Nội', 'Giao hàng giờ hành chính, kiểm tra trước khi thanh toán.', 'standard', 0, 4280000, 0, 4280000, 'confirmed', '2026-12-21 10:45:00', '2026-12-21 10:45:00'),
(12, 'TC2026122212', 2, NULL, NULL, 'Nguyễn Minh Khang', '0912345678', '45 Lê Lợi, Q.1, TP.HCM', 'Giao hàng giờ hành chính, kiểm tra trước khi thanh toán.', 'standard', 30000, 6230000, 0, 6260000, 'pending', '2026-12-22 08:30:00', '2026-12-22 08:30:00');
INSERT INTO order_details (order_id, product_id, product_name, product_sku, unit_price, quantity, line_total) VALUES
(1, 2, 'Intel Core i5-14600KF (14 nhân 20 luồng, Turbo 5.3GHz)', 'CPU-I5-14600KF', 6290000, 1, 6290000),
(1, 8, 'ASUS TUF Gaming Z790-PLUS WIFI DDR5 (LGA1700, ATX)', 'MB-ASUS-Z790-D5', 6490000, 1, 6490000),
(2, 17, 'Gigabyte GeForce RTX 4070 SUPER Windforce OC 12GB', 'VGA-GB-4070S', 15990000, 1, 15990000),
(2, 26, 'Seasonic Focus GX-750 750W (80 Plus Gold, Full Modular)', 'PSU-SS-750', 2690000, 1, 2690000),
(3, 4, 'AMD Ryzen 5 5600 (6 nhân 12 luồng, Turbo 4.4GHz)', 'CPU-R5-5600', 2890000, 1, 2890000),
(3, 9, 'Gigabyte B550M AORUS ELITE (AM4, mATX)', 'MB-GB-B550M-D4', 2690000, 1, 2690000),
(3, 12, 'Corsair Vengeance LPX 16GB (2x8GB) DDR4 3200MHz', 'RAM-COR-16D4', 950000, 1, 950000),
(4, 5, 'AMD Ryzen 5 7600 (6 nhân 12 luồng, Turbo 5.1GHz)', 'CPU-R5-7600', 4790000, 1, 4790000),
(4, 10, 'ASUS ROG STRIX B650-A GAMING WIFI (AM5, ATX)', 'MB-ASUS-B650-D5', 5390000, 1, 5390000),
(4, 14, 'Corsair Vengeance RGB 32GB (2x16GB) DDR5 6000MHz', 'RAM-COR-32D5', 2990000, 1, 2990000),
(5, 33, 'LG UltraGear 27GP850-B 27" QHD 180Hz Nano IPS', 'MON-LG-27GP', 6290000, 1, 6290000),
(5, 35, 'Chuột gaming không dây Logitech G Pro X Superlight 2', 'ACC-LOG-GPX2', 3190000, 1, 3190000),
(6, 6, 'AMD Ryzen 7 7800X3D (8 nhân 16 luồng, 3D V-Cache)', 'CPU-R7-7800X3D', 10290000, 1, 10290000),
(6, 10, 'ASUS ROG STRIX B650-A GAMING WIFI (AM5, ATX)', 'MB-ASUS-B650-D5', 5390000, 1, 5390000),
(6, 15, 'G.Skill Trident Z5 Neo 32GB (2x16GB) DDR5 6000MHz CL30', 'RAM-GSK-32D5', 3490000, 1, 3490000),
(7, 16, 'ASUS Dual GeForce RTX 4060 OC Edition 8GB GDDR6', 'VGA-ASUS-4060', 7790000, 1, 7790000),
(7, 24, 'Cooler Master MWE 550 Bronze V2 550W (80 Plus Bronze)', 'PSU-CM-550', 1150000, 1, 1150000),
(7, 20, 'Samsung 990 PRO 1TB PCIe 4.0 NVMe M.2 2280', 'SSD-SAM-990PRO', 2590000, 1, 2590000),
(8, 18, 'MSI GeForce RTX 4080 SUPER Gaming X Slim 16GB', 'VGA-MSI-4080S', 27490000, 1, 27490000),
(8, 27, 'Corsair RM850e 850W ATX 3.0 (80 Plus Gold, Full Modular)', 'PSU-COR-850', 3490000, 1, 3490000),
(9, 3, 'Intel Core i7-14700K (20 nhân 28 luồng, Turbo 5.6GHz)', 'CPU-I7-14700K', 9890000, 1, 9890000),
(9, 32, 'NZXT Kraken 240 RGB AIO (Tản nước 240mm LCD)', 'COOL-NZXT-K240', 3690000, 1, 3690000),
(10, 36, 'Bàn phím cơ Keychron K8 Pro TKL RGB (Hot-swap, Bluetooth)', 'ACC-KEY-K8P', 2490000, 1, 2490000),
(10, 22, 'Crucial BX500 1TB 2.5" SATA III SSD', 'SSD-CRU-BX500', 1350000, 1, 1350000),
(11, 28, 'NZXT H6 Flow ATX Mid Tower Đen (Kính cường lực)', 'CASE-NZXT-H6', 2590000, 1, 2590000),
(11, 25, 'Corsair CX650 650W (80 Plus Bronze)', 'PSU-COR-650', 1690000, 1, 1690000),
(12, 1, 'Intel Core i3-14100F (4 nhân 8 luồng, Turbo 4.7GHz)', 'CPU-I3-14100F', 2490000, 1, 2490000),
(12, 7, 'MSI PRO B760M-P DDR4 (LGA1700, mATX)', 'MB-MSI-B760M-D4', 2790000, 1, 2790000),
(12, 12, 'Corsair Vengeance LPX 16GB (2x8GB) DDR4 3200MHz', 'RAM-COR-16D4', 950000, 1, 950000);
INSERT INTO payments (order_id, method, status, amount, transaction_ref, paid_at, created_at) VALUES
(1, 'bank_transfer', 'paid', 12780000, 'TXN-TC2025091501', '2025-09-15 10:20:00', '2025-09-15 10:20:00'),
(2, 'vnpay', 'paid', 17230000, 'TXN-TC2025112002', '2025-11-20 15:40:00', '2025-11-20 15:40:00'),
(3, 'cod', 'paid', 6560000, NULL, '2026-02-14 09:10:00', '2026-02-14 09:10:00'),
(4, 'momo_qr', 'paid', 12670000, 'TXN-TC2026040504', '2026-04-05 16:00:00', '2026-04-05 16:00:00'),
(5, 'bank_transfer', 'paid', 9480000, 'TXN-TC2026061805', '2026-06-18 11:25:00', '2026-06-18 11:25:00'),
(6, 'vnpay', 'paid', 17720000, 'TXN-TC2026082206', '2026-08-22 14:15:00', '2026-08-22 14:15:00'),
(7, 'cod', 'paid', 11530000, NULL, '2026-10-10 13:50:00', '2026-10-10 13:50:00'),
(8, 'bank_transfer', 'paid', 30480000, 'TXN-TC2026112508', '2026-11-25 18:10:00', '2026-11-25 18:10:00'),
(9, 'momo_qr', 'paid', 13580000, 'TXN-TC2026121509', '2026-12-15 09:30:00', '2026-12-15 09:30:00'),
(10, 'cod', 'unpaid', 3690000, NULL, NULL, '2026-12-19 14:05:00'),
(11, 'bank_transfer', 'paid', 4280000, 'TXN-TC2026122111', '2026-12-21 10:45:00', '2026-12-21 10:45:00'),
(12, 'cod', 'unpaid', 6260000, NULL, NULL, '2026-12-22 08:30:00');

-- 11. REVIEWS
INSERT INTO reviews (product_id, user_id, rating, comment, is_approved, created_at) VALUES
(2, 2, 5, 'Hiệu năng chơi game và render quá ổn định trong tầm giá. Nhân viên Thành Công tư vấn chuẩn tương thích main Z790!', 1, '2026-09-20 11:00:00'),
(8, 2, 5, 'Mainboard build chắc chắn, tản VRM rất dày, cắm DDR5 bật XMP lên ngay lần đầu.', 1, '2026-09-21 15:10:00'),
(17, 3, 5, 'RTX 4070 SUPER mát và êm, chiến game 2K ultra không tụt khung hình. Đóng gói giao nhanh.', 1, '2026-05-12 09:20:00'),
(26, 3, 5, 'Nguồn Seasonic full modular đi dây rất gọn, yên tâm chạy lâu dài.', 1, '2026-05-14 10:05:00'),
(5, 4, 5, 'Ryzen 5 7600 rất mát, dùng tản khí AK400 là dư sức chạy game cả ngày.', 1, '2026-07-08 16:40:00'),
(10, 4, 4, 'Thiết kế bạc đen sang trọng, đủ cổng M.2 NVMe. Hài lòng với dịch vụ bảo hành.', 1, '2026-08-29 14:30:00'),
(16, 2, 5, 'Lắp vào case mATX vừa khít, nguồn 550W chạy mượt RTX 4060 không vấn đề.', 1, '2026-10-18 19:00:00'),
(33, 3, 5, 'Màn Nano IPS màu rất đẹp, 180Hz chơi FPS khác biệt rõ rệt.', 1, '2026-06-25 12:15:00'),
(20, 2, 5, 'Samsung 990 PRO khởi động Windows chỉ vài giây, hàng chính hãng tem đầy đủ.', 1, '2026-10-19 08:45:00'),
(14, 4, 4, 'LED RGB đẹp dịu mắt, đồng bộ với bo mạch chủ dễ dàng.', 1, '2026-11-02 20:10:00');

-- 12. FAVORITES
INSERT INTO favorites (user_id, product_id) VALUES (2, 2), (2, 8), (2, 17), (3, 6), (3, 18);

SET FOREIGN_KEY_CHECKS = 1;
