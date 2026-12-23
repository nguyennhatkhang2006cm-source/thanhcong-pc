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
DROP TABLE IF EXISTS homepage_suggestions;
DROP TABLE IF EXISTS site_banners;
DROP TABLE IF EXISTS system_migrations;
DROP TABLE IF EXISTS chat_messages;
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
    image_data LONGBLOB NULL,
    mime_type VARCHAR(80) NULL,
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
    need_vat_invoice TINYINT(1) NOT NULL DEFAULT 0,
    vat_company_name VARCHAR(255) NULL,
    vat_tax_code VARCHAR(50) NULL,
    vat_company_address VARCHAR(500) NULL,
    vat_email VARCHAR(190) NULL,
    transfer_content VARCHAR(120) NULL,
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

-- 16. ChatMessages (Hỗ trợ trò chuyện trực tiếp Khách hàng <-> Admin)
CREATE TABLE chat_messages (
    message_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id INT UNSIGNED NOT NULL,
    sender_id INT UNSIGNED NOT NULL,
    sender_role ENUM('customer', 'admin') NOT NULL,
    message TEXT NOT NULL,
    is_read_by_customer TINYINT(1) NOT NULL DEFAULT 0,
    is_read_by_admin TINYINT(1) NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_chat_customer_time (customer_id, created_at, message_id),
    INDEX idx_chat_unread_admin (is_read_by_admin, customer_id),
    CONSTRAINT fk_chat_customer FOREIGN KEY (customer_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_chat_sender FOREIGN KEY (sender_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 17. SystemMigrations (Đánh dấu migration đã chạy an toàn trên Cloud DB)
CREATE TABLE system_migrations (
    migration_key VARCHAR(120) PRIMARY KEY,
    applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 18. SiteBanners (Quản lý banner trượt trang chủ, thẻ gợi ý cạnh banner & banner giữa trang)
CREATE TABLE site_banners (
    banner_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    placement ENUM('hero_slide', 'hero_side', 'mid_banner') NOT NULL DEFAULT 'hero_slide',
    badge_text VARCHAR(120) NULL,
    badge_variant ENUM('primary', 'success', 'warning') NOT NULL DEFAULT 'primary',
    title VARCHAR(255) NOT NULL,
    subtitle TEXT NULL,
    image_url VARCHAR(500) NULL,
    image_data LONGBLOB NULL,
    mime_type VARCHAR(80) NULL,
    overlay_theme VARCHAR(30) NOT NULL DEFAULT 'dark',
    cta_primary_text VARCHAR(120) NULL,
    cta_primary_link VARCHAR(255) NULL,
    cta_secondary_text VARCHAR(120) NULL,
    cta_secondary_link VARCHAR(255) NULL,
    sort_order INT NOT NULL DEFAULT 0,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_banners_placement (placement, is_active, sort_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 19. HomepageSuggestions (Quản lý danh sách gợi ý sản phẩm hiển thị trên trang chủ)
CREATE TABLE homepage_suggestions (
    suggestion_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    section_key ENUM('featured', 'recommended') NOT NULL DEFAULT 'featured',
    product_id INT UNSIGNED NOT NULL,
    badge_text VARCHAR(80) NULL,
    reason_text VARCHAR(180) NULL,
    sort_order INT NOT NULL DEFAULT 0,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_home_sug_section_product (section_key, product_id),
    INDEX idx_home_sug_sort (section_key, is_active, sort_order, suggestion_id),
    CONSTRAINT fk_home_sug_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;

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


-- =====================================================================
-- SEED BỔ SUNG CPU & MAINBOARD MỚI 2026 (AN TOÀN, KHÔNG TRÙNG LẶP)
-- Tương thích MySQL 8.0+ / MariaDB 10.6+ / TiDB Cloud
-- Bao gồm:
--   - 10 CPU Desktop (5 AMD AM5, 5 Intel LGA 1851)
--   - 10 Chip ARM/SoC tham khảo (5 Apple Silicon, 5 Qualcomm — BUILD_ELIGIBLE=NO)
--   - 20 Mainboard (ASUS, Gigabyte, MSI, ASRock — AM5 / LGA 1851 / LGA 1700)
-- =====================================================================
SET NAMES utf8mb4;
SET time_zone = '+07:00';
SET FOREIGN_KEY_CHECKS = 0;

-- 1. Đảm bảo danh mục CPU & MAINBOARD tồn tại (giữ nguyên ID nếu đã có)
INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'CPU (Bộ vi xử lý)', 'cpu', 'CPU', 'Vi xử lý Intel Core & AMD Ryzen chính hãng', 'cpu', 'assets/images/products/cpu-intel.jpg', 1, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'CPU' OR slug = 'cpu');

INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'Mainboard (Bo mạch chủ)', 'mainboard', 'MAINBOARD', 'Bo mạch chủ AM5, LGA1851, LGA1700 DDR4/DDR5', 'motherboard', 'assets/images/products/mb-atx.jpg', 2, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'MAINBOARD' OR slug = 'mainboard');

SET @cat_cpu := (SELECT category_id FROM categories WHERE code = 'CPU' ORDER BY category_id ASC LIMIT 1);
SET @cat_mb  := (SELECT category_id FROM categories WHERE code = 'MAINBOARD' ORDER BY category_id ASC LIMIT 1);

-- Cập nhật mô tả danh mục Mainboard để phản ánh socket mới
UPDATE categories
SET description = 'Bo mạch chủ AM5, LGA1851, LGA1700 DDR4/DDR5 chính hãng'
WHERE category_id = @cat_mb;

-- =====================================================================
-- 2. CPU DESKTOP (AMD AM5 & INTEL LGA 1851) — ĐỦ THÔNG SỐ BUILD PC
-- =====================================================================

-- 2.1 AMD Ryzen 9 9950X3D
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-AMD-9950X3D', 'AMD Ryzen 9 9950X3D', 'amd-ryzen-9-9950x3d', 'AMD', 'Malaysia', 36, 15950000, NULL, 10,
        '16C/32T, 3D V-Cache 144MB, Boost 5.7GHz, Socket AM5, TDP 170W',
        'Vi xử lý flagship AMD Ryzen 9 9950X3D kiến trúc Zen 5 tích hợp 3D V-Cache thế hệ mới (144MB Cache), 16 nhân 32 luồng, xung Boost tối đa 5.7GHz, hỗ trợ RAM DDR5 trên socket AM5.', 1, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.2 AMD Ryzen 9 9950X
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-AMD-9950X', 'AMD Ryzen 9 9950X', 'amd-ryzen-9-9950x', 'AMD', 'Malaysia', 36, 13990000, NULL, 12,
        '16C/32T, kiến trúc Zen 5, Boost 5.7GHz, 80MB Cache, Socket AM5, TDP 170W',
        'AMD Ryzen 9 9950X sở hữu 16 nhân 32 luồng Zen 5, tổng bộ nhớ đệm 80MB, xung nhịp tối đa 5.7GHz, tương thích bo mạch chủ AM5 DDR5.', 1, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.3 AMD Ryzen 9 9900X
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-AMD-9900X', 'AMD Ryzen 9 9900X', 'amd-ryzen-9-9900x', 'AMD', 'Malaysia', 36, 10535000, NULL, 14,
        '12C/24T, kiến trúc Zen 5, Boost 5.6GHz, Socket AM5, TDP 120W',
        'AMD Ryzen 9 9900X 12 nhân 24 luồng, xung Boost 5.6GHz với mức TDP tối ưu 120W, lựa chọn cân bằng cho render & gaming cao cấp trên AM5.', 1, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.4 AMD Ryzen 7 9700X
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-AMD-9700X', 'AMD Ryzen 7 9700X', 'amd-ryzen-7-9700x', 'AMD', 'Malaysia', 36, 5999000, NULL, 18,
        '8C/16T, Boost 5.5GHz, 32MB L3 Cache, Socket AM5, TDP 65W mát mẻ',
        'AMD Ryzen 7 9700X 8 nhân 16 luồng Zen 5, xung Boost 5.5GHz, 32MB Cache, TDP chỉ 65W siêu tiết kiệm điện cho dàn PC gaming tầm trung - cao.', 1, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.5 AMD Ryzen 7 7700
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-AMD-7700', 'AMD Ryzen 7 7700', 'amd-ryzen-7-7700', 'AMD', 'Malaysia', 36, 4990000, NULL, 20,
        '8C/16T, Boost 5.3GHz, 32MB Cache, Socket AM5, TDP 65W',
        'AMD Ryzen 7 7700 8 nhân 16 luồng chuẩn AM5 DDR5 giá cực tốt, hiệu năng ổn định cho gaming 1080p/2K và đồ họa cơ bản.', 1, 0, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.6 Intel Core Ultra 9 285K
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-INT-U9-285K', 'Intel Core Ultra 9 285K', 'intel-core-ultra-9-285k', 'Intel', 'Việt Nam', 36, 14990000, NULL, 10,
        '24C/24T, tích hợp NPU AI, Socket LGA 1851, hỗ trợ RAM DDR5',
        'Intel Core Ultra 9 285K (Arrow Lake-S) 24 nhân 24 luồng, tích hợp NPU xử lý AI chuyên dụng, chạy trên bo mạch chủ Socket LGA 1851 (Z890) DDR5.', 1, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.7 Intel Core Ultra 7 270K Plus
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-INT-U7-270KP', 'Intel Core Ultra 7 270K Plus', 'intel-core-ultra-7-270k-plus', 'Intel', 'Việt Nam', 36, 7990000, NULL, 14,
        '24C/24T, Boost 5.5GHz, 36MB Cache, Socket LGA 1851, DDR5',
        'Intel Core Ultra 7 270K Plus với 24 nhân 24 luồng, xung Boost 5.5GHz và bộ nhớ đệm 36MB Cache trên nền tảng Socket LGA 1851.', 1, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.8 Intel Core Ultra 7 265K
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-INT-U7-265K', 'Intel Core Ultra 7 265K', 'intel-core-ultra-7-265k', 'Intel', 'Việt Nam', 36, 7950000, NULL, 16,
        '20C/20T, Boost 5.5GHz, 30MB Cache, Socket LGA 1851, DDR5',
        'Intel Core Ultra 7 265K 20 nhân 20 luồng, xung nhịp tối đa 5.5GHz, 30MB Cache, tích hợp NPU AI và đồ họa tích hợp cho dàn PC LGA 1851.', 1, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.9 Intel Core Ultra 5 250K Plus
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-INT-U5-250KP', 'Intel Core Ultra 5 250K Plus', 'intel-core-ultra-5-250k-plus', 'Intel', 'Việt Nam', 36, 5500000, NULL, 18,
        '18C/18T (6P+12E), Boost 5.3GHz, 30MB Cache, Socket LGA 1851',
        'Intel Core Ultra 5 250K Plus sở hữu 18 nhân 18 luồng (6 P-Core + 12 E-Core), xung Boost 5.3GHz, 30MB Cache, hiệu năng/giá xuất sắc trên Socket LGA 1851.', 1, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.10 Intel Core Ultra 5 245KF (không iGPU — bắt buộc VGA rời)
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-INT-U5-245KF', 'Intel Core Ultra 5 245KF', 'intel-core-ultra-5-245kf', 'Intel', 'Việt Nam', 36, 4590000, NULL, 20,
        '14C/14T, Boost 5.2GHz, Socket LGA 1851 (Không GPU tích hợp - bắt buộc dùng VGA rời)',
        'Intel Core Ultra 5 245KF 14 nhân 14 luồng, xung Boost 5.2GHz. Lưu ý: phiên bản KF không có GPU tích hợp, bắt buộc phải lắp kèm card màn hình (VGA rời) khi build PC.', 0, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- =====================================================================
-- 3. CHIP ARM / TÍCH HỢP (THAM KHẢO — LOẠI TRỪ KHỎI /build-pc DESKTOP)
-- =====================================================================
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES
(@cat_cpu, 'SOC-APL-M5-ULTRA', 'Apple M5 Ultra', 'apple-m5-ultra', 'Apple', 'Mỹ', 12, 45000000, NULL, 5,
 'Chip ARM SoC tích hợp hiệu năng siêu cao (chỉ tham khảo, không dùng cho Build PC Desktop)',
 'Apple M5 Ultra kiến trúc ARM SoC tích hợp GPU & Unified Memory. Sản phẩm trưng bày/tham khảo, không tương thích mainboard PC desktop tự lắp.', 0, 1, 'active'),
(@cat_cpu, 'SOC-APL-M6', 'Apple M6', 'apple-m6', 'Apple', 'Mỹ', 12, 28000000, NULL, 5,
 'Chip ARM SoC Apple Silicon thế hệ mới (tham khảo, không ghép Build PC Desktop)',
 'Apple M6 kiến trúc ARM SoC tối ưu AI và tiết kiệm năng lượng. Không dùng để lắp ráp với bo mạch chủ desktop.', 0, 1, 'active'),
(@cat_cpu, 'SOC-APL-M5-PRO', 'Apple M5 Pro', 'apple-m5-pro', 'Apple', 'Mỹ', 12, 25000000, NULL, 5,
 'Chip ARM SoC Apple Silicon dòng Pro (tham khảo, không ghép Build PC Desktop)',
 'Apple M5 Pro tích hợp CPU/GPU/Unified Memory trên một đế SoC. Chỉ trưng bày tham khảo.', 0, 1, 'active'),
(@cat_cpu, 'SOC-APL-M5', 'Apple M5', 'apple-m5', 'Apple', 'Mỹ', 12, 18000000, NULL, 5,
 'Chip ARM SoC Apple Silicon tiêu chuẩn (tham khảo, không ghép Build PC Desktop)',
 'Apple M5 kiến trúc ARM hiệu suất cao. Không tương thích bo mạch chủ desktop x86.', 0, 1, 'active'),
(@cat_cpu, 'SOC-APL-M4', 'Apple M4', 'apple-m4', 'Apple', 'Mỹ', 12, 15000000, NULL, 5,
 'Chip ARM SoC Apple Silicon M4 (tham khảo, không ghép Build PC Desktop)',
 'Apple M4 tích hợp Neural Engine mạnh mẽ. Chỉ phục vụ trưng bày/tham khảo.', 0, 0, 'active'),
(@cat_cpu, 'SOC-QC-8ELITE-G5', 'Qualcomm Snapdragon 8 Elite Gen 5', 'qualcomm-snapdragon-8-elite-gen-5', 'Qualcomm', 'Mỹ', 12, 12000000, NULL, 5,
 'Chip ARM SoC Qualcomm hiệu năng cao (tham khảo, không ghép Build PC Desktop)',
 'Qualcomm Snapdragon 8 Elite Gen 5 kiến trúc ARM64 Oryon thế hệ mới. Chỉ trưng bày tham khảo, không dùng cho PC desktop tự lắp.', 0, 1, 'active'),
(@cat_cpu, 'SOC-QC-8ELITE', 'Qualcomm Snapdragon 8 Elite', 'qualcomm-snapdragon-8-elite', 'Qualcomm', 'Mỹ', 12, 10000000, NULL, 5,
 'Chip ARM SoC Qualcomm Snapdragon 8 Elite (tham khảo, không ghép Build PC Desktop)',
 'Qualcomm Snapdragon 8 Elite tích hợp CPU Oryon, GPU Adreno & NPU Hexagon. Không dùng trong cấu hình PC Desktop.', 0, 0, 'active'),
(@cat_cpu, 'SOC-QC-XELITE-80', 'Qualcomm Snapdragon X Elite (X1E-80-100)', 'qualcomm-snapdragon-x-elite-x1e-80-100', 'Qualcomm', 'Mỹ', 12, 14500000, NULL, 5,
 'Chip ARM SoC Copilot+ PC X1E-80-100 (tham khảo, không ghép Build PC Desktop)',
 'Qualcomm Snapdragon X Elite (X1E-80-100) dành cho thiết bị ARM tích hợp. Không ghép vào mainboard desktop.', 0, 0, 'active'),
(@cat_cpu, 'SOC-QC-X-26', 'Qualcomm Snapdragon X (X1-26-100)', 'qualcomm-snapdragon-x-x1-26-100', 'Qualcomm', 'Mỹ', 12, 8500000, NULL, 5,
 'Chip ARM SoC Qualcomm Snapdragon X X1-26-100 (tham khảo, không ghép Build PC Desktop)',
 'Qualcomm Snapdragon X (X1-26-100) kiến trúc ARM tích hợp. Không sử dụng trong bộ lọc Build PC desktop.', 0, 0, 'active'),
(@cat_cpu, 'SOC-QC-X35', 'Qualcomm Snapdragon X35', 'qualcomm-snapdragon-x35', 'Qualcomm', 'Mỹ', 12, 6500000, NULL, 5,
 'Chip tích hợp Qualcomm Snapdragon X35 (tham khảo, không ghép Build PC Desktop)',
 'Qualcomm Snapdragon X35 dành cho nền tảng ARM tích hợp. Không tương thích mainboard desktop.', 0, 0, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), status='active';

-- =====================================================================
-- 4. MAINBOARD (ASUS, GIGABYTE, MSI, ASROCK) — 20 MÃ
-- =====================================================================
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES
-- ASUS (5)
(@cat_mb, 'MB-ASUS-X870E-HERO', 'ASUS ROG Crosshair X870E Hero', 'asus-rog-crosshair-x870e-hero', 'ASUS', 'Đài Loan', 36, 16990000, NULL, 8,
 'Socket AM5 | Chipset X870E | RAM DDR5 | Chuẩn ATX cao cấp',
 'Bo mạch chủ flagship ASUS ROG Crosshair X870E Hero hỗ trợ CPU AMD Ryzen Socket AM5, RAM DDR5, chuẩn ATX với dàn VRM khủng và PCIe 5.0.', 1, 1, 'active'),
(@cat_mb, 'MB-ASUS-Z890-HERO', 'ASUS ROG Maximus Z890 Hero', 'asus-rog-maximus-z890-hero', 'ASUS', 'Đài Loan', 36, 16500000, NULL, 8,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn ATX cao cấp',
 'Bo mạch chủ đầu bảng ASUS ROG Maximus Z890 Hero dành cho Intel Core Ultra Socket LGA 1851, hỗ trợ DDR5 và kết nối Thunderbolt/WiFi 7.', 1, 1, 'active'),
(@cat_mb, 'MB-ASUS-Z890-TUF', 'ASUS TUF Gaming Z890-Plus WiFi DDR5', 'asus-tuf-gaming-z890-plus-wifi-ddr5', 'ASUS', 'Đài Loan', 36, 6890000, NULL, 15,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn ATX',
 'ASUS TUF Gaming Z890-Plus WiFi DDR5 chuẩn ATX bền bỉ chuẩn quân đội cho Intel Core Ultra LGA 1851.', 1, 1, 'active'),
(@cat_mb, 'MB-ASUS-B850-TUF', 'ASUS TUF Gaming B850-Plus WiFi', 'asus-tuf-gaming-b850-plus-wifi', 'ASUS', 'Đài Loan', 36, 5490000, NULL, 16,
 'Socket AM5 | Chipset B850 | RAM DDR5 | Chuẩn ATX',
 'ASUS TUF Gaming B850-Plus WiFi tối ưu P/P cho AMD Ryzen Socket AM5 DDR5 chuẩn ATX.', 1, 1, 'active'),
(@cat_mb, 'MB-ASUS-Z890-PRIME', 'ASUS Prime Z890-P DDR5', 'asus-prime-z890-p-ddr5', 'ASUS', 'Đài Loan', 36, 5585000, NULL, 18,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn ATX',
 'ASUS Prime Z890-P DDR5 là lựa chọn tối ưu chi phí cho cấu hình Intel Core Ultra Socket LGA 1851.', 0, 1, 'active'),

-- Gigabyte (5)
(@cat_mb, 'MB-GB-X870E-MASTER', 'Gigabyte X870E AORUS Master', 'gigabyte-x870e-aorus-master', 'Gigabyte', 'Đài Loan', 36, 13990000, NULL, 10,
 'Socket AM5 | Chipset X870E | RAM DDR5 | Chuẩn ATX',
 'Gigabyte X870E AORUS Master hiệu năng cao cấp cho AMD Ryzen 9000 Socket AM5, tản nhiệt VRM tối ưu và nhiều khe M.2 NVMe.', 1, 1, 'active'),
(@cat_mb, 'MB-GB-X870E-AERO-X3D', 'Gigabyte X870E Aero X3D Wood', 'gigabyte-x870e-aero-x3d-wood', 'Gigabyte', 'Đài Loan', 36, 11500000, NULL, 9,
 'Socket AM5 | Chipset X870E | RAM DDR5 | Chuẩn ATX thiết kế sáng tạo',
 'Gigabyte X870E Aero X3D Wood thiết kế độc đáo cho Creator & chip Ryzen X3D Socket AM5 DDR5.', 0, 1, 'active'),
(@cat_mb, 'MB-GB-Z890-EAGLE', 'Gigabyte Z890 Eagle WiFi 7', 'gigabyte-z890-eagle-wifi-7', 'Gigabyte', 'Đài Loan', 36, 6990000, NULL, 14,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn ATX | WiFi 7',
 'Gigabyte Z890 Eagle WiFi 7 trang bị mạng WiFi 7, PCIe 5.0 cho Intel Core Ultra Socket LGA 1851.', 1, 1, 'active'),
(@cat_mb, 'MB-GB-Z890-UD', 'Gigabyte Z890 UD', 'gigabyte-z890-ud', 'Gigabyte', 'Đài Loan', 36, 5340000, NULL, 18,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn ATX',
 'Gigabyte Z890 UD dòng Ultra Durable ổn định, giá tốt nhất phân khúc Z890 LGA 1851 DDR5.', 0, 1, 'active'),
(@cat_mb, 'MB-GB-B650M-ELITE', 'Gigabyte B650M AORUS Elite AX', 'gigabyte-b650m-aorus-elite-ax', 'Gigabyte', 'Đài Loan', 36, 4690000, NULL, 20,
 'Socket AM5 | Chipset B650 | RAM DDR5 | Chuẩn mATX',
 'Gigabyte B650M AORUS Elite AX chuẩn mATX nhỏ gọn, dàn VRM khỏe chạy mượt Ryzen 7 / Ryzen 9 AM5.', 1, 0, 'active'),

-- MSI (5)
(@cat_mb, 'MB-MSI-Z890-ACE', 'MSI MEG Z890 ACE', 'msi-meg-z890-ace', 'MSI', 'Đài Loan', 36, 17590000, NULL, 6,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn E-ATX/ATX cao cấp',
 'MSI MEG Z890 ACE siêu phẩm dành cho ép xung và workstation Intel Core Ultra Socket LGA 1851 DDR5.', 1, 1, 'active'),
(@cat_mb, 'MB-MSI-X870-TOMAHAWK', 'MSI MAG X870 Tomahawk WiFi', 'msi-mag-x870-tomahawk-wifi', 'MSI', 'Đài Loan', 36, 7990000, NULL, 14,
 'Socket AM5 | Chipset X870 | RAM DDR5 | Chuẩn ATX',
 'MSI MAG X870 Tomahawk WiFi trang bị USB4 40Gbps, WiFi 7 và khe M.2 PCIe 5.0 cho AMD AM5.', 1, 1, 'active'),
(@cat_mb, 'MB-MSI-B850-TOMAHAWK', 'MSI MAG B850 Tomahawk MAX WiFi II', 'msi-mag-b850-tomahawk-max-wifi-ii', 'MSI', 'Đài Loan', 36, 5990000, NULL, 16,
 'Socket AM5 | Chipset B850 | RAM DDR5 | Chuẩn ATX',
 'MSI MAG B850 Tomahawk MAX WiFi II thế hệ mới cân bằng hiệu năng và kết nối cho dàn máy AM5 DDR5.', 1, 1, 'active'),
(@cat_mb, 'MB-MSI-Z890-GAMING', 'MSI Z890 Gaming Plus WiFi', 'msi-z890-gaming-plus-wifi', 'MSI', 'Đài Loan', 36, 7210000, NULL, 14,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn ATX',
 'MSI Z890 Gaming Plus WiFi tối ưu cho game thủ sử dụng CPU Intel Core Ultra LGA 1851 DDR5.', 0, 1, 'active'),
(@cat_mb, 'MB-MSI-B760M-PZ', 'MSI B760M Project Zero', 'msi-b760m-project-zero', 'MSI', 'Đài Loan', 36, 4590000, NULL, 15,
 'Socket LGA 1700 | Chipset B760 | RAM DDR5 | Chuẩn mATX giấu dây',
 'MSI B760M Project Zero thiết kế đầu cắm mặt sau độc đáo, hỗ trợ Intel Gen 12/13/14 Socket LGA 1700 và RAM DDR5.', 0, 0, 'active'),

-- ASRock (5)
(@cat_mb, 'MB-ASR-X870E-TAICHI', 'ASRock X870E Taichi', 'asrock-x870e-taichi', 'ASRock', 'Đài Loan', 36, 11990000, NULL, 9,
 'Socket AM5 | Chipset X870E | RAM DDR5 | Chuẩn E-ATX/ATX',
 'ASRock X870E Taichi sở hữu VRM 24+2+1 phase cao cấp, chuẩn E-ATX/ATX cho AMD Ryzen 9 AM5.', 1, 1, 'active'),
(@cat_mb, 'MB-ASR-Z890-TAICHI', 'ASRock Z890 Taichi', 'asrock-z890-taichi', 'ASRock', 'Đài Loan', 36, 11490000, NULL, 9,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn E-ATX/ATX',
 'ASRock Z890 Taichi bo mạch chủ cao cấp chuẩn E-ATX/ATX dành cho Intel Core Ultra LGA 1851.', 0, 1, 'active'),
(@cat_mb, 'MB-ASR-Z890-PRORS', 'ASRock Z890 Pro RS WiFi White', 'asrock-z890-pro-rs-wifi-white', 'ASRock', 'Đài Loan', 36, 6290000, NULL, 14,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn ATX tông Trắng',
 'ASRock Z890 Pro RS WiFi White thiết kế trắng tinh tế, hỗ trợ trọn vẹn CPU Intel Core Ultra LGA 1851 DDR5.', 0, 1, 'active'),
(@cat_mb, 'MB-ASR-B850-STEEL', 'ASRock B850 Steel Legend WiFi', 'asrock-b850-steel-legend-wifi', 'ASRock', 'Đài Loan', 36, 5290000, NULL, 16,
 'Socket AM5 | Chipset B850 | RAM DDR5 | Chuẩn ATX',
 'ASRock B850 Steel Legend WiFi bền bỉ, đẹp mắt, tối ưu cho cấu hình AMD AM5 DDR5.', 0, 1, 'active'),
(@cat_mb, 'MB-ASR-B850I-LIGHT', 'ASRock B850I Lightning WiFi', 'asrock-b850i-lightning-wifi', 'ASRock', 'Đài Loan', 36, 5190000, NULL, 12,
 'Socket AM5 | Chipset B850 | RAM DDR5 | Chuẩn Mini-ITX siêu gọn',
 'ASRock B850I Lightning WiFi chuẩn Mini-ITX nhỏ gọn cho các bộ PC SFF dùng CPU AMD AM5 DDR5.', 0, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- =====================================================================
-- 5. ĐỒNG BỘ ẢNH ĐẠI DIỆN BỀN VỮNG (CHỈ THÊM NẾU SẢN PHẨM CHƯA CÓ ẢNH)
-- =====================================================================
INSERT INTO product_images (product_id, image_url, alt_text, is_primary, sort_order)
SELECT p.product_id,
       CASE
         WHEN p.brand = 'AMD' THEN 'assets/images/products/cpu-amd.jpg'
         WHEN p.brand IN ('Intel', 'Apple', 'Qualcomm') THEN 'assets/images/products/cpu-intel.jpg'
         WHEN p.sku IN ('MB-GB-B650M-ELITE', 'MB-MSI-B760M-PZ', 'MB-ASR-B850I-LIGHT') THEN 'assets/images/products/mb-matx.jpg'
         ELSE 'assets/images/products/mb-atx.jpg'
       END,
       p.name, 1, 0
FROM products p
WHERE p.sku IN (
  'CPU-AMD-9950X3D','CPU-AMD-9950X','CPU-AMD-9900X','CPU-AMD-9700X','CPU-AMD-7700',
  'CPU-INT-U9-285K','CPU-INT-U7-270KP','CPU-INT-U7-265K','CPU-INT-U5-250KP','CPU-INT-U5-245KF',
  'SOC-APL-M5-ULTRA','SOC-APL-M6','SOC-APL-M5-PRO','SOC-APL-M5','SOC-APL-M4',
  'SOC-QC-8ELITE-G5','SOC-QC-8ELITE','SOC-QC-XELITE-80','SOC-QC-X-26','SOC-QC-X35',
  'MB-ASUS-X870E-HERO','MB-ASUS-Z890-HERO','MB-ASUS-Z890-TUF','MB-ASUS-B850-TUF','MB-ASUS-Z890-PRIME',
  'MB-GB-X870E-MASTER','MB-GB-X870E-AERO-X3D','MB-GB-Z890-EAGLE','MB-GB-Z890-UD','MB-GB-B650M-ELITE',
  'MB-MSI-Z890-ACE','MB-MSI-X870-TOMAHAWK','MB-MSI-B850-TOMAHAWK','MB-MSI-Z890-GAMING','MB-MSI-B760M-PZ',
  'MB-ASR-X870E-TAICHI','MB-ASR-Z890-TAICHI','MB-ASR-Z890-PRORS','MB-ASR-B850-STEEL','MB-ASR-B850I-LIGHT'
)
AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id = p.product_id);

-- =====================================================================
-- 6. ĐỒNG BỘ THÔNG SỐ KỸ THUẬT CHUẨN HÓA (PRODUCT_SPECS) KHÔNG TRÙNG LẶP
-- =====================================================================
INSERT INTO product_specs (product_id, spec_key, spec_value)
SELECT p.product_id, s.spec_key, s.spec_value
FROM products p
INNER JOIN (
  -- AMD Desktop CPUs (AM5 / DDR5)
  SELECT 'CPU-AMD-9950X3D' AS sku, 'SOCKET' AS spec_key, 'AM5' AS spec_value UNION ALL
  SELECT 'CPU-AMD-9950X3D', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-AMD-9950X3D', 'TDP', '170' UNION ALL
  SELECT 'CPU-AMD-9950X3D', 'RECOMMENDED_PSU', '750' UNION ALL
  SELECT 'CPU-AMD-9950X3D', 'CORES_THREADS', '16C/32T' UNION ALL
  SELECT 'CPU-AMD-9950X3D', 'BOOST_CLOCK', '5.7GHZ' UNION ALL
  SELECT 'CPU-AMD-9950X3D', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-AMD-9950X3D', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CPU-AMD-9950X', 'SOCKET', 'AM5' UNION ALL
  SELECT 'CPU-AMD-9950X', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-AMD-9950X', 'TDP', '170' UNION ALL
  SELECT 'CPU-AMD-9950X', 'RECOMMENDED_PSU', '750' UNION ALL
  SELECT 'CPU-AMD-9950X', 'CORES_THREADS', '16C/32T' UNION ALL
  SELECT 'CPU-AMD-9950X', 'BOOST_CLOCK', '5.7GHZ' UNION ALL
  SELECT 'CPU-AMD-9950X', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-AMD-9950X', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CPU-AMD-9900X', 'SOCKET', 'AM5' UNION ALL
  SELECT 'CPU-AMD-9900X', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-AMD-9900X', 'TDP', '120' UNION ALL
  SELECT 'CPU-AMD-9900X', 'RECOMMENDED_PSU', '650' UNION ALL
  SELECT 'CPU-AMD-9900X', 'CORES_THREADS', '12C/24T' UNION ALL
  SELECT 'CPU-AMD-9900X', 'BOOST_CLOCK', '5.6GHZ' UNION ALL
  SELECT 'CPU-AMD-9900X', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-AMD-9900X', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CPU-AMD-9700X', 'SOCKET', 'AM5' UNION ALL
  SELECT 'CPU-AMD-9700X', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-AMD-9700X', 'TDP', '65' UNION ALL
  SELECT 'CPU-AMD-9700X', 'RECOMMENDED_PSU', '550' UNION ALL
  SELECT 'CPU-AMD-9700X', 'CORES_THREADS', '8C/16T' UNION ALL
  SELECT 'CPU-AMD-9700X', 'BOOST_CLOCK', '5.5GHZ' UNION ALL
  SELECT 'CPU-AMD-9700X', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-AMD-9700X', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CPU-AMD-7700', 'SOCKET', 'AM5' UNION ALL
  SELECT 'CPU-AMD-7700', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-AMD-7700', 'TDP', '65' UNION ALL
  SELECT 'CPU-AMD-7700', 'RECOMMENDED_PSU', '550' UNION ALL
  SELECT 'CPU-AMD-7700', 'CORES_THREADS', '8C/16T' UNION ALL
  SELECT 'CPU-AMD-7700', 'BOOST_CLOCK', '5.3GHZ' UNION ALL
  SELECT 'CPU-AMD-7700', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-AMD-7700', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  -- Intel Desktop CPUs (LGA1851 / DDR5)
  SELECT 'CPU-INT-U9-285K', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'CPU-INT-U9-285K', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-INT-U9-285K', 'TDP', '125' UNION ALL
  SELECT 'CPU-INT-U9-285K', 'RECOMMENDED_PSU', '750' UNION ALL
  SELECT 'CPU-INT-U9-285K', 'CORES_THREADS', '24C/24T' UNION ALL
  SELECT 'CPU-INT-U9-285K', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-INT-U9-285K', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CPU-INT-U7-270KP', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'CPU-INT-U7-270KP', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-INT-U7-270KP', 'TDP', '125' UNION ALL
  SELECT 'CPU-INT-U7-270KP', 'RECOMMENDED_PSU', '650' UNION ALL
  SELECT 'CPU-INT-U7-270KP', 'CORES_THREADS', '24C/24T' UNION ALL
  SELECT 'CPU-INT-U7-270KP', 'BOOST_CLOCK', '5.5GHZ' UNION ALL
  SELECT 'CPU-INT-U7-270KP', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-INT-U7-270KP', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CPU-INT-U7-265K', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'CPU-INT-U7-265K', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-INT-U7-265K', 'TDP', '125' UNION ALL
  SELECT 'CPU-INT-U7-265K', 'RECOMMENDED_PSU', '650' UNION ALL
  SELECT 'CPU-INT-U7-265K', 'CORES_THREADS', '20C/20T' UNION ALL
  SELECT 'CPU-INT-U7-265K', 'BOOST_CLOCK', '5.5GHZ' UNION ALL
  SELECT 'CPU-INT-U7-265K', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-INT-U7-265K', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CPU-INT-U5-250KP', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'CPU-INT-U5-250KP', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-INT-U5-250KP', 'TDP', '125' UNION ALL
  SELECT 'CPU-INT-U5-250KP', 'RECOMMENDED_PSU', '550' UNION ALL
  SELECT 'CPU-INT-U5-250KP', 'CORES_THREADS', '18C/18T' UNION ALL
  SELECT 'CPU-INT-U5-250KP', 'BOOST_CLOCK', '5.3GHZ' UNION ALL
  SELECT 'CPU-INT-U5-250KP', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-INT-U5-250KP', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CPU-INT-U5-245KF', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'CPU-INT-U5-245KF', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-INT-U5-245KF', 'TDP', '125' UNION ALL
  SELECT 'CPU-INT-U5-245KF', 'RECOMMENDED_PSU', '550' UNION ALL
  SELECT 'CPU-INT-U5-245KF', 'CORES_THREADS', '14C/14T' UNION ALL
  SELECT 'CPU-INT-U5-245KF', 'BOOST_CLOCK', '5.2GHZ' UNION ALL
  SELECT 'CPU-INT-U5-245KF', 'IGPU', 'NO' UNION ALL
  SELECT 'CPU-INT-U5-245KF', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  -- Apple & Qualcomm Reference SoCs (Excluded from Desktop /build-pc)
  SELECT 'SOC-APL-M5-ULTRA', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-APL-M5-ULTRA', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-APL-M5-ULTRA', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-APL-M6', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-APL-M6', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-APL-M6', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-APL-M5-PRO', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-APL-M5-PRO', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-APL-M5-PRO', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-APL-M5', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-APL-M5', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-APL-M5', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-APL-M4', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-APL-M4', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-APL-M4', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-QC-8ELITE-G5', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-QC-8ELITE-G5', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-QC-8ELITE-G5', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-QC-8ELITE', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-QC-8ELITE', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-QC-8ELITE', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-QC-XELITE-80', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-QC-XELITE-80', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-QC-XELITE-80', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-QC-X-26', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-QC-X-26', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-QC-X-26', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-QC-X35', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-QC-X35', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-QC-X35', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  -- ASUS Mainboards
  SELECT 'MB-ASUS-X870E-HERO', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-ASUS-X870E-HERO', 'CHIPSET', 'X870E' UNION ALL
  SELECT 'MB-ASUS-X870E-HERO', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASUS-X870E-HERO', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASUS-X870E-HERO', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASUS-X870E-HERO', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASUS-X870E-HERO', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-ASUS-Z890-HERO', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-ASUS-Z890-HERO', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-ASUS-Z890-HERO', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASUS-Z890-HERO', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASUS-Z890-HERO', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASUS-Z890-HERO', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASUS-Z890-HERO', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-ASUS-Z890-TUF', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-ASUS-Z890-TUF', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-ASUS-Z890-TUF', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASUS-Z890-TUF', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASUS-Z890-TUF', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASUS-Z890-TUF', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASUS-Z890-TUF', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-ASUS-B850-TUF', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-ASUS-B850-TUF', 'CHIPSET', 'B850' UNION ALL
  SELECT 'MB-ASUS-B850-TUF', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASUS-B850-TUF', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASUS-B850-TUF', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASUS-B850-TUF', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASUS-B850-TUF', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-ASUS-Z890-PRIME', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-ASUS-Z890-PRIME', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-ASUS-Z890-PRIME', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASUS-Z890-PRIME', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASUS-Z890-PRIME', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASUS-Z890-PRIME', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASUS-Z890-PRIME', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  -- Gigabyte Mainboards
  SELECT 'MB-GB-X870E-MASTER', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-GB-X870E-MASTER', 'CHIPSET', 'X870E' UNION ALL
  SELECT 'MB-GB-X870E-MASTER', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-GB-X870E-MASTER', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-GB-X870E-MASTER', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-GB-X870E-MASTER', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-GB-X870E-MASTER', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-GB-X870E-AERO-X3D', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-GB-X870E-AERO-X3D', 'CHIPSET', 'X870E' UNION ALL
  SELECT 'MB-GB-X870E-AERO-X3D', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-GB-X870E-AERO-X3D', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-GB-X870E-AERO-X3D', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-GB-X870E-AERO-X3D', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-GB-X870E-AERO-X3D', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-GB-Z890-EAGLE', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-GB-Z890-EAGLE', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-GB-Z890-EAGLE', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-GB-Z890-EAGLE', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-GB-Z890-EAGLE', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-GB-Z890-EAGLE', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-GB-Z890-EAGLE', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-GB-Z890-UD', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-GB-Z890-UD', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-GB-Z890-UD', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-GB-Z890-UD', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-GB-Z890-UD', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-GB-Z890-UD', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-GB-Z890-UD', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-GB-B650M-ELITE', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-GB-B650M-ELITE', 'CHIPSET', 'B650' UNION ALL
  SELECT 'MB-GB-B650M-ELITE', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-GB-B650M-ELITE', 'FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'MB-GB-B650M-ELITE', 'FORM_FACTOR_TIER', '2' UNION ALL
  SELECT 'MB-GB-B650M-ELITE', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-GB-B650M-ELITE', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  -- MSI Mainboards
  SELECT 'MB-MSI-Z890-ACE', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-MSI-Z890-ACE', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-MSI-Z890-ACE', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-MSI-Z890-ACE', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-MSI-Z890-ACE', 'FORM_FACTOR_NOTE', 'E-ATX/ATX' UNION ALL
  SELECT 'MB-MSI-Z890-ACE', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-MSI-Z890-ACE', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-MSI-Z890-ACE', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-MSI-X870-TOMAHAWK', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-MSI-X870-TOMAHAWK', 'CHIPSET', 'X870' UNION ALL
  SELECT 'MB-MSI-X870-TOMAHAWK', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-MSI-X870-TOMAHAWK', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-MSI-X870-TOMAHAWK', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-MSI-X870-TOMAHAWK', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-MSI-X870-TOMAHAWK', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-MSI-B850-TOMAHAWK', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-MSI-B850-TOMAHAWK', 'CHIPSET', 'B850' UNION ALL
  SELECT 'MB-MSI-B850-TOMAHAWK', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-MSI-B850-TOMAHAWK', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-MSI-B850-TOMAHAWK', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-MSI-B850-TOMAHAWK', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-MSI-B850-TOMAHAWK', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-MSI-Z890-GAMING', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-MSI-Z890-GAMING', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-MSI-Z890-GAMING', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-MSI-Z890-GAMING', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-MSI-Z890-GAMING', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-MSI-Z890-GAMING', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-MSI-Z890-GAMING', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-MSI-B760M-PZ', 'SOCKET', 'LGA1700' UNION ALL
  SELECT 'MB-MSI-B760M-PZ', 'CHIPSET', 'B760' UNION ALL
  SELECT 'MB-MSI-B760M-PZ', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-MSI-B760M-PZ', 'FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'MB-MSI-B760M-PZ', 'FORM_FACTOR_TIER', '2' UNION ALL
  SELECT 'MB-MSI-B760M-PZ', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-MSI-B760M-PZ', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  -- ASRock Mainboards
  SELECT 'MB-ASR-X870E-TAICHI', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-ASR-X870E-TAICHI', 'CHIPSET', 'X870E' UNION ALL
  SELECT 'MB-ASR-X870E-TAICHI', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASR-X870E-TAICHI', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASR-X870E-TAICHI', 'FORM_FACTOR_NOTE', 'E-ATX/ATX' UNION ALL
  SELECT 'MB-ASR-X870E-TAICHI', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASR-X870E-TAICHI', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASR-X870E-TAICHI', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-ASR-Z890-TAICHI', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-ASR-Z890-TAICHI', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-ASR-Z890-TAICHI', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASR-Z890-TAICHI', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASR-Z890-TAICHI', 'FORM_FACTOR_NOTE', 'E-ATX/ATX' UNION ALL
  SELECT 'MB-ASR-Z890-TAICHI', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASR-Z890-TAICHI', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASR-Z890-TAICHI', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-ASR-Z890-PRORS', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-ASR-Z890-PRORS', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-ASR-Z890-PRORS', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASR-Z890-PRORS', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASR-Z890-PRORS', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASR-Z890-PRORS', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASR-Z890-PRORS', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-ASR-B850-STEEL', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-ASR-B850-STEEL', 'CHIPSET', 'B850' UNION ALL
  SELECT 'MB-ASR-B850-STEEL', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASR-B850-STEEL', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASR-B850-STEEL', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASR-B850-STEEL', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASR-B850-STEEL', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-ASR-B850I-LIGHT', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-ASR-B850I-LIGHT', 'CHIPSET', 'B850' UNION ALL
  SELECT 'MB-ASR-B850I-LIGHT', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASR-B850I-LIGHT', 'FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'MB-ASR-B850I-LIGHT', 'FORM_FACTOR_TIER', '1' UNION ALL
  SELECT 'MB-ASR-B850I-LIGHT', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASR-B850I-LIGHT', 'STORAGE_INTERFACE', 'SATA'
) s ON p.sku = s.sku
ON DUPLICATE KEY UPDATE spec_value = VALUES(spec_value);

SET FOREIGN_KEY_CHECKS = 1;
