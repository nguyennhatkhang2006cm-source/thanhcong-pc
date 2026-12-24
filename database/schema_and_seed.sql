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
    parent_id INT UNSIGNED NULL,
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
    INDEX idx_categories_parent (parent_id),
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
-- =====================================================================
-- SEED BỔ SUNG SẢN PHẨM CHO 8 DANH MỤC CÒN LẠI (CẬP NHẬT 2026)
-- Tham khảo giá thị trường Việt Nam & thông số kỹ thuật chuẩn NSX (12/2026)
-- Tương thích MySQL 8.0+ / MariaDB 10.6+ / TiDB Cloud
-- Bao gồm 80 sản phẩm (10 sản phẩm/danh mục) cho:
--   1. RAM (DDR5 & DDR4)
--   2. VGA (RTX 40/50 Series & RX 7000/9000 Series)
--   3. SSD/HDD (NVMe PCIe Gen4/Gen5 & SATA III)
--   4. PSU (650W - 1000W ATX 3.0 / ATX 3.1)
--   5. Case (ITX, mATX, ATX, E-ATX với thông số dài VGA & chiều cao tản)
--   6. Tản nhiệt (Air & AIO Liquid 240/360 hỗ trợ AM5, LGA 1851, LGA 1700, AM4)
--   7. Màn hình (Loại trừ khỏi thuật toán bắt buộc của /build-pc)
--   8. Bàn phím/Chuột & Phụ kiện (Loại trừ khỏi thuật toán bắt buộc của /build-pc)
-- An toàn chạy lại nhiều lần nhờ ON DUPLICATE KEY UPDATE & kiểm tra NOT EXISTS.
-- =====================================================================
SET NAMES utf8mb4;
SET time_zone = '+07:00';
SET FOREIGN_KEY_CHECKS = 0;

-- 1. Đảm bảo đủ 8 danh mục tồn tại (giữ nguyên category_id nếu đã có)
INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'RAM (Bộ nhớ trong)', 'ram', 'RAM', 'RAM DDR4, DDR5 XMP/EXPO dung lượng từ 16GB đến 64GB', 'ram', 'assets/images/products/ram-ddr5.jpg', 3, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'RAM' OR slug = 'ram');

INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'VGA (Card màn hình)', 'vga', 'VGA', 'Card đồ họa NVIDIA GeForce RTX 40/50 & AMD Radeon RX', 'gpu', 'assets/images/products/vga-triple.jpg', 4, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'VGA' OR slug = 'vga');

INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'SSD/HDD (Ổ cứng)', 'ssd-hdd', 'STORAGE', 'Ổ cứng SSD NVMe PCIe Gen4/Gen5 & SATA III, HDD lưu trữ', 'storage', 'assets/images/products/ssd-nvme.jpg', 5, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'STORAGE' OR slug = 'ssd-hdd');

INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'PSU (Nguồn máy tính)', 'psu', 'PSU', 'Nguồn máy tính công suất thực chuẩn 80 Plus ATX 3.0 / 3.1', 'psu', 'assets/images/products/psu-modular.jpg', 6, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'PSU' OR slug = 'psu');

INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'Case (Vỏ máy tính)', 'case', 'CASE', 'Vỏ case Mini-ITX, mATX, ATX, E-ATX tản khí tốt & thoáng mát', 'case', 'assets/images/products/case-atx.jpg', 7, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'CASE' OR slug = 'case');

INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'Tản nhiệt', 'tan-nhiet', 'COOLER', 'Tản nhiệt khí tháp đôi & Tản nhiệt nước AIO 240/360mm', 'cooler', 'assets/images/products/cooler-aio-rgb.jpg', 8, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'COOLER' OR slug = 'tan-nhiet');

INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'Màn hình', 'man-hinh', 'MONITOR', 'Màn hình Gaming 180Hz-200Hz & đồ họa IPS chuẩn màu', 'monitor', 'assets/images/products/monitor-gaming.jpg', 9, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'MONITOR' OR slug = 'man-hinh');

INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'Bàn phím/Chuột & Phụ kiện', 'ban-phim-chuot-phu-kien', 'ACCESSORY', 'Bàn phím cơ, chuột gaming, tai nghe & phụ kiện chính hãng', 'keyboard', 'assets/images/products/keyboard-mech.jpg', 10, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'ACCESSORY' OR slug = 'ban-phim-chuot-phu-kien');

SET @cat_ram     := (SELECT category_id FROM categories WHERE code = 'RAM' ORDER BY category_id ASC LIMIT 1);
SET @cat_vga     := (SELECT category_id FROM categories WHERE code = 'VGA' ORDER BY category_id ASC LIMIT 1);
SET @cat_storage := (SELECT category_id FROM categories WHERE code = 'STORAGE' ORDER BY category_id ASC LIMIT 1);
SET @cat_psu     := (SELECT category_id FROM categories WHERE code = 'PSU' ORDER BY category_id ASC LIMIT 1);
SET @cat_case    := (SELECT category_id FROM categories WHERE code = 'CASE' ORDER BY category_id ASC LIMIT 1);
SET @cat_cooler  := (SELECT category_id FROM categories WHERE code = 'COOLER' ORDER BY category_id ASC LIMIT 1);
SET @cat_monitor := (SELECT category_id FROM categories WHERE code = 'MONITOR' ORDER BY category_id ASC LIMIT 1);
SET @cat_acc     := (SELECT category_id FROM categories WHERE code = 'ACCESSORY' ORDER BY category_id ASC LIMIT 1);

-- =====================================================================
-- 2. NHÓM 1: RAM (10 SẢN PHẨM — DDR5 & DDR4)
-- =====================================================================
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, sold_count, short_description, description, is_featured, is_new, status) VALUES
(@cat_ram, 'RAM-KIN-FB5-16G56', 'Kingston Fury Beast DDR5 16GB (1x16GB) 5600MT/s', 'kingston-fury-beast-ddr5-16gb-5600', 'Kingston', 'Đài Loan', 36, 1590000, NULL, 25, 18,
 'DDR5 16GB (1x16GB), Bus 5600MT/s, hỗ trợ Intel XMP 3.0 & AMD EXPO',
 'Thanh RAM Kingston Fury Beast DDR5 16GB bus 5600MT/s thiết kế tản nhiệt nhôm gọn gàng, tương thích tối ưu cho các hệ thống AM5 và LGA 1851 phổ thông.', 0, 1, 'active'),
(@cat_ram, 'RAM-PAT-VE5-16G60', 'Patriot Viper Venom DDR5 16GB (1x16GB) 6000MT/s', 'patriot-viper-venom-ddr5-16gb-6000', 'Patriot', 'Đài Loan', 36, 1690000, NULL, 20, 14,
 'DDR5 16GB (1x16GB), Bus 6000MT/s, hỗ trợ XMP 3.0 & AMD EXPO',
 'RAM Patriot Viper Venom DDR5 tốc độ cao 6000MT/s với tản nhiệt nhôm dày giúp giữ hiệu năng ổn định khi chơi game và làm việc.', 0, 1, 'active'),
(@cat_ram, 'RAM-ADA-LAN-32G60', 'ADATA XPG Lancer Blade DDR5 32GB (2x16GB) 6000MT/s', 'adata-xpg-lancer-blade-ddr5-32gb-6000', 'ADATA', 'Đài Loan', 36, 2990000, 2790000, 22, 26,
 'DDR5 32GB (2x16GB), Bus 6000MT/s CL30, tản thấp gọn gàng, XMP 3.0 / EXPO',
 'Kit RAM ADATA XPG Lancer Blade DDR5 32GB (2x16GB) xung 6000MT/s độ trễ thấp CL30, chiều cao thấp dễ lắp cùng tản nhiệt khí tháp đôi.', 1, 1, 'active'),
(@cat_ram, 'RAM-KIN-FB5-32G60', 'Kingston Fury Beast RGB DDR5 32GB (2x16GB) 6000MT/s', 'kingston-fury-beast-rgb-ddr5-32gb-6000', 'Kingston', 'Đài Loan', 36, 3390000, NULL, 20, 24,
 'DDR5 32GB (2x16GB), Bus 6000MT/s CL30, LED RGB đồng bộ, XMP 3.0 / EXPO',
 'Kit RAM Kingston Fury Beast RGB DDR5 32GB dung lượng chuẩn mực cho gaming và đồ họa, hỗ trợ ép xung tự động Intel XMP 3.0 & AMD EXPO.', 1, 0, 'active'),
(@cat_ram, 'RAM-COR-VRGB5-32G60', 'Corsair Vengeance RGB DDR5 32GB (2x16GB) 6000MT/s', 'corsair-vengeance-rgb-ddr5-32gb-6000', 'Corsair', 'Đài Loan', 36, 3590000, 3390000, 18, 29,
 'DDR5 32GB (2x16GB), Bus 6000MT/s, LED iCUE RGB 10 vùng, XMP 3.0 / EXPO',
 'Corsair Vengeance RGB DDR5 32GB 6000MT/s mang lại băng thông vượt trội cùng hệ thống đèn RGB 10 vùng đồng bộ qua phần mềm Corsair iCUE.', 1, 1, 'active'),
(@cat_ram, 'RAM-GSK-TZ5N-32G60', 'G.Skill Trident Z5 Neo RGB DDR5 32GB (2x16GB) 6000MT/s CL30', 'gskill-trident-z5-neo-rgb-ddr5-32gb-6000', 'G.Skill', 'Đài Loan', 36, 3890000, NULL, 16, 21,
 'DDR5 32GB (2x16GB), Bus 6000MT/s CL30, tối ưu AMD EXPO & Intel XMP 3.0',
 'G.Skill Trident Z5 Neo RGB 32GB 6000MT/s CL30 được tinh chỉnh riêng cho nền tảng AMD Ryzen AM5 và Intel Core Ultra LGA 1851 hiệu năng cao.', 1, 1, 'active'),
(@cat_ram, 'RAM-COR-V5-64G60', 'Corsair Vengeance DDR5 64GB (2x32GB) 6000MT/s', 'corsair-vengeance-ddr5-64gb-6000', 'Corsair', 'Đài Loan', 36, 6490000, NULL, 10, 8,
 'DDR5 64GB (2x32GB), Bus 6000MT/s, tối ưu dựng phim, AI & máy trạm',
 'Kit RAM Corsair Vengeance DDR5 64GB (2x32GB) đáp ứng tác vụ render 4K, chạy máy ảo và mô hình AI nội bộ ổn định lâu dài.', 0, 1, 'active'),
(@cat_ram, 'RAM-GSK-TZ5R-64G64', 'G.Skill Trident Z5 RGB DDR5 64GB (2x32GB) 6400MT/s CL32', 'gskill-trident-z5-rgb-ddr5-64gb-6400', 'G.Skill', 'Đài Loan', 36, 7290000, NULL, 8, 6,
 'DDR5 64GB (2x32GB), Bus 6400MT/s CL32, XMP 3.0 cao cấp',
 'Bộ nhớ flagship G.Skill Trident Z5 RGB 64GB 6400MT/s kết hợp thiết kế hai tông màu nhôm phay xước sang trọng và độ ổn định cao.', 1, 1, 'active'),
(@cat_ram, 'RAM-KIN-FB4-16G32', 'Kingston Fury Beast DDR4 16GB (2x8GB) 3200MT/s', 'kingston-fury-beast-ddr4-16gb-3200', 'Kingston', 'Đài Loan', 36, 1090000, NULL, 30, 32,
 'DDR4 16GB (2x8GB), Bus 3200MT/s CL16, hỗ trợ Intel XMP 2.0',
 'Kit RAM DDR4 phổ biến dành cho hệ thống nâng cấp hoặc build PC tiết kiệm sử dụng mainboard hỗ trợ DDR4.', 0, 0, 'active'),
(@cat_ram, 'RAM-COR-LPX4-32G32', 'Corsair Vengeance LPX DDR4 32GB (2x16GB) 3200MT/s', 'corsair-vengeance-lpx-ddr4-32gb-3200', 'Corsair', 'Đài Loan', 36, 1950000, NULL, 20, 15,
 'DDR4 32GB (2x16GB), Bus 3200MT/s, tản nhiệt nhôm Low-Profile',
 'RAM Corsair Vengeance LPX DDR4 32GB nổi tiếng với chiều cao thấp dễ lắp đặt mọi loại tản nhiệt khí trên cấu hình DDR4.', 0, 0, 'active'),

-- =====================================================================
-- 3. NHÓM 2: VGA (10 SẢN PHẨM — RTX 4060 ĐẾN RTX 5080 & RX 7800 XT / 9070 XT)
-- =====================================================================
(@cat_vga, 'VGA-MSI-V2X-4060', 'MSI GeForce RTX 4060 Ventus 2X Black OC 8GB', 'msi-rtx-4060-ventus-2x-black-oc-8gb', 'MSI', 'Trung Quốc', 36, 7690000, 7490000, 20, 31,
 '8GB GDDR6, dài 199mm, nguồn khuyến nghị 550W, 1x 8-pin PCIe',
 'Card màn hình MSI RTX 4060 Ventus 2X nhỏ gọn dài chỉ 199mm, kiến trúc Ada Lovelace hỗ trợ DLSS 3 tiết kiệm điện cho PC gaming Full HD.', 1, 0, 'active'),
(@cat_vga, 'VGA-ASU-DUAL-4060', 'ASUS Dual GeForce RTX 4060 OC 8GB GDDR6', 'asus-dual-rtx-4060-oc-8gb', 'ASUS', 'Trung Quốc', 36, 7990000, NULL, 18, 28,
 '8GB GDDR6, dài 227mm, nguồn khuyến nghị 550W, 2 quạt Axial-tech',
 'ASUS Dual RTX 4060 OC sử dụng thiết kế 2 quạt Axial-tech tản nhiệt êm ái, chiều dài 227mm lắp gọn gàng vào cả vỏ case Mini-ITX và mATX.', 1, 0, 'active'),
(@cat_vga, 'VGA-GB-WF3-5060', 'Gigabyte GeForce RTX 5060 Windforce OC 8GB GDDR7', 'gigabyte-rtx-5060-windforce-oc-8gb', 'Gigabyte', 'Trung Quốc', 36, 9290000, NULL, 16, 19,
 '8GB GDDR7, PCIe 5.0, dài 199mm, nguồn khuyến nghị 550W, DLSS 4',
 'Card đồ họa thế hệ mới Gigabyte RTX 5060 Windforce OC sử dụng bộ nhớ GDDR7 tốc độ cao, kiến trúc Blackwell hỗ trợ DLSS 4 Multi Frame Generation.', 1, 1, 'active'),
(@cat_vga, 'VGA-ASU-DUAL-4060TI', 'ASUS Dual GeForce RTX 4060 Ti OC 8GB GDDR6', 'asus-dual-rtx-4060-ti-oc-8gb', 'ASUS', 'Trung Quốc', 36, 11290000, NULL, 14, 16,
 '8GB GDDR6, dài 227mm, nguồn khuyến nghị 650W, 1x 8-pin PCIe',
 'ASUS Dual RTX 4060 Ti OC đáp ứng mượt mà game eSports FPS cao và các tựa game AAA ở độ phân giải 1080p - 1440p.', 0, 0, 'active'),
(@cat_vga, 'VGA-SAP-PULSE-7800XT', 'Sapphire Pulse AMD Radeon RX 7800 XT 16GB GDDR6', 'sapphire-pulse-rx-7800-xt-16gb', 'Sapphire', 'Trung Quốc', 36, 13490000, 12990000, 10, 12,
 '16GB GDDR6 256-bit, dài 280mm, nguồn khuyến nghị 700W, 2x 8-pin',
 'Sapphire Pulse RX 7800 XT sở hữu 16GB VRAM rộng rãi cho game 2K thiết lập Ultra và xử lý đồ họa 3D nặng.', 0, 0, 'active'),
(@cat_vga, 'VGA-GB-WF3-4070S', 'Gigabyte GeForce RTX 4070 SUPER Windforce OC 12GB', 'gigabyte-rtx-4070-super-windforce-oc-12gb', 'Gigabyte', 'Trung Quốc', 36, 16490000, NULL, 12, 22,
 '12GB GDDR6X, dài 261mm, nguồn khuyến nghị 700W, đầu nguồn 12V-2x6',
 'Gigabyte RTX 4070 SUPER Windforce OC trang bị hệ thống 3 quạt làm mát mạnh mẽ trong chiều dài gọn 261mm, chiến mượt game 2K & dựng phim.', 1, 0, 'active'),
(@cat_vga, 'VGA-ASU-PRIME-5070', 'ASUS Prime GeForce RTX 5070 OC 12GB GDDR7', 'asus-prime-rtx-5070-oc-12gb', 'ASUS', 'Trung Quốc', 36, 17990000, NULL, 12, 17,
 '12GB GDDR7, PCIe 5.0, dài 304mm, nguồn khuyến nghị 750W, 12V-2x6',
 'ASUS Prime RTX 5070 OC chuẩn thiết kế SFF-Ready dài 304mm, 3 quạt Axial-tech, sức mạnh DLSS 4 vượt trội ở độ phân giải 1440p.', 1, 1, 'active'),
(@cat_vga, 'VGA-ASR-SL-9070XT', 'ASRock Steel Legend AMD Radeon RX 9070 XT 16GB', 'asrock-steel-legend-rx-9070-xt-16gb', 'ASRock', 'Trung Quốc', 36, 19490000, NULL, 10, 11,
 '16GB GDDR6, PCIe 5.0, dài 298mm, nguồn khuyến nghị 800W, 2x 8-pin',
 'ASRock Steel Legend RX 9070 XT kiến trúc RDNA 4 đột phá hiệu năng Ray Tracing và FSR 4, trang bị 16GB VRAM cùng 3 quạt trắng bạc bắt mắt.', 1, 1, 'active'),
(@cat_vga, 'VGA-MSI-GAM-5070TI', 'MSI GeForce RTX 5070 Ti Gaming Trio OC 16GB GDDR7', 'msi-rtx-5070-ti-gaming-trio-oc-16gb', 'MSI', 'Trung Quốc', 36, 24990000, NULL, 8, 9,
 '16GB GDDR7, PCIe 5.0, dài 338mm, nguồn khuyến nghị 750W, 12V-2x6',
 'MSI RTX 5070 Ti Gaming Trio OC tản nhiệt TRI FROZR 4 siêu mát, bộ nhớ 16GB GDDR7 lý tưởng cho gaming 4K, AI & sáng tạo nội dung chuyên sâu.', 1, 1, 'active'),
(@cat_vga, 'VGA-GB-GAM-5080', 'Gigabyte GeForce RTX 5080 Gaming OC 16GB GDDR7', 'gigabyte-rtx-5080-gaming-oc-16gb', 'Gigabyte', 'Trung Quốc', 36, 34990000, NULL, 6, 5,
 '16GB GDDR7, PCIe 5.0, dài 340mm, nguồn khuyến nghị 850W, 12V-2x6',
 'Siêu phẩm Gigabyte RTX 5080 Gaming OC 16GB GDDR7 với buồng hơi tản nhiệt lớn, chuyên trị 4K Max Setting và tăng tốc AI Tensor thế hệ mới.', 1, 1, 'active'),

-- =====================================================================
-- 4. NHÓM 3: SSD/HDD (10 SẢN PHẨM — NVME PCIe GEN4/GEN5 & SATA III)
-- =====================================================================
(@cat_storage, 'SSD-KIN-NV3-1TB', 'Kingston NV3 1TB M.2 2280 NVMe PCIe Gen4', 'kingston-nv3-1tb-nvme-gen4', 'Kingston', 'Đài Loan', 36, 1690000, 1590000, 35, 42,
 '1TB, M.2 2280, NVMe PCIe Gen 4x4, đọc tối đa 6000 MB/s',
 'Ổ cứng SSD Kingston NV3 1TB chuẩn PCIe 4.0 tốc độ cao lên tới 6000 MB/s, giải pháp lưu trữ tối ưu chi phí cho PC hiện đại.', 1, 1, 'active'),
(@cat_storage, 'SSD-WD-SN580-1TB', 'WD Blue SN580 1TB M.2 2280 NVMe PCIe Gen4', 'wd-blue-sn580-1tb-nvme-gen4', 'Western Digital', 'Malaysia', 60, 1790000, NULL, 30, 27,
 '1TB, M.2 2280, NVMe PCIe Gen 4x4, đọc 4150 MB/s, bảo hành 5 năm',
 'WD Blue SN580 1TB bền bỉ với công nghệ nCache 4.0 giúp khởi động Windows, mở ứng dụng và chép dữ liệu lớn cực nhanh.', 0, 0, 'active'),
(@cat_storage, 'SSD-KIN-KC3000-1TB', 'Kingston KC3000 1TB M.2 2280 NVMe PCIe Gen4', 'kingston-kc3000-1tb-nvme-gen4', 'Kingston', 'Đài Loan', 60, 2390000, NULL, 25, 34,
 '1TB, M.2 2280, NVMe PCIe Gen 4x4 DRAM Cache, đọc/ghi 7000/6000 MB/s',
 'Kingston KC3000 1TB trang bị DRAM Cache độc lập và bộ điều khiển Phison E18 đạt tốc độ 7000 MB/s ổn định cho game thủ & designer.', 1, 0, 'active'),
(@cat_storage, 'SSD-SAM-990PRO-1TB', 'Samsung 990 PRO 1TB M.2 2280 NVMe PCIe Gen4', 'samsung-990-pro-1tb-nvme-gen4', 'Samsung', 'Hàn Quốc', 60, 2890000, NULL, 22, 30,
 '1TB, M.2 2280, NVMe PCIe Gen 4x4, đọc 7450 MB/s, ghi 6900 MB/s',
 'Samsung 990 PRO 1TB là chuẩn mực SSD NVMe Gen4 cao cấp với IOPS cực cao, tối ưu tốc độ tải game DirectStorage và dựng video 4K.', 1, 0, 'active'),
(@cat_storage, 'SSD-WD-SN850X-2TB', 'WD Black SN850X 2TB M.2 2280 NVMe PCIe Gen4', 'wd-black-sn850x-2tb-nvme-gen4', 'Western Digital', 'Malaysia', 60, 4690000, 4490000, 15, 14,
 '2TB, M.2 2280, NVMe PCIe Gen 4x4, đọc 7300 MB/s, Game Mode 2.0',
 'WD Black SN850X 2TB mang lại không gian lưu trữ rộng lớn cùng hiệu suất cao nhất phân khúc PCIe Gen4.', 1, 1, 'active'),
(@cat_storage, 'SSD-SAM-990PRO-2TB', 'Samsung 990 PRO 2TB M.2 2280 NVMe PCIe Gen4', 'samsung-990-pro-2tb-nvme-gen4', 'Samsung', 'Hàn Quốc', 60, 5190000, NULL, 14, 16,
 '2TB, M.2 2280, NVMe PCIe Gen 4x4, đọc 7450 MB/s, độ bền 1200 TBW',
 'Samsung 990 PRO 2TB đáp ứng các hệ thống workstation và PC gaming cao cấp đòi hỏi dung lượng lớn và hiệu năng bền vững.', 1, 0, 'active'),
(@cat_storage, 'SSD-CRU-T705-2TB', 'Crucial T705 2TB M.2 2280 NVMe PCIe Gen5', 'crucial-t705-2tb-nvme-gen5', 'Crucial', 'Mexico', 60, 7890000, NULL, 8, 5,
 '2TB, M.2 2280, NVMe PCIe Gen 5x4 siêu tốc, đọc tới 14500 MB/s',
 'Crucial T705 2TB khai thác băng thông PCIe Gen 5 trên bo mạch chủ X870E / Z890 với tốc độ đọc lên đến 14.500 MB/s.', 0, 1, 'active'),
(@cat_storage, 'SSD-SAM-870EVO-1TB', 'Samsung 870 EVO 1TB 2.5 inch SATA III', 'samsung-870-evo-1tb-sata-iii', 'Samsung', 'Hàn Quốc', 60, 2190000, NULL, 18, 12,
 '1TB, 2.5 inch SATA III 6Gb/s, đọc 560 MB/s, bền bỉ hàng đầu',
 'SSD SATA 2.5 inch Samsung 870 EVO 1TB dùng để mở rộng lưu trữ tốc độ ổn định qua cổng SATA trên mọi bo mạch chủ.', 0, 0, 'active'),
(@cat_storage, 'HDD-SEA-BARR-2TB', 'Seagate BarraCuda 2TB 3.5 inch SATA III 7200rpm', 'seagate-barracuda-2tb-35-sata', 'Seagate', 'Thái Lan', 24, 1650000, NULL, 20, 15,
 'HDD 2TB, 3.5 inch SATA III, 7200rpm, bộ nhớ đệm 256MB Cache',
 'Ổ cứng cơ Seagate BarraCuda 2TB tốc độ quay 7200rpm thích hợp lưu trữ dữ liệu dự án, phim ảnh và thư viện game.', 0, 0, 'active'),
(@cat_storage, 'HDD-WD-BLUE-4TB', 'WD Blue 4TB 3.5 inch SATA III 5400rpm', 'wd-blue-4tb-35-sata', 'Western Digital', 'Thái Lan', 24, 2690000, NULL, 12, 7,
 'HDD 4TB, 3.5 inch SATA III, lưu trữ dung lượng lớn tiết kiệm điện',
 'WD Blue 4TB chuẩn 3.5 inch SATA III cung cấp kho lưu trữ an toàn dung lượng lớn cho máy tính để bàn và làm việc.', 0, 0, 'active'),

-- =====================================================================
-- 5. NHÓM 4: PSU (10 SẢN PHẨM — 650W ĐẾN 1000W ATX 3.0 / ATX 3.1)
-- =====================================================================
(@cat_psu, 'PSU-CM-MWE650-V3', 'Cooler Master MWE Bronze 650 V3 650W ATX 3.1', 'cooler-master-mwe-bronze-650-v3-atx31', 'Cooler Master', 'Trung Quốc', 60, 1450000, NULL, 25, 29,
 '650W thực, chuẩn 80 Plus Bronze, hỗ trợ ATX 3.1, bảo hành 5 năm',
 'Nguồn Cooler Master MWE Bronze 650 V3 đạt chuẩn ATX 3.1 chịu xung tải cao tốt, phù hợp cấu hình tầm trung dùng RTX 4060 / 5060.', 1, 1, 'active'),
(@cat_psu, 'PSU-COR-CX650', 'Corsair CX650 650W 80 Plus Bronze', 'corsair-cx650-650w-bronze', 'Corsair', 'Trung Quốc', 60, 1490000, NULL, 25, 24,
 '650W thực, chuẩn 80 Plus Bronze, quạt 120mm êm ái, dây đen gọn',
 'Corsair CX650 650W nổi tiếng với điện áp single rail +12V ổn định và độ ồn thấp, thích hợp cho PC văn phòng và gaming phổ thông.', 0, 0, 'active'),
(@cat_psu, 'PSU-DC-PL650D', 'DeepCool PL650D 650W 80 Plus Bronze ATX 3.0', 'deepcool-pl650d-650w-atx30', 'DeepCool', 'Trung Quốc', 60, 1590000, NULL, 20, 18,
 '650W thực, 80 Plus Bronze, ATX 3.0 tích hợp sẵn cáp 12V-2x6 PCIe 5.0',
 'DeepCool PL650D nâng tầm phân khúc 650W với chứng nhận ATX 3.0 cùng dây nguồn 16-pin hỗ trợ card đồ họa thế hệ mới.', 0, 1, 'active'),
(@cat_psu, 'PSU-MSI-A750GL', 'MSI MAG A750GL PCIE5 750W 80 Plus Gold Full Modular ATX 3.0', 'msi-mag-a750gl-pcie5-750w-gold', 'MSI', 'Trung Quốc', 84, 2590000, 2450000, 22, 33,
 '750W thực, 80 Plus Gold, Full Modular, ATX 3.0 đầu cắm 12V-2x6 hai màu',
 'MSI MAG A750GL PCIE5 750W chuẩn 80 Plus Gold dây rời toàn bộ, đầu cắm PCIe 5.0 màu vàng giúp kiểm tra cắm chặt an toàn tuyệt đối.', 1, 1, 'active'),
(@cat_psu, 'PSU-SEA-CGX750', 'Seasonic CORE GX-750 750W 80 Plus Gold ATX 3.1', 'seasonic-core-gx-750-atx31', 'Seasonic', 'Đài Loan', 84, 2990000, NULL, 16, 14,
 '750W thực, 80 Plus Gold, Full Modular, chuẩn ATX 3.1 / PCIe 5.1',
 'Seasonic CORE GX-750 ATX 3.1 sử dụng tụ Nhật bền bỉ cùng thiết kế OptiSink tản nhiệt tối ưu cho hệ thống gaming 2K.', 0, 1, 'active'),
(@cat_psu, 'PSU-MSI-A850GL', 'MSI MAG A850GL PCIE5 850W 80 Plus Gold Full Modular ATX 3.0', 'msi-mag-a850gl-pcie5-850w-gold', 'MSI', 'Trung Quốc', 84, 3190000, NULL, 20, 25,
 '850W thực, 80 Plus Gold, Full Modular, ATX 3.0 cáp 12V-2x6 600W',
 'MSI MAG A850GL PCIE5 850W dư sức gánh cấu hình CPU Core Ultra 7/9 hoặc Ryzen 9 kết hợp VGA RTX 5070 Ti / RTX 5080.', 1, 1, 'active'),
(@cat_psu, 'PSU-COR-RM850E-31', 'Corsair RM850e 850W 80 Plus Gold ATX 3.1 (PCIe 5.1)', 'corsair-rm850e-850w-gold-atx31', 'Corsair', 'Đài Loan', 84, 3490000, NULL, 18, 22,
 '850W thực, 80 Plus Gold, Full Modular, ATX 3.1 chuẩn PCIe 5.1 12V-2x6',
 'Corsair RM850e phiên bản ATX 3.1 kích thước gọn 140mm, quạt Zero RPM yên tĩnh và tương thích hoàn hảo với RTX 50 Series.', 1, 1, 'active'),
(@cat_psu, 'PSU-CM-GX850-31', 'Cooler Master GX III Gold 850W ATX 3.1 Full Modular', 'cooler-master-gx-iii-850w-gold-atx31', 'Cooler Master', 'Trung Quốc', 120, 3390000, NULL, 14, 10,
 '850W thực, 80 Plus Gold, Full Modular, ATX 3.1 cáp gập góc 90 độ',
 'Cooler Master GX III Gold 850W trang bị đầu cắm 12V-2x6 gập góc 90 độ giúp đi dây đẹp và tránh gập gãy cáp VGA.', 0, 1, 'active'),
(@cat_psu, 'PSU-COR-RM1000E-31', 'Corsair RM1000e 1000W 80 Plus Gold ATX 3.1', 'corsair-rm1000e-1000w-gold-atx31', 'Corsair', 'Đài Loan', 84, 4590000, NULL, 12, 9,
 '1000W thực, 80 Plus Gold, Full Modular, ATX 3.1 đầu 12V-2x6 600W',
 'Corsair RM1000e 1000W dành cho cấu hình hi-end RTX 5080, Ryzen 9 9950X3D hoặc Core Ultra 9 285K chạy tải nặng liên tục.', 1, 1, 'active'),
(@cat_psu, 'PSU-SEA-VGX1000', 'Seasonic VERTEX GX-1000 1000W 80 Plus Gold ATX 3.1', 'seasonic-vertex-gx-1000-atx31', 'Seasonic', 'Đài Loan', 120, 5490000, NULL, 8, 6,
 '1000W thực, 80 Plus Gold, Full Modular, ATX 3.1, bảo hành 10 năm',
 'Bộ nguồn cao cấp Seasonic VERTEX GX-1000 với linh kiện chuẩn công nghiệp Nhật Bản, bảo hành chính hãng lên tới 10 năm.', 0, 1, 'active'),

-- =====================================================================
-- 6. NHÓM 5: CASE (10 SẢN PHẨM — MINI-ITX, MATX, ATX, E-ATX)
-- =====================================================================
(@cat_case, 'CASE-MON-AIR100L', 'Montech Air 100 Lite Black (mATX)', 'montech-air-100-lite-black-matx', 'Montech', 'Trung Quốc', 12, 1090000, NULL, 22, 24,
 'Hỗ trợ mATX / Mini-ITX, GPU tối đa 330mm, tản khí 161mm, két nước 240mm',
 'Vỏ case Montech Air 100 Lite mặt trước lưới thoáng khí, cửa kính cường lực mở bản lề tiện lợi cho mainboard mATX gọn gàng.', 0, 0, 'active'),
(@cat_case, 'CASE-ASU-AP201-TG', 'ASUS Prime AP201 Tempered Glass Black (mATX)', 'asus-prime-ap201-tg-black-matx', 'ASUS', 'Trung Quốc', 24, 2090000, NULL, 15, 19,
 'Hỗ trợ mATX / Mini-ITX, GPU dài 338mm, tản khí 170mm, hỗ trợ AIO 360mm',
 'ASUS Prime AP201 nhỏ gọn 33 lít nhưng vẫn lắp vừa tản nhiệt nước AIO 360mm và card đồ họa dài tới 338mm.', 1, 1, 'active'),
(@cat_case, 'CASE-CM-NR200P', 'Cooler Master MasterBox NR200P Black (Mini-ITX)', 'cooler-master-nr200p-black-itx', 'Cooler Master', 'Trung Quốc', 24, 2290000, NULL, 10, 11,
 'Chuyên Mini-ITX, hỗ trợ VGA dài 330mm, tản khí 155mm, radiator 280mm',
 'Cooler Master NR200P là vỏ case SFF Mini-ITX huyền thoại hỗ trợ mainboard Mini-ITX như ASRock B850I Lightning WiFi và card 3 slot.', 0, 0, 'active'),
(@cat_case, 'CASE-MON-AIR903MAX', 'Montech Air 903 Max Black ARGB (E-ATX/ATX)', 'montech-air-903-max-black-atx', 'Montech', 'Trung Quốc', 12, 1690000, NULL, 20, 31,
 'Hỗ trợ E-ATX / ATX / mATX / ITX, sẵn 4 quạt 140mm, VGA 400mm, AIO 360mm',
 'Montech Air 903 Max nổi bật trong tầm giá với 4 quạt 140mm đi kèm (3 ARGB), không gian cực rộng chứa vừa RTX 5080 và tản khí 180mm.', 1, 1, 'active'),
(@cat_case, 'CASE-COR-4000D-AIR', 'Corsair 4000D Airflow Tempered Glass Black', 'corsair-4000d-airflow-black', 'Corsair', 'Đài Loan', 24, 2290000, NULL, 18, 28,
 'Hỗ trợ ATX / mATX / ITX, GPU tối đa 360mm, tản khí 170mm, radiator 360mm',
 'Corsair 4000D Airflow thiết kế tối giản sang trọng, mặt trước đột lỗ tối ưu luồng gió và khoang đi dây rộng 25mm.', 1, 0, 'active'),
(@cat_case, 'CASE-NZXT-H5-FLOW', 'NZXT H5 Flow Matte Black (ATX)', 'nzxt-h5-flow-matte-black', 'NZXT', 'Trung Quốc', 24, 2390000, NULL, 16, 20,
 'Hỗ trợ ATX / mATX / ITX, GPU tối đa 365mm, tản khí 165mm, quạt thổi VGA riêng',
 'NZXT H5 Flow thiết kế hiện đại kèm quạt đặt nghiêng dưới đáy thổi trực tiếp luồng gió mát vào card đồ họa.', 1, 0, 'active'),
(@cat_case, 'CASE-LL-LC216-BK', 'Lian Li Lancool 216 RX Black ARGB (E-ATX/ATX)', 'lian-li-lancool-216-rx-black', 'Lian Li', 'Đài Loan', 24, 2690000, NULL, 15, 22,
 'Hỗ trợ E-ATX / ATX / mATX / ITX, GPU 392mm, tản khí 180mm, AIO 360mm',
 'Lian Li Lancool 216 tích hợp sẵn 2 quạt trước 160mm ARGB và 1 quạt sau 140mm, hiệu năng làm mát thuộc top đầu phân khúc.', 1, 1, 'active'),
(@cat_case, 'CASE-NZXT-H7-FLOW', 'NZXT H7 Flow Matte Black (E-ATX/ATX)', 'nzxt-h7-flow-matte-black', 'NZXT', 'Trung Quốc', 24, 3290000, NULL, 12, 13,
 'Hỗ trợ E-ATX / ATX / mATX / ITX, GPU 400mm, tản khí 185mm, AIO 360mm nóc & trước',
 'NZXT H7 Flow Mid-Tower cao cấp rộng rãi cho mainboard kích thước lớn và hệ thống tản nhiệt nước AIO 360mm kép.', 0, 1, 'active'),
(@cat_case, 'CASE-COR-5000D-AIR', 'Corsair 5000D Airflow Black (ATX/E-ATX)', 'corsair-5000d-airflow-black', 'Corsair', 'Đài Loan', 24, 3690000, NULL, 10, 9,
 'Hỗ trợ E-ATX / ATX / mATX / ITX, GPU 400mm, tản khí 170mm, hỗ trợ 10 quạt',
 'Corsair 5000D Airflow đáp ứng lắp đặt phần cứng cao cấp, gắn tản nhiệt 360mm cả mặt trước, mặt trên và mặt hông.', 0, 0, 'active'),
(@cat_case, 'CASE-NZXT-H9-FLOW', 'NZXT H9 Flow Dual-Chamber Black (ATX)', 'nzxt-h9-flow-black', 'NZXT', 'Trung Quốc', 24, 4190000, NULL, 8, 12,
 'Vỏ case bể cá 2 khoang, kính cường lực không viền, GPU 435mm, AIO 360mm',
 'NZXT H9 Flow thiết kế hai khoang rộng rãi trưng bày toàn bộ hệ thống linh kiện RGB cùng khả năng lắp tản 360mm mượt mà.', 1, 1, 'active'),

-- =====================================================================
-- 7. NHÓM 6: TẢN NHIỆT (10 SẢN PHẨM — TẢN KHÍ & TẢN NƯỚC AIO 240/360)
-- =====================================================================
(@cat_cooler, 'CLR-TR-AX120RSE', 'Thermalright Assassin X 120 Refined SE', 'thermalright-assassin-x-120-refined-se', 'Thermalright', 'Trung Quốc', 12, 490000, NULL, 35, 40,
 'Tản khí 4 ống đồng, cao 148mm, tải TDP 225W, hỗ trợ AM5 / LGA 1851 / LGA 1700',
 'Tản nhiệt khí Thermalright Assassin X 120 Refined SE chiều cao 148mm vừa hầu hết vỏ case, tản mát cho Ryzen 7 7700 / 9700X và Core Ultra 5.', 1, 0, 'active'),
(@cat_cooler, 'CLR-DC-AK400', 'DeepCool AK400 Zero Dark', 'deepcool-ak400-zero-dark', 'DeepCool', 'Trung Quốc', 36, 690000, NULL, 30, 27,
 'Tản khí 4 ống đồng đen nhám, cao 155mm, TDP 220W, AM5 / LGA 1851 / LGA 1700',
 'DeepCool AK400 Zero Dark phủ đen toàn bộ tinh tế, quạt 120mm FDB êm ái với khả năng lắp đặt không cấn RAM.', 0, 0, 'active'),
(@cat_cooler, 'CLR-TR-PA120SE', 'Thermalright Peerless Assassin 120 SE', 'thermalright-peerless-assassin-120-se', 'Thermalright', 'Trung Quốc', 12, 950000, NULL, 25, 38,
 'Tản khí tháp đôi 6 ống đồng, cao 155mm, tải TDP 260W, AM5 / LGA 1851 / LGA 1700',
 'Thermalright Peerless Assassin 120 SE tản nhiệt khí tháp đôi 2 quạt cực kỳ hiệu quả, gánh tốt Ryzen 9 và Core Ultra 7.', 1, 0, 'active'),
(@cat_cooler, 'CLR-DC-AK620', 'DeepCool AK620 Dual Tower', 'deepcool-ak620-dual-tower', 'DeepCool', 'Trung Quốc', 36, 1490000, NULL, 20, 19,
 'Tản khí tháp đôi 6 ống đồng, cao 160mm, tải TDP 260W, AM5 / LGA 1851 / LGA 1700',
 'DeepCool AK620 kết hợp hiệu suất làm mát tháp đôi mạnh mẽ với độ ồn thấp và mặt top nắp che ma trận cao cấp.', 1, 0, 'active'),
(@cat_cooler, 'CLR-NOC-NHD15-BK', 'Noctua NH-D15 chromax.black', 'noctua-nh-d15-chromax-black', 'Noctua', 'Áo / Đài Loan', 72, 2890000, NULL, 10, 8,
 'Tản khí đầu bảng 2 quạt 140mm, cao 165mm, TDP 280W, bảo hành 6 năm',
 'Noctua NH-D15 chromax.black là tiêu chuẩn vàng về độ bền và độ yên tĩnh tuyệt đối cho hệ thống workstation dùng CPU công suất cao.', 0, 0, 'active'),
(@cat_cooler, 'CLR-TR-AE240-V3', 'Thermalright Aqua Elite 240 V3 ARGB Black', 'thermalright-aqua-elite-240-v3-black', 'Thermalright', 'Trung Quốc', 36, 1290000, NULL, 22, 25,
 'Tản nhiệt nước AIO 240mm ARGB, tải TDP 260W, AM5 / LGA 1851 / LGA 1700',
 'Thermalright Aqua Elite 240 V3 làm mát chất lỏng nhỏ gọn chuẩn 240mm vừa cả các thùng máy mATX & Mini-ITX.', 1, 1, 'active'),
(@cat_cooler, 'CLR-COR-NAUT240', 'Corsair Nautilus 240 RS ARGB', 'corsair-nautilus-240-rs-argb', 'Corsair', 'Đài Loan', 60, 2490000, NULL, 16, 12,
 'Tản nước AIO 240mm, quạt RS120 ARGB daisy-chain, TDP 280W, AM5 / LGA 1851',
 'Corsair Nautilus 240 RS ARGB sử dụng mặt lạnh đồng lồi tối ưu tiếp xúc IHS của AMD AM5 và Intel LGA 1851.', 0, 1, 'active'),
(@cat_cooler, 'CLR-TR-FN360-BK', 'Thermalright Frozen Notte 360 Black ARGB', 'thermalright-frozen-notte-360-black-argb', 'Thermalright', 'Trung Quốc', 36, 1890000, NULL, 18, 21,
 'Tản nước AIO 360mm, bơm rời tốc độ cao 5300rpm, TDP 300W, AM5 / LGA 1851',
 'Thermalright Frozen Notte 360 cho hiệu năng giải nhiệt xuất sắc trên Ryzen 9 9950X3D và Core Ultra 9 285K với chi phí hợp lý.', 1, 1, 'active'),
(@cat_cooler, 'CLR-ARC-LF3-360', 'Arctic Liquid Freezer III 360 Black', 'arctic-liquid-freezer-iii-360-black', 'Arctic', 'Đức', 72, 2690000, NULL, 15, 24,
 'Tản nước AIO 360mm két dày 38mm kèm quạt VRM, TDP 320W, bảo hành 6 năm',
 'Arctic Liquid Freezer III 360 tích hợp ngàm offset tối ưu cho AM5 và khung tiếp xúc cho LGA 1851/1700 cùng quạt làm mát khu vực VRM.', 1, 1, 'active'),
(@cat_cooler, 'CLR-NZXT-KR360-RGB', 'NZXT Kraken 360 RGB Matte Black', 'nzxt-kraken-360-rgb-black', 'NZXT', 'Trung Quốc', 72, 5290000, NULL, 10, 10,
 'Tản nước AIO 360mm tích hợp màn hình LCD 1.54", TDP 320W, AM5 / LGA 1851',
 'NZXT Kraken 360 RGB trang bị màn hình LCD hiển thị nhiệt độ CPU/GPU hoặc ảnh động GIF sắc nét, bơm Asetek êm ái.', 1, 1, 'active'),

-- =====================================================================
-- 8. NHÓM 7: MÀN HÌNH (10 SẢN PHẨM — KHÔNG BẮT BUỘC TRONG /build-pc)
-- =====================================================================
(@cat_monitor, 'MON-MSI-G244FE2', 'MSI G244F E2 23.8 inch FHD Rapid IPS 180Hz', 'msi-g244f-e2-24-fhd-180hz', 'MSI', 'Trung Quốc', 24, 3290000, NULL, 20, 22,
 '23.8" Full HD (1920x1080), tấm nền Rapid IPS 180Hz 1ms GTG',
 'Màn hình gaming MSI G244F E2 tần số quét 180Hz phản hồi 1ms mang lại trải nghiệm mượt mà trong các tựa game FPS.', 0, 1, 'active'),
(@cat_monitor, 'MON-ASU-VG249Q3A', 'ASUS TUF Gaming VG249Q3A 24 inch FHD Fast IPS 180Hz', 'asus-tuf-vg249q3a-24-180hz', 'ASUS', 'Trung Quốc', 36, 3490000, NULL, 18, 25,
 '23.8" Full HD, Fast IPS 180Hz, 99% sRGB, tích hợp loa kép & ELMB',
 'ASUS TUF Gaming VG249Q3A cân bằng tốt giữa tốc độ 180Hz cho game thủ và độ chuẩn màu 99% sRGB cho học tập, làm việc.', 1, 0, 'active'),
(@cat_monitor, 'MON-LG-24GS65F', 'LG UltraGear 24GS65F-B 24 inch FHD IPS 180Hz', 'lg-ultragear-24gs65f-24-180hz', 'LG', 'Việt Nam', 24, 3690000, NULL, 18, 17,
 '23.8" Full HD, IPS 180Hz 1ms, chân đế nâng hạ xoay dọc linh hoạt',
 'LG UltraGear 24GS65F trang bị chân đế công thái học nâng hạ xoay 90 độ tiện lợi cùng tấm nền IPS 180Hz chuẩn HDR10.', 0, 1, 'active'),
(@cat_monitor, 'MON-DEL-U2424H', 'Dell UltraSharp U2424H 24 inch FHD IPS 120Hz', 'dell-ultrasharp-u2424h-24-120hz', 'Dell', 'Trung Quốc', 36, 5990000, NULL, 12, 11,
 '23.8" FHD IPS 120Hz, 100% sRGB, cảm biến ánh sáng môi trường, chuẩn màu cao',
 'Dell UltraSharp U2424H nâng cấp tần số quét 120Hz siêu mượt, bảo vệ mắt đạt chuẩn TÜV Eye Comfort 4 sao cho văn phòng & lập trình.', 0, 1, 'active'),
(@cat_monitor, 'MON-MSI-G274QPFE2', 'MSI G274QPF E2 27 inch QHD Rapid IPS 180Hz', 'msi-g274qpf-e2-27-2k-180hz', 'MSI', 'Trung Quốc', 24, 6290000, NULL, 14, 16,
 '27" 2K QHD (2560x1440), Rapid IPS 180Hz 1ms, chân xoay đa hướng, Type-C 15W',
 'MSI G274QPF E2 mang lại độ sắc nét 2K QHD cùng tốc độ 180Hz lý tưởng để ghép cùng VGA RTX 4070 SUPER / RTX 5070.', 1, 1, 'active'),
(@cat_monitor, 'MON-ASU-VG27AQ3A', 'ASUS TUF Gaming VG27AQ3A 27 inch QHD Fast IPS 180Hz', 'asus-tuf-vg27aq3a-27-2k-180hz', 'ASUS', 'Trung Quốc', 36, 6490000, NULL, 15, 20,
 '27" 2K QHD (2560x1440), Fast IPS 180Hz 1ms, 130% sRGB, G-Sync Compatible',
 'ASUS TUF VG27AQ3A tái hiện màu sắc sống động 130% sRGB với chuyển động mượt 180Hz ở độ phân giải 2K.', 1, 0, 'active'),
(@cat_monitor, 'MON-GB-M27Q', 'Gigabyte M27Q 27 inch QHD SS IPS 170Hz KVM', 'gigabyte-m27q-27-2k-170hz', 'Gigabyte', 'Trung Quốc', 36, 6790000, NULL, 12, 13,
 '27" 2K QHD, SS IPS 170Hz 0.5ms, tích hợp KVM Switch điều khiển 2 máy',
 'Gigabyte M27Q tích hợp tính năng KVM cực kỳ hữu ích khi sử dụng chung một bộ phím chuột cho cả PC và laptop.', 0, 0, 'active'),
(@cat_monitor, 'MON-LG-27GS75QB', 'LG UltraGear 27GS75Q-B 27 inch QHD IPS 200Hz', 'lg-ultragear-27gs75q-27-2k-200hz', 'LG', 'Việt Nam', 24, 6990000, 6690000, 14, 19,
 '27" 2K QHD, IPS 200Hz (OC), 1ms GTG, NVIDIA G-Sync Compatible',
 'LG UltraGear 27GS75Q-B thế hệ mới đạt tần số quét tới 200Hz ở độ phân giải 2K QHD, chân đế gọn đẹp dễ điều chỉnh.', 1, 1, 'active'),
(@cat_monitor, 'MON-LG-32GS75Q', 'LG UltraGear 32GS75Q-B 31.5 inch QHD IPS 180Hz', 'lg-ultragear-32gs75q-32-2k-180hz', 'LG', 'Việt Nam', 24, 8490000, NULL, 8, 7,
 '31.5" 2K QHD, IPS 180Hz 1ms GTG, không gian hiển thị rộng rãi',
 'Màn hình kích thước lớn 31.5 inch cho trải nghiệm gaming đắm chìm và đa nhiệm chia nhiều cửa sổ cùng lúc.', 0, 1, 'active'),
(@cat_monitor, 'MON-DEL-U2724D', 'Dell UltraSharp U2724D 27 inch QHD IPS Black 120Hz', 'dell-ultrasharp-u2724d-27-2k-120hz', 'Dell', 'Trung Quốc', 36, 9490000, NULL, 10, 9,
 '27" 2K QHD, IPS Black độ tương phản 2000:1, 120Hz, 98% DCI-P3',
 'Dell UltraSharp U2724D sở hữu tấm nền IPS Black độ tương phản gấp đôi IPS thường, phục vụ xuất sắc cho thiết kế đồ họa và chỉnh sửa ảnh.', 1, 1, 'active'),

-- =====================================================================
-- 9. NHÓM 8: BÀN PHÍM/CHUỘT & PHỤ KIỆN (10 SẢN PHẨM — KHÔNG BẮT BUỘC TRONG /build-pc)
-- =====================================================================
(@cat_acc, 'ACC-AULA-F75-BK', 'Bàn phím cơ Aula F75 Wireless 3 Mode Reaper Switch', 'ban-phim-co-aula-f75-wireless', 'Aula', 'Trung Quốc', 12, 1190000, NULL, 30, 45,
 'Layout 75%, Gasket Mount, kết nối 3 Mode (USB-C / 2.4GHz / Bluetooth), Hotswap',
 'Aula F75 là mẫu bàn phím cơ quốc dân với kết cấu Gasket Mount tiêu âm dày, gõ đầm tay và núm xoay chỉnh âm lượng tiện lợi.', 1, 1, 'active'),
(@cat_acc, 'ACC-KEY-K2PRO', 'Bàn phím cơ Keychron K2 Pro QMK/VIA Wireless RGB', 'ban-phim-co-keychron-k2-pro-qmk', 'Keychron', 'Trung Quốc', 12, 2290000, NULL, 18, 16,
 'Layout 75% gọn gàng, hỗ trợ QMK/VIA, Keycap PBT Double-shot, Windows/macOS',
 'Keychron K2 Pro hỗ trợ tùy biến phím QMK/VIA chuyên sâu, chuyển đổi nhanh giữa Windows và macOS.', 0, 0, 'active'),
(@cat_acc, 'ACC-KEY-K8PRO', 'Bàn phím cơ Keychron K8 Pro QMK/VIA TKL Wireless', 'ban-phim-co-keychron-k8-pro-tkl', 'Keychron', 'Trung Quốc', 12, 2490000, NULL, 15, 14,
 'Layout TKL 80%, khung nhôm, QMK/VIA, Bluetooth 5.1 & USB-C',
 'Keychron K8 Pro layout Tenkeyless truyền thống kết hợp foam tiêu âm và switch pre-lubed gõ mượt ngay từ lúc mở hộp.', 0, 0, 'active'),
(@cat_acc, 'ACC-LOG-GPROXTKL', 'Bàn phím cơ Logitech G Pro X TKL Lightspeed', 'ban-phim-co-logitech-g-pro-x-tkl-lightspeed', 'Logitech', 'Trung Quốc', 24, 4190000, NULL, 10, 8,
 'TKL không dây Lightspeed độ trễ siêu thấp, keycap PBT, túi chống sốc',
 'Logitech G Pro X TKL Lightspeed được đồng thiết kế cùng tuyển thủ eSports chuyên nghiệp với kết nối không dây siêu ổn định.', 1, 1, 'active'),
(@cat_acc, 'ACC-LOG-G102-BK', 'Chuột Gaming Logitech G102 Lightsync Black', 'chuot-logitech-g102-lightsync-black', 'Logitech', 'Trung Quốc', 24, 420000, NULL, 45, 58,
 'Cảm biến 8000 DPI, 85g, LED Lightsync RGB, dây cáp bền bỉ',
 'Chuột gaming Logitech G102 Lightsync nhỏ gọn dễ cầm, hiệu năng ổn định vượt trội trong phân khúc phổ thông.', 1, 0, 'active'),
(@cat_acc, 'ACC-LOG-G304-BK', 'Chuột Gaming không dây Logitech G304 Lightspeed', 'chuot-logitech-g304-lightspeed-black', 'Logitech', 'Trung Quốc', 24, 790000, NULL, 35, 49,
 'Không dây Lightspeed 1ms, cảm biến HERO 12000 DPI, 1 pin AA dùng 250 giờ',
 'Logitech G304 Lightspeed mang công nghệ không dây độ trễ 1ms và cảm biến HERO tiết kiệm năng lượng tới mọi game thủ.', 1, 0, 'active'),
(@cat_acc, 'ACC-RAZ-DAV3', 'Chuột Gaming Razer DeathAdder V3 Wired 8KHz', 'chuot-razer-deathadder-v3-wired', 'Razer', 'Trung Quốc', 24, 1590000, NULL, 15, 11,
 'Siêu nhẹ 59g, cảm biến Focus Pro 30K, Polling Rate 8000Hz HyperPolling',
 'Razer DeathAdder V3 công thái học siêu nhẹ 59g với tốc độ phản hồi 8000Hz thực dành cho game thủ FPS cạnh tranh.', 0, 0, 'active'),
(@cat_acc, 'ACC-LOG-GPXSL2', 'Chuột Gaming không dây Logitech G Pro X Superlight 2', 'chuot-logitech-g-pro-x-superlight-2', 'Logitech', 'Trung Quốc', 24, 3590000, NULL, 12, 15,
 'Siêu nhẹ 60g, cảm biến HERO 2 44000 DPI, Switch Lightforce quang học lai',
 'Logitech G Pro X Superlight 2 nâng cấp cổng USB-C, pin tới 95 giờ và switch quang học Lightforce tốc độ cao.', 1, 1, 'active'),
(@cat_acc, 'ACC-LOG-GPROX2-HS', 'Tai nghe không dây Logitech G Pro X 2 Lightspeed', 'tai-nghe-logitech-g-pro-x-2-lightspeed', 'Logitech', 'Trung Quốc', 24, 5490000, NULL, 10, 7,
 'Driver Graphene 50mm, 3 kết nối Lightspeed / Bluetooth / 3.5mm, pin 50 giờ',
 'Tai nghe eSports Logitech G Pro X 2 Lightspeed tái tạo âm thanh bước chân chính xác nhờ màng loa Graphene 50mm siêu nhẹ.', 0, 1, 'active'),
(@cat_acc, 'ACC-COR-MM300P', 'Lót chuột Corsair MM300 Pro Extended Cloth Gaming', 'lot-chuot-corsair-mm300-pro-extended', 'Corsair', 'Đài Loan', 12, 690000, NULL, 25, 20,
 'Kích thước 930x300x3mm, bề mặt vải chống tràn nước, bo viền chống sờn',
 'Bàn di chuột cỡ lớn Corsair MM300 Pro phủ lớp chống thấm chất lỏng giúp di chuột mượt mà và bền bỉ lâu dài.', 0, 0, 'active')
ON DUPLICATE KEY UPDATE
    category_id = VALUES(category_id),
    name = VALUES(name),
    brand = VALUES(brand),
    price = VALUES(price),
    sale_price = VALUES(sale_price),
    stock = GREATEST(stock, VALUES(stock)),
    short_description = VALUES(short_description),
    description = VALUES(description),
    is_featured = VALUES(is_featured),
    is_new = VALUES(is_new),
    status = 'active';

-- =====================================================================
-- 10. ĐẢM BẢO MỖI SẢN PHẨM ĐỀU CÓ ẢNH CHÍNH TRONG PRODUCT_IMAGES
-- =====================================================================
INSERT INTO product_images (product_id, image_url, alt_text, is_primary, sort_order)
SELECT p.product_id,
       CASE
         -- RAM
         WHEN p.sku LIKE 'RAM-%4-%' THEN 'assets/images/products/ram-ddr4.jpg'
         WHEN p.sku LIKE 'RAM-%' THEN 'assets/images/products/ram-ddr5.jpg'
         -- VGA
         WHEN p.sku IN ('VGA-MSI-V2X-4060','VGA-ASU-DUAL-4060','VGA-GB-WF3-5060','VGA-ASU-DUAL-4060TI') THEN 'assets/images/products/vga-dual.jpg'
         WHEN p.sku LIKE 'VGA-%' THEN 'assets/images/products/vga-triple.jpg'
         -- Storage
         WHEN p.sku LIKE 'HDD-%' THEN 'assets/images/products/hdd-sata.jpg'
         WHEN p.sku LIKE 'SSD-%' THEN 'assets/images/products/ssd-nvme.jpg'
         -- PSU
         WHEN p.sku LIKE 'PSU-%' THEN 'assets/images/products/psu-modular.jpg'
         -- Case
         WHEN p.sku IN ('CASE-MON-AIR100L','CASE-ASU-AP201-TG','CASE-CM-NR200P') THEN 'assets/images/products/case-compact.jpg'
         WHEN p.sku IN ('CASE-NZXT-H5-FLOW','CASE-NZXT-H9-FLOW','CASE-LL-LC216-BK') THEN 'assets/images/products/pc-case-alt.jpg'
         WHEN p.sku LIKE 'CASE-%' THEN 'assets/images/products/case-atx.jpg'
         -- Cooler
         WHEN p.sku IN ('CLR-TR-AX120RSE','CLR-DC-AK400','CLR-TR-PA120SE','CLR-DC-AK620','CLR-NOC-NHD15-BK') THEN 'assets/images/products/cooler-tower.jpg'
         WHEN p.sku LIKE 'CLR-%' THEN 'assets/images/products/cooler-aio-rgb.jpg'
         -- Monitor
         WHEN p.sku IN ('MON-DEL-U2424H','MON-DEL-U2724D') THEN 'assets/images/products/monitor-pro.jpg'
         WHEN p.sku LIKE 'MON-%' THEN 'assets/images/products/monitor-gaming.jpg'
         -- Accessories
         WHEN p.sku IN ('ACC-LOG-G102-BK','ACC-LOG-G304-BK','ACC-RAZ-DAV3','ACC-LOG-GPXSL2') THEN 'assets/images/products/mouse-gaming.jpg'
         WHEN p.sku IN ('ACC-AULA-F75-BK','ACC-KEY-K2PRO','ACC-KEY-K8PRO','ACC-LOG-GPROXTKL') THEN 'assets/images/products/keyboard-mech.jpg'
         ELSE 'assets/images/products/keyboard.jpg'
       END AS image_url,
       p.name AS alt_text,
       1 AS is_primary,
       0 AS sort_order
FROM products p
WHERE p.sku IN (
  'RAM-KIN-FB5-16G56','RAM-PAT-VE5-16G60','RAM-ADA-LAN-32G60','RAM-KIN-FB5-32G60','RAM-COR-VRGB5-32G60',
  'RAM-GSK-TZ5N-32G60','RAM-COR-V5-64G60','RAM-GSK-TZ5R-64G64','RAM-KIN-FB4-16G32','RAM-COR-LPX4-32G32',
  'VGA-MSI-V2X-4060','VGA-ASU-DUAL-4060','VGA-GB-WF3-5060','VGA-ASU-DUAL-4060TI','VGA-SAP-PULSE-7800XT',
  'VGA-GB-WF3-4070S','VGA-ASU-PRIME-5070','VGA-ASR-SL-9070XT','VGA-MSI-GAM-5070TI','VGA-GB-GAM-5080',
  'SSD-KIN-NV3-1TB','SSD-WD-SN580-1TB','SSD-KIN-KC3000-1TB','SSD-SAM-990PRO-1TB','SSD-WD-SN850X-2TB',
  'SSD-SAM-990PRO-2TB','SSD-CRU-T705-2TB','SSD-SAM-870EVO-1TB','HDD-SEA-BARR-2TB','HDD-WD-BLUE-4TB',
  'PSU-CM-MWE650-V3','PSU-COR-CX650','PSU-DC-PL650D','PSU-MSI-A750GL','PSU-SEA-CGX750',
  'PSU-MSI-A850GL','PSU-COR-RM850E-31','PSU-CM-GX850-31','PSU-COR-RM1000E-31','PSU-SEA-VGX1000',
  'CASE-MON-AIR100L','CASE-ASU-AP201-TG','CASE-CM-NR200P','CASE-MON-AIR903MAX','CASE-COR-4000D-AIR',
  'CASE-NZXT-H5-FLOW','CASE-LL-LC216-BK','CASE-NZXT-H7-FLOW','CASE-COR-5000D-AIR','CASE-NZXT-H9-FLOW',
  'CLR-TR-AX120RSE','CLR-DC-AK400','CLR-TR-PA120SE','CLR-DC-AK620','CLR-NOC-NHD15-BK',
  'CLR-TR-AE240-V3','CLR-COR-NAUT240','CLR-TR-FN360-BK','CLR-ARC-LF3-360','CLR-NZXT-KR360-RGB',
  'MON-MSI-G244FE2','MON-ASU-VG249Q3A','MON-LG-24GS65F','MON-DEL-U2424H','MON-MSI-G274QPFE2',
  'MON-ASU-VG27AQ3A','MON-GB-M27Q','MON-LG-27GS75QB','MON-LG-32GS75Q','MON-DEL-U2724D',
  'ACC-AULA-F75-BK','ACC-KEY-K2PRO','ACC-KEY-K8PRO','ACC-LOG-GPROXTKL','ACC-LOG-G102-BK',
  'ACC-LOG-G304-BK','ACC-RAZ-DAV3','ACC-LOG-GPXSL2','ACC-LOG-GPROX2-HS','ACC-COR-MM300P'
)
AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id = p.product_id);

-- =====================================================================
-- 11. ĐỒNG BỘ THÔNG SỐ KỸ THUẬT CHUẨN HÓA (PRODUCT_SPECS) KHÔNG TRÙNG LẶP
-- =====================================================================
INSERT INTO product_specs (product_id, spec_key, spec_value)
SELECT p.product_id, s.spec_key, s.spec_value
FROM products p
INNER JOIN (
  -- ------------------------- RAM (10) -------------------------
  SELECT 'RAM-KIN-FB5-16G56' AS sku, 'RAM_TYPE' AS spec_key, 'DDR5' AS spec_value UNION ALL
  SELECT 'RAM-KIN-FB5-16G56', 'CAPACITY_GB', '16' UNION ALL
  SELECT 'RAM-KIN-FB5-16G56', 'SPEED_MHZ', '5600' UNION ALL
  SELECT 'RAM-KIN-FB5-16G56', 'KIT', '1X16GB' UNION ALL
  SELECT 'RAM-KIN-FB5-16G56', 'XMP_EXPO', 'XMP3.0_EXPO' UNION ALL
  SELECT 'RAM-KIN-FB5-16G56', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-PAT-VE5-16G60', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'RAM-PAT-VE5-16G60', 'CAPACITY_GB', '16' UNION ALL
  SELECT 'RAM-PAT-VE5-16G60', 'SPEED_MHZ', '6000' UNION ALL
  SELECT 'RAM-PAT-VE5-16G60', 'KIT', '1X16GB' UNION ALL
  SELECT 'RAM-PAT-VE5-16G60', 'XMP_EXPO', 'XMP3.0_EXPO' UNION ALL
  SELECT 'RAM-PAT-VE5-16G60', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-ADA-LAN-32G60', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'RAM-ADA-LAN-32G60', 'CAPACITY_GB', '32' UNION ALL
  SELECT 'RAM-ADA-LAN-32G60', 'SPEED_MHZ', '6000' UNION ALL
  SELECT 'RAM-ADA-LAN-32G60', 'KIT', '2X16GB' UNION ALL
  SELECT 'RAM-ADA-LAN-32G60', 'XMP_EXPO', 'XMP3.0_EXPO' UNION ALL
  SELECT 'RAM-ADA-LAN-32G60', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-KIN-FB5-32G60', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'RAM-KIN-FB5-32G60', 'CAPACITY_GB', '32' UNION ALL
  SELECT 'RAM-KIN-FB5-32G60', 'SPEED_MHZ', '6000' UNION ALL
  SELECT 'RAM-KIN-FB5-32G60', 'KIT', '2X16GB' UNION ALL
  SELECT 'RAM-KIN-FB5-32G60', 'XMP_EXPO', 'XMP3.0_EXPO' UNION ALL
  SELECT 'RAM-KIN-FB5-32G60', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-COR-VRGB5-32G60', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'RAM-COR-VRGB5-32G60', 'CAPACITY_GB', '32' UNION ALL
  SELECT 'RAM-COR-VRGB5-32G60', 'SPEED_MHZ', '6000' UNION ALL
  SELECT 'RAM-COR-VRGB5-32G60', 'KIT', '2X16GB' UNION ALL
  SELECT 'RAM-COR-VRGB5-32G60', 'XMP_EXPO', 'XMP3.0_EXPO' UNION ALL
  SELECT 'RAM-COR-VRGB5-32G60', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-GSK-TZ5N-32G60', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'RAM-GSK-TZ5N-32G60', 'CAPACITY_GB', '32' UNION ALL
  SELECT 'RAM-GSK-TZ5N-32G60', 'SPEED_MHZ', '6000' UNION ALL
  SELECT 'RAM-GSK-TZ5N-32G60', 'KIT', '2X16GB' UNION ALL
  SELECT 'RAM-GSK-TZ5N-32G60', 'XMP_EXPO', 'EXPO_XMP3.0' UNION ALL
  SELECT 'RAM-GSK-TZ5N-32G60', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-COR-V5-64G60', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'RAM-COR-V5-64G60', 'CAPACITY_GB', '64' UNION ALL
  SELECT 'RAM-COR-V5-64G60', 'SPEED_MHZ', '6000' UNION ALL
  SELECT 'RAM-COR-V5-64G60', 'KIT', '2X32GB' UNION ALL
  SELECT 'RAM-COR-V5-64G60', 'XMP_EXPO', 'XMP3.0_EXPO' UNION ALL
  SELECT 'RAM-COR-V5-64G60', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-GSK-TZ5R-64G64', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'RAM-GSK-TZ5R-64G64', 'CAPACITY_GB', '64' UNION ALL
  SELECT 'RAM-GSK-TZ5R-64G64', 'SPEED_MHZ', '6400' UNION ALL
  SELECT 'RAM-GSK-TZ5R-64G64', 'KIT', '2X32GB' UNION ALL
  SELECT 'RAM-GSK-TZ5R-64G64', 'XMP_EXPO', 'XMP3.0' UNION ALL
  SELECT 'RAM-GSK-TZ5R-64G64', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-KIN-FB4-16G32', 'RAM_TYPE', 'DDR4' UNION ALL
  SELECT 'RAM-KIN-FB4-16G32', 'CAPACITY_GB', '16' UNION ALL
  SELECT 'RAM-KIN-FB4-16G32', 'SPEED_MHZ', '3200' UNION ALL
  SELECT 'RAM-KIN-FB4-16G32', 'KIT', '2X8GB' UNION ALL
  SELECT 'RAM-KIN-FB4-16G32', 'XMP_EXPO', 'XMP2.0' UNION ALL
  SELECT 'RAM-KIN-FB4-16G32', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-COR-LPX4-32G32', 'RAM_TYPE', 'DDR4' UNION ALL
  SELECT 'RAM-COR-LPX4-32G32', 'CAPACITY_GB', '32' UNION ALL
  SELECT 'RAM-COR-LPX4-32G32', 'SPEED_MHZ', '3200' UNION ALL
  SELECT 'RAM-COR-LPX4-32G32', 'KIT', '2X16GB' UNION ALL
  SELECT 'RAM-COR-LPX4-32G32', 'XMP_EXPO', 'XMP2.0' UNION ALL
  SELECT 'RAM-COR-LPX4-32G32', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  -- ------------------------- VGA (10) -------------------------
  SELECT 'VGA-MSI-V2X-4060', 'CHIP_SERIES', 'RTX 4060' UNION ALL
  SELECT 'VGA-MSI-V2X-4060', 'VRAM_GB', '8' UNION ALL
  SELECT 'VGA-MSI-V2X-4060', 'VRAM', '8GB GDDR6' UNION ALL
  SELECT 'VGA-MSI-V2X-4060', 'LENGTH_MM', '199' UNION ALL
  SELECT 'VGA-MSI-V2X-4060', 'MIN_PSU', '550' UNION ALL
  SELECT 'VGA-MSI-V2X-4060', 'POWER_CONNECTOR', '1X_8PIN' UNION ALL
  SELECT 'VGA-MSI-V2X-4060', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-ASU-DUAL-4060', 'CHIP_SERIES', 'RTX 4060' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060', 'VRAM_GB', '8' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060', 'VRAM', '8GB GDDR6' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060', 'LENGTH_MM', '227' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060', 'MIN_PSU', '550' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060', 'POWER_CONNECTOR', '1X_8PIN' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-GB-WF3-5060', 'CHIP_SERIES', 'RTX 5060' UNION ALL
  SELECT 'VGA-GB-WF3-5060', 'VRAM_GB', '8' UNION ALL
  SELECT 'VGA-GB-WF3-5060', 'VRAM', '8GB GDDR7' UNION ALL
  SELECT 'VGA-GB-WF3-5060', 'LENGTH_MM', '199' UNION ALL
  SELECT 'VGA-GB-WF3-5060', 'MIN_PSU', '550' UNION ALL
  SELECT 'VGA-GB-WF3-5060', 'POWER_CONNECTOR', '1X_8PIN' UNION ALL
  SELECT 'VGA-GB-WF3-5060', 'PCIE_GEN', 'PCIE5.0' UNION ALL
  SELECT 'VGA-GB-WF3-5060', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-ASU-DUAL-4060TI', 'CHIP_SERIES', 'RTX 4060 TI' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060TI', 'VRAM_GB', '8' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060TI', 'VRAM', '8GB GDDR6' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060TI', 'LENGTH_MM', '227' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060TI', 'MIN_PSU', '650' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060TI', 'POWER_CONNECTOR', '1X_8PIN' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060TI', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-SAP-PULSE-7800XT', 'CHIP_SERIES', 'RX 7800 XT' UNION ALL
  SELECT 'VGA-SAP-PULSE-7800XT', 'VRAM_GB', '16' UNION ALL
  SELECT 'VGA-SAP-PULSE-7800XT', 'VRAM', '16GB GDDR6' UNION ALL
  SELECT 'VGA-SAP-PULSE-7800XT', 'LENGTH_MM', '280' UNION ALL
  SELECT 'VGA-SAP-PULSE-7800XT', 'MIN_PSU', '700' UNION ALL
  SELECT 'VGA-SAP-PULSE-7800XT', 'POWER_CONNECTOR', '2X_8PIN' UNION ALL
  SELECT 'VGA-SAP-PULSE-7800XT', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-GB-WF3-4070S', 'CHIP_SERIES', 'RTX 4070 SUPER' UNION ALL
  SELECT 'VGA-GB-WF3-4070S', 'VRAM_GB', '12' UNION ALL
  SELECT 'VGA-GB-WF3-4070S', 'VRAM', '12GB GDDR6X' UNION ALL
  SELECT 'VGA-GB-WF3-4070S', 'LENGTH_MM', '261' UNION ALL
  SELECT 'VGA-GB-WF3-4070S', 'MIN_PSU', '700' UNION ALL
  SELECT 'VGA-GB-WF3-4070S', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'VGA-GB-WF3-4070S', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-ASU-PRIME-5070', 'CHIP_SERIES', 'RTX 5070' UNION ALL
  SELECT 'VGA-ASU-PRIME-5070', 'VRAM_GB', '12' UNION ALL
  SELECT 'VGA-ASU-PRIME-5070', 'VRAM', '12GB GDDR7' UNION ALL
  SELECT 'VGA-ASU-PRIME-5070', 'LENGTH_MM', '304' UNION ALL
  SELECT 'VGA-ASU-PRIME-5070', 'MIN_PSU', '750' UNION ALL
  SELECT 'VGA-ASU-PRIME-5070', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'VGA-ASU-PRIME-5070', 'PCIE_GEN', 'PCIE5.0' UNION ALL
  SELECT 'VGA-ASU-PRIME-5070', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-ASR-SL-9070XT', 'CHIP_SERIES', 'RX 9070 XT' UNION ALL
  SELECT 'VGA-ASR-SL-9070XT', 'VRAM_GB', '16' UNION ALL
  SELECT 'VGA-ASR-SL-9070XT', 'VRAM', '16GB GDDR6' UNION ALL
  SELECT 'VGA-ASR-SL-9070XT', 'LENGTH_MM', '298' UNION ALL
  SELECT 'VGA-ASR-SL-9070XT', 'MIN_PSU', '800' UNION ALL
  SELECT 'VGA-ASR-SL-9070XT', 'POWER_CONNECTOR', '2X_8PIN' UNION ALL
  SELECT 'VGA-ASR-SL-9070XT', 'PCIE_GEN', 'PCIE5.0' UNION ALL
  SELECT 'VGA-ASR-SL-9070XT', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-MSI-GAM-5070TI', 'CHIP_SERIES', 'RTX 5070 TI' UNION ALL
  SELECT 'VGA-MSI-GAM-5070TI', 'VRAM_GB', '16' UNION ALL
  SELECT 'VGA-MSI-GAM-5070TI', 'VRAM', '16GB GDDR7' UNION ALL
  SELECT 'VGA-MSI-GAM-5070TI', 'LENGTH_MM', '338' UNION ALL
  SELECT 'VGA-MSI-GAM-5070TI', 'MIN_PSU', '750' UNION ALL
  SELECT 'VGA-MSI-GAM-5070TI', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'VGA-MSI-GAM-5070TI', 'PCIE_GEN', 'PCIE5.0' UNION ALL
  SELECT 'VGA-MSI-GAM-5070TI', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-GB-GAM-5080', 'CHIP_SERIES', 'RTX 5080' UNION ALL
  SELECT 'VGA-GB-GAM-5080', 'VRAM_GB', '16' UNION ALL
  SELECT 'VGA-GB-GAM-5080', 'VRAM', '16GB GDDR7' UNION ALL
  SELECT 'VGA-GB-GAM-5080', 'LENGTH_MM', '340' UNION ALL
  SELECT 'VGA-GB-GAM-5080', 'MIN_PSU', '850' UNION ALL
  SELECT 'VGA-GB-GAM-5080', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'VGA-GB-GAM-5080', 'PCIE_GEN', 'PCIE5.0' UNION ALL
  SELECT 'VGA-GB-GAM-5080', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  -- ------------------------- STORAGE (10) -------------------------
  SELECT 'SSD-KIN-NV3-1TB', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'SSD-KIN-NV3-1TB', 'PCIE_GEN', 'PCIE_GEN4' UNION ALL
  SELECT 'SSD-KIN-NV3-1TB', 'FORM_FACTOR', 'M2_2280' UNION ALL
  SELECT 'SSD-KIN-NV3-1TB', 'CAPACITY_GB', '1000' UNION ALL
  SELECT 'SSD-KIN-NV3-1TB', 'DRIVE_TYPE', 'SSD_NVME' UNION ALL
  SELECT 'SSD-KIN-NV3-1TB', 'READ_SPEED', '6000 MB/S' UNION ALL
  SELECT 'SSD-KIN-NV3-1TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'SSD-WD-SN580-1TB', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'SSD-WD-SN580-1TB', 'PCIE_GEN', 'PCIE_GEN4' UNION ALL
  SELECT 'SSD-WD-SN580-1TB', 'FORM_FACTOR', 'M2_2280' UNION ALL
  SELECT 'SSD-WD-SN580-1TB', 'CAPACITY_GB', '1000' UNION ALL
  SELECT 'SSD-WD-SN580-1TB', 'DRIVE_TYPE', 'SSD_NVME' UNION ALL
  SELECT 'SSD-WD-SN580-1TB', 'READ_SPEED', '4150 MB/S' UNION ALL
  SELECT 'SSD-WD-SN580-1TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'SSD-KIN-KC3000-1TB', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'SSD-KIN-KC3000-1TB', 'PCIE_GEN', 'PCIE_GEN4' UNION ALL
  SELECT 'SSD-KIN-KC3000-1TB', 'FORM_FACTOR', 'M2_2280' UNION ALL
  SELECT 'SSD-KIN-KC3000-1TB', 'CAPACITY_GB', '1000' UNION ALL
  SELECT 'SSD-KIN-KC3000-1TB', 'DRIVE_TYPE', 'SSD_NVME' UNION ALL
  SELECT 'SSD-KIN-KC3000-1TB', 'READ_SPEED', '7000 MB/S' UNION ALL
  SELECT 'SSD-KIN-KC3000-1TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'SSD-SAM-990PRO-1TB', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'SSD-SAM-990PRO-1TB', 'PCIE_GEN', 'PCIE_GEN4' UNION ALL
  SELECT 'SSD-SAM-990PRO-1TB', 'FORM_FACTOR', 'M2_2280' UNION ALL
  SELECT 'SSD-SAM-990PRO-1TB', 'CAPACITY_GB', '1000' UNION ALL
  SELECT 'SSD-SAM-990PRO-1TB', 'DRIVE_TYPE', 'SSD_NVME' UNION ALL
  SELECT 'SSD-SAM-990PRO-1TB', 'READ_SPEED', '7450 MB/S' UNION ALL
  SELECT 'SSD-SAM-990PRO-1TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'SSD-WD-SN850X-2TB', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'SSD-WD-SN850X-2TB', 'PCIE_GEN', 'PCIE_GEN4' UNION ALL
  SELECT 'SSD-WD-SN850X-2TB', 'FORM_FACTOR', 'M2_2280' UNION ALL
  SELECT 'SSD-WD-SN850X-2TB', 'CAPACITY_GB', '2000' UNION ALL
  SELECT 'SSD-WD-SN850X-2TB', 'DRIVE_TYPE', 'SSD_NVME' UNION ALL
  SELECT 'SSD-WD-SN850X-2TB', 'READ_SPEED', '7300 MB/S' UNION ALL
  SELECT 'SSD-WD-SN850X-2TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'SSD-SAM-990PRO-2TB', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'SSD-SAM-990PRO-2TB', 'PCIE_GEN', 'PCIE_GEN4' UNION ALL
  SELECT 'SSD-SAM-990PRO-2TB', 'FORM_FACTOR', 'M2_2280' UNION ALL
  SELECT 'SSD-SAM-990PRO-2TB', 'CAPACITY_GB', '2000' UNION ALL
  SELECT 'SSD-SAM-990PRO-2TB', 'DRIVE_TYPE', 'SSD_NVME' UNION ALL
  SELECT 'SSD-SAM-990PRO-2TB', 'READ_SPEED', '7450 MB/S' UNION ALL
  SELECT 'SSD-SAM-990PRO-2TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'SSD-CRU-T705-2TB', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'SSD-CRU-T705-2TB', 'PCIE_GEN', 'PCIE_GEN5' UNION ALL
  SELECT 'SSD-CRU-T705-2TB', 'FORM_FACTOR', 'M2_2280' UNION ALL
  SELECT 'SSD-CRU-T705-2TB', 'CAPACITY_GB', '2000' UNION ALL
  SELECT 'SSD-CRU-T705-2TB', 'DRIVE_TYPE', 'SSD_NVME' UNION ALL
  SELECT 'SSD-CRU-T705-2TB', 'READ_SPEED', '14500 MB/S' UNION ALL
  SELECT 'SSD-CRU-T705-2TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'SSD-SAM-870EVO-1TB', 'STORAGE_INTERFACE', 'SATA' UNION ALL
  SELECT 'SSD-SAM-870EVO-1TB', 'PCIE_GEN', 'SATA_III' UNION ALL
  SELECT 'SSD-SAM-870EVO-1TB', 'FORM_FACTOR', '2_5_INCH' UNION ALL
  SELECT 'SSD-SAM-870EVO-1TB', 'CAPACITY_GB', '1000' UNION ALL
  SELECT 'SSD-SAM-870EVO-1TB', 'DRIVE_TYPE', 'SSD_SATA' UNION ALL
  SELECT 'SSD-SAM-870EVO-1TB', 'READ_SPEED', '560 MB/S' UNION ALL
  SELECT 'SSD-SAM-870EVO-1TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'HDD-SEA-BARR-2TB', 'STORAGE_INTERFACE', 'SATA' UNION ALL
  SELECT 'HDD-SEA-BARR-2TB', 'PCIE_GEN', 'SATA_III' UNION ALL
  SELECT 'HDD-SEA-BARR-2TB', 'FORM_FACTOR', '3_5_INCH' UNION ALL
  SELECT 'HDD-SEA-BARR-2TB', 'CAPACITY_GB', '2000' UNION ALL
  SELECT 'HDD-SEA-BARR-2TB', 'DRIVE_TYPE', 'HDD' UNION ALL
  SELECT 'HDD-SEA-BARR-2TB', 'RPM', '7200' UNION ALL
  SELECT 'HDD-SEA-BARR-2TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'HDD-WD-BLUE-4TB', 'STORAGE_INTERFACE', 'SATA' UNION ALL
  SELECT 'HDD-WD-BLUE-4TB', 'PCIE_GEN', 'SATA_III' UNION ALL
  SELECT 'HDD-WD-BLUE-4TB', 'FORM_FACTOR', '3_5_INCH' UNION ALL
  SELECT 'HDD-WD-BLUE-4TB', 'CAPACITY_GB', '4000' UNION ALL
  SELECT 'HDD-WD-BLUE-4TB', 'DRIVE_TYPE', 'HDD' UNION ALL
  SELECT 'HDD-WD-BLUE-4TB', 'RPM', '5400' UNION ALL
  SELECT 'HDD-WD-BLUE-4TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  -- ------------------------- PSU (10) -------------------------
  SELECT 'PSU-CM-MWE650-V3', 'WATTAGE', '650' UNION ALL
  SELECT 'PSU-CM-MWE650-V3', 'EFFICIENCY', '80_PLUS_BRONZE' UNION ALL
  SELECT 'PSU-CM-MWE650-V3', 'ATX_STANDARD', 'ATX3_1' UNION ALL
  SELECT 'PSU-CM-MWE650-V3', 'MODULAR', 'NON_MODULAR' UNION ALL
  SELECT 'PSU-CM-MWE650-V3', 'POWER_CONNECTOR', '2X_8PIN' UNION ALL
  SELECT 'PSU-CM-MWE650-V3', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-COR-CX650', 'WATTAGE', '650' UNION ALL
  SELECT 'PSU-COR-CX650', 'EFFICIENCY', '80_PLUS_BRONZE' UNION ALL
  SELECT 'PSU-COR-CX650', 'ATX_STANDARD', 'ATX2_4' UNION ALL
  SELECT 'PSU-COR-CX650', 'MODULAR', 'NON_MODULAR' UNION ALL
  SELECT 'PSU-COR-CX650', 'POWER_CONNECTOR', '2X_8PIN' UNION ALL
  SELECT 'PSU-COR-CX650', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-DC-PL650D', 'WATTAGE', '650' UNION ALL
  SELECT 'PSU-DC-PL650D', 'EFFICIENCY', '80_PLUS_BRONZE' UNION ALL
  SELECT 'PSU-DC-PL650D', 'ATX_STANDARD', 'ATX3_0' UNION ALL
  SELECT 'PSU-DC-PL650D', 'MODULAR', 'NON_MODULAR' UNION ALL
  SELECT 'PSU-DC-PL650D', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'PSU-DC-PL650D', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-MSI-A750GL', 'WATTAGE', '750' UNION ALL
  SELECT 'PSU-MSI-A750GL', 'EFFICIENCY', '80_PLUS_GOLD' UNION ALL
  SELECT 'PSU-MSI-A750GL', 'ATX_STANDARD', 'ATX3_0' UNION ALL
  SELECT 'PSU-MSI-A750GL', 'MODULAR', 'FULL_MODULAR' UNION ALL
  SELECT 'PSU-MSI-A750GL', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'PSU-MSI-A750GL', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-SEA-CGX750', 'WATTAGE', '750' UNION ALL
  SELECT 'PSU-SEA-CGX750', 'EFFICIENCY', '80_PLUS_GOLD' UNION ALL
  SELECT 'PSU-SEA-CGX750', 'ATX_STANDARD', 'ATX3_1' UNION ALL
  SELECT 'PSU-SEA-CGX750', 'MODULAR', 'FULL_MODULAR' UNION ALL
  SELECT 'PSU-SEA-CGX750', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'PSU-SEA-CGX750', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-MSI-A850GL', 'WATTAGE', '850' UNION ALL
  SELECT 'PSU-MSI-A850GL', 'EFFICIENCY', '80_PLUS_GOLD' UNION ALL
  SELECT 'PSU-MSI-A850GL', 'ATX_STANDARD', 'ATX3_0' UNION ALL
  SELECT 'PSU-MSI-A850GL', 'MODULAR', 'FULL_MODULAR' UNION ALL
  SELECT 'PSU-MSI-A850GL', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'PSU-MSI-A850GL', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-COR-RM850E-31', 'WATTAGE', '850' UNION ALL
  SELECT 'PSU-COR-RM850E-31', 'EFFICIENCY', '80_PLUS_GOLD' UNION ALL
  SELECT 'PSU-COR-RM850E-31', 'ATX_STANDARD', 'ATX3_1' UNION ALL
  SELECT 'PSU-COR-RM850E-31', 'MODULAR', 'FULL_MODULAR' UNION ALL
  SELECT 'PSU-COR-RM850E-31', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'PSU-COR-RM850E-31', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-CM-GX850-31', 'WATTAGE', '850' UNION ALL
  SELECT 'PSU-CM-GX850-31', 'EFFICIENCY', '80_PLUS_GOLD' UNION ALL
  SELECT 'PSU-CM-GX850-31', 'ATX_STANDARD', 'ATX3_1' UNION ALL
  SELECT 'PSU-CM-GX850-31', 'MODULAR', 'FULL_MODULAR' UNION ALL
  SELECT 'PSU-CM-GX850-31', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'PSU-CM-GX850-31', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-COR-RM1000E-31', 'WATTAGE', '1000' UNION ALL
  SELECT 'PSU-COR-RM1000E-31', 'EFFICIENCY', '80_PLUS_GOLD' UNION ALL
  SELECT 'PSU-COR-RM1000E-31', 'ATX_STANDARD', 'ATX3_1' UNION ALL
  SELECT 'PSU-COR-RM1000E-31', 'MODULAR', 'FULL_MODULAR' UNION ALL
  SELECT 'PSU-COR-RM1000E-31', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'PSU-COR-RM1000E-31', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-SEA-VGX1000', 'WATTAGE', '1000' UNION ALL
  SELECT 'PSU-SEA-VGX1000', 'EFFICIENCY', '80_PLUS_GOLD' UNION ALL
  SELECT 'PSU-SEA-VGX1000', 'ATX_STANDARD', 'ATX3_1' UNION ALL
  SELECT 'PSU-SEA-VGX1000', 'MODULAR', 'FULL_MODULAR' UNION ALL
  SELECT 'PSU-SEA-VGX1000', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'PSU-SEA-VGX1000', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  -- ------------------------- CASE (10) -------------------------
  SELECT 'CASE-MON-AIR100L', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-MON-AIR100L', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-MON-AIR100L', 'MAX_FORM_FACTOR_TIER', '2' UNION ALL
  SELECT 'CASE-MON-AIR100L', 'MAX_GPU_LENGTH_MM', '330' UNION ALL
  SELECT 'CASE-MON-AIR100L', 'MAX_COOLER_HEIGHT_MM', '161' UNION ALL
  SELECT 'CASE-MON-AIR100L', 'MAX_RADIATOR_MM', '240' UNION ALL
  SELECT 'CASE-MON-AIR100L', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-MON-AIR100L', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-ASU-AP201-TG', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-ASU-AP201-TG', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-ASU-AP201-TG', 'MAX_FORM_FACTOR_TIER', '2' UNION ALL
  SELECT 'CASE-ASU-AP201-TG', 'MAX_GPU_LENGTH_MM', '338' UNION ALL
  SELECT 'CASE-ASU-AP201-TG', 'MAX_COOLER_HEIGHT_MM', '170' UNION ALL
  SELECT 'CASE-ASU-AP201-TG', 'MAX_RADIATOR_MM', '360' UNION ALL
  SELECT 'CASE-ASU-AP201-TG', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-ASU-AP201-TG', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-CM-NR200P', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-CM-NR200P', 'MAX_FORM_FACTOR_TIER', '1' UNION ALL
  SELECT 'CASE-CM-NR200P', 'MAX_GPU_LENGTH_MM', '330' UNION ALL
  SELECT 'CASE-CM-NR200P', 'MAX_COOLER_HEIGHT_MM', '155' UNION ALL
  SELECT 'CASE-CM-NR200P', 'MAX_RADIATOR_MM', '280' UNION ALL
  SELECT 'CASE-CM-NR200P', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-CM-NR200P', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-MON-AIR903MAX', 'SUPPORTED_FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'CASE-MON-AIR903MAX', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-MON-AIR903MAX', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-MON-AIR903MAX', 'MAX_FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'CASE-MON-AIR903MAX', 'MAX_GPU_LENGTH_MM', '400' UNION ALL
  SELECT 'CASE-MON-AIR903MAX', 'MAX_COOLER_HEIGHT_MM', '180' UNION ALL
  SELECT 'CASE-MON-AIR903MAX', 'MAX_RADIATOR_MM', '360' UNION ALL
  SELECT 'CASE-MON-AIR903MAX', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-MON-AIR903MAX', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-COR-4000D-AIR', 'SUPPORTED_FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'CASE-COR-4000D-AIR', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-COR-4000D-AIR', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-COR-4000D-AIR', 'MAX_FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'CASE-COR-4000D-AIR', 'MAX_GPU_LENGTH_MM', '360' UNION ALL
  SELECT 'CASE-COR-4000D-AIR', 'MAX_COOLER_HEIGHT_MM', '170' UNION ALL
  SELECT 'CASE-COR-4000D-AIR', 'MAX_RADIATOR_MM', '360' UNION ALL
  SELECT 'CASE-COR-4000D-AIR', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-COR-4000D-AIR', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-NZXT-H5-FLOW', 'SUPPORTED_FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'CASE-NZXT-H5-FLOW', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-NZXT-H5-FLOW', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-NZXT-H5-FLOW', 'MAX_FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'CASE-NZXT-H5-FLOW', 'MAX_GPU_LENGTH_MM', '365' UNION ALL
  SELECT 'CASE-NZXT-H5-FLOW', 'MAX_COOLER_HEIGHT_MM', '165' UNION ALL
  SELECT 'CASE-NZXT-H5-FLOW', 'MAX_RADIATOR_MM', '280' UNION ALL
  SELECT 'CASE-NZXT-H5-FLOW', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-NZXT-H5-FLOW', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-LL-LC216-BK', 'SUPPORTED_FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'CASE-LL-LC216-BK', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-LL-LC216-BK', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-LL-LC216-BK', 'MAX_FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'CASE-LL-LC216-BK', 'MAX_GPU_LENGTH_MM', '392' UNION ALL
  SELECT 'CASE-LL-LC216-BK', 'MAX_COOLER_HEIGHT_MM', '180' UNION ALL
  SELECT 'CASE-LL-LC216-BK', 'MAX_RADIATOR_MM', '360' UNION ALL
  SELECT 'CASE-LL-LC216-BK', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-LL-LC216-BK', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-NZXT-H7-FLOW', 'SUPPORTED_FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'CASE-NZXT-H7-FLOW', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-NZXT-H7-FLOW', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-NZXT-H7-FLOW', 'MAX_FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'CASE-NZXT-H7-FLOW', 'MAX_GPU_LENGTH_MM', '400' UNION ALL
  SELECT 'CASE-NZXT-H7-FLOW', 'MAX_COOLER_HEIGHT_MM', '185' UNION ALL
  SELECT 'CASE-NZXT-H7-FLOW', 'MAX_RADIATOR_MM', '360' UNION ALL
  SELECT 'CASE-NZXT-H7-FLOW', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-NZXT-H7-FLOW', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-COR-5000D-AIR', 'SUPPORTED_FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'CASE-COR-5000D-AIR', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-COR-5000D-AIR', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-COR-5000D-AIR', 'MAX_FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'CASE-COR-5000D-AIR', 'MAX_GPU_LENGTH_MM', '400' UNION ALL
  SELECT 'CASE-COR-5000D-AIR', 'MAX_COOLER_HEIGHT_MM', '170' UNION ALL
  SELECT 'CASE-COR-5000D-AIR', 'MAX_RADIATOR_MM', '360' UNION ALL
  SELECT 'CASE-COR-5000D-AIR', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-COR-5000D-AIR', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-NZXT-H9-FLOW', 'SUPPORTED_FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'CASE-NZXT-H9-FLOW', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-NZXT-H9-FLOW', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-NZXT-H9-FLOW', 'MAX_FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'CASE-NZXT-H9-FLOW', 'MAX_GPU_LENGTH_MM', '435' UNION ALL
  SELECT 'CASE-NZXT-H9-FLOW', 'MAX_COOLER_HEIGHT_MM', '165' UNION ALL
  SELECT 'CASE-NZXT-H9-FLOW', 'MAX_RADIATOR_MM', '360' UNION ALL
  SELECT 'CASE-NZXT-H9-FLOW', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-NZXT-H9-FLOW', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  -- ------------------------- COOLER (10) -------------------------
  SELECT 'CLR-TR-AX120RSE', 'COOLER_TYPE', 'AIR' UNION ALL
  SELECT 'CLR-TR-AX120RSE', 'HEIGHT_MM', '148' UNION ALL
  SELECT 'CLR-TR-AX120RSE', 'MAX_TDP', '225' UNION ALL
  SELECT 'CLR-TR-AX120RSE', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-TR-AX120RSE', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-TR-AX120RSE', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-TR-AX120RSE', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-TR-AX120RSE', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-DC-AK400', 'COOLER_TYPE', 'AIR' UNION ALL
  SELECT 'CLR-DC-AK400', 'HEIGHT_MM', '155' UNION ALL
  SELECT 'CLR-DC-AK400', 'MAX_TDP', '220' UNION ALL
  SELECT 'CLR-DC-AK400', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-DC-AK400', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-DC-AK400', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-DC-AK400', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-DC-AK400', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-TR-PA120SE', 'COOLER_TYPE', 'AIR' UNION ALL
  SELECT 'CLR-TR-PA120SE', 'HEIGHT_MM', '155' UNION ALL
  SELECT 'CLR-TR-PA120SE', 'MAX_TDP', '260' UNION ALL
  SELECT 'CLR-TR-PA120SE', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-TR-PA120SE', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-TR-PA120SE', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-TR-PA120SE', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-TR-PA120SE', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-DC-AK620', 'COOLER_TYPE', 'AIR' UNION ALL
  SELECT 'CLR-DC-AK620', 'HEIGHT_MM', '160' UNION ALL
  SELECT 'CLR-DC-AK620', 'MAX_TDP', '260' UNION ALL
  SELECT 'CLR-DC-AK620', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-DC-AK620', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-DC-AK620', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-DC-AK620', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-DC-AK620', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-NOC-NHD15-BK', 'COOLER_TYPE', 'AIR' UNION ALL
  SELECT 'CLR-NOC-NHD15-BK', 'HEIGHT_MM', '165' UNION ALL
  SELECT 'CLR-NOC-NHD15-BK', 'MAX_TDP', '280' UNION ALL
  SELECT 'CLR-NOC-NHD15-BK', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-NOC-NHD15-BK', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-NOC-NHD15-BK', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-NOC-NHD15-BK', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-NOC-NHD15-BK', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-TR-AE240-V3', 'COOLER_TYPE', 'AIO_LIQUID' UNION ALL
  SELECT 'CLR-TR-AE240-V3', 'RADIATOR_MM', '240' UNION ALL
  SELECT 'CLR-TR-AE240-V3', 'MAX_TDP', '260' UNION ALL
  SELECT 'CLR-TR-AE240-V3', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-TR-AE240-V3', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-TR-AE240-V3', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-TR-AE240-V3', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-TR-AE240-V3', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-COR-NAUT240', 'COOLER_TYPE', 'AIO_LIQUID' UNION ALL
  SELECT 'CLR-COR-NAUT240', 'RADIATOR_MM', '240' UNION ALL
  SELECT 'CLR-COR-NAUT240', 'MAX_TDP', '280' UNION ALL
  SELECT 'CLR-COR-NAUT240', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-COR-NAUT240', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-COR-NAUT240', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-COR-NAUT240', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-COR-NAUT240', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-TR-FN360-BK', 'COOLER_TYPE', 'AIO_LIQUID' UNION ALL
  SELECT 'CLR-TR-FN360-BK', 'RADIATOR_MM', '360' UNION ALL
  SELECT 'CLR-TR-FN360-BK', 'MAX_TDP', '300' UNION ALL
  SELECT 'CLR-TR-FN360-BK', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-TR-FN360-BK', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-TR-FN360-BK', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-TR-FN360-BK', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-TR-FN360-BK', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-ARC-LF3-360', 'COOLER_TYPE', 'AIO_LIQUID' UNION ALL
  SELECT 'CLR-ARC-LF3-360', 'RADIATOR_MM', '360' UNION ALL
  SELECT 'CLR-ARC-LF3-360', 'MAX_TDP', '320' UNION ALL
  SELECT 'CLR-ARC-LF3-360', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-ARC-LF3-360', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-ARC-LF3-360', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-ARC-LF3-360', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-ARC-LF3-360', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-NZXT-KR360-RGB', 'COOLER_TYPE', 'AIO_LIQUID' UNION ALL
  SELECT 'CLR-NZXT-KR360-RGB', 'RADIATOR_MM', '360' UNION ALL
  SELECT 'CLR-NZXT-KR360-RGB', 'MAX_TDP', '320' UNION ALL
  SELECT 'CLR-NZXT-KR360-RGB', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-NZXT-KR360-RGB', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-NZXT-KR360-RGB', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-NZXT-KR360-RGB', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-NZXT-KR360-RGB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  -- ------------------------- MONITOR (10 — BUILD_ELIGIBLE=NO) -------------------------
  SELECT 'MON-MSI-G244FE2', 'SIZE_INCH', '24' UNION ALL
  SELECT 'MON-MSI-G244FE2', 'RESOLUTION', '1920X1080' UNION ALL
  SELECT 'MON-MSI-G244FE2', 'REFRESH_RATE', '180HZ' UNION ALL
  SELECT 'MON-MSI-G244FE2', 'PANEL', 'RAPID_IPS' UNION ALL
  SELECT 'MON-MSI-G244FE2', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-ASU-VG249Q3A', 'SIZE_INCH', '24' UNION ALL
  SELECT 'MON-ASU-VG249Q3A', 'RESOLUTION', '1920X1080' UNION ALL
  SELECT 'MON-ASU-VG249Q3A', 'REFRESH_RATE', '180HZ' UNION ALL
  SELECT 'MON-ASU-VG249Q3A', 'PANEL', 'FAST_IPS' UNION ALL
  SELECT 'MON-ASU-VG249Q3A', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-LG-24GS65F', 'SIZE_INCH', '24' UNION ALL
  SELECT 'MON-LG-24GS65F', 'RESOLUTION', '1920X1080' UNION ALL
  SELECT 'MON-LG-24GS65F', 'REFRESH_RATE', '180HZ' UNION ALL
  SELECT 'MON-LG-24GS65F', 'PANEL', 'IPS' UNION ALL
  SELECT 'MON-LG-24GS65F', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-DEL-U2424H', 'SIZE_INCH', '24' UNION ALL
  SELECT 'MON-DEL-U2424H', 'RESOLUTION', '1920X1080' UNION ALL
  SELECT 'MON-DEL-U2424H', 'REFRESH_RATE', '120HZ' UNION ALL
  SELECT 'MON-DEL-U2424H', 'PANEL', 'IPS' UNION ALL
  SELECT 'MON-DEL-U2424H', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-MSI-G274QPFE2', 'SIZE_INCH', '27' UNION ALL
  SELECT 'MON-MSI-G274QPFE2', 'RESOLUTION', '2560X1440' UNION ALL
  SELECT 'MON-MSI-G274QPFE2', 'REFRESH_RATE', '180HZ' UNION ALL
  SELECT 'MON-MSI-G274QPFE2', 'PANEL', 'RAPID_IPS' UNION ALL
  SELECT 'MON-MSI-G274QPFE2', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-ASU-VG27AQ3A', 'SIZE_INCH', '27' UNION ALL
  SELECT 'MON-ASU-VG27AQ3A', 'RESOLUTION', '2560X1440' UNION ALL
  SELECT 'MON-ASU-VG27AQ3A', 'REFRESH_RATE', '180HZ' UNION ALL
  SELECT 'MON-ASU-VG27AQ3A', 'PANEL', 'FAST_IPS' UNION ALL
  SELECT 'MON-ASU-VG27AQ3A', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-GB-M27Q', 'SIZE_INCH', '27' UNION ALL
  SELECT 'MON-GB-M27Q', 'RESOLUTION', '2560X1440' UNION ALL
  SELECT 'MON-GB-M27Q', 'REFRESH_RATE', '170HZ' UNION ALL
  SELECT 'MON-GB-M27Q', 'PANEL', 'SS_IPS' UNION ALL
  SELECT 'MON-GB-M27Q', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-LG-27GS75QB', 'SIZE_INCH', '27' UNION ALL
  SELECT 'MON-LG-27GS75QB', 'RESOLUTION', '2560X1440' UNION ALL
  SELECT 'MON-LG-27GS75QB', 'REFRESH_RATE', '200HZ' UNION ALL
  SELECT 'MON-LG-27GS75QB', 'PANEL', 'IPS' UNION ALL
  SELECT 'MON-LG-27GS75QB', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-LG-32GS75Q', 'SIZE_INCH', '31.5' UNION ALL
  SELECT 'MON-LG-32GS75Q', 'RESOLUTION', '2560X1440' UNION ALL
  SELECT 'MON-LG-32GS75Q', 'REFRESH_RATE', '180HZ' UNION ALL
  SELECT 'MON-LG-32GS75Q', 'PANEL', 'IPS' UNION ALL
  SELECT 'MON-LG-32GS75Q', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-DEL-U2724D', 'SIZE_INCH', '27' UNION ALL
  SELECT 'MON-DEL-U2724D', 'RESOLUTION', '2560X1440' UNION ALL
  SELECT 'MON-DEL-U2724D', 'REFRESH_RATE', '120HZ' UNION ALL
  SELECT 'MON-DEL-U2724D', 'PANEL', 'IPS_BLACK' UNION ALL
  SELECT 'MON-DEL-U2724D', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  -- ------------------------- ACCESSORY (10 — BUILD_ELIGIBLE=NO) -------------------------
  SELECT 'ACC-AULA-F75-BK', 'LAYOUT', '75_PERCENT' UNION ALL
  SELECT 'ACC-AULA-F75-BK', 'CONNECTION', '3_MODE_WIRELESS' UNION ALL
  SELECT 'ACC-AULA-F75-BK', 'SWITCH', 'REAPER_LINEAR' UNION ALL
  SELECT 'ACC-AULA-F75-BK', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-KEY-K2PRO', 'LAYOUT', '75_PERCENT' UNION ALL
  SELECT 'ACC-KEY-K2PRO', 'CONNECTION', 'BLUETOOTH_USBC' UNION ALL
  SELECT 'ACC-KEY-K2PRO', 'SWITCH', 'KEYCHRON_K_PRO' UNION ALL
  SELECT 'ACC-KEY-K2PRO', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-KEY-K8PRO', 'LAYOUT', 'TKL_80' UNION ALL
  SELECT 'ACC-KEY-K8PRO', 'CONNECTION', 'BLUETOOTH_USBC' UNION ALL
  SELECT 'ACC-KEY-K8PRO', 'SWITCH', 'KEYCHRON_K_PRO' UNION ALL
  SELECT 'ACC-KEY-K8PRO', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-LOG-GPROXTKL', 'LAYOUT', 'TKL_80' UNION ALL
  SELECT 'ACC-LOG-GPROXTKL', 'CONNECTION', 'LIGHTSPEED_WIRELESS' UNION ALL
  SELECT 'ACC-LOG-GPROXTKL', 'SWITCH', 'GX_TACTILE' UNION ALL
  SELECT 'ACC-LOG-GPROXTKL', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-LOG-G102-BK', 'CONNECTION', 'USB_WIRED' UNION ALL
  SELECT 'ACC-LOG-G102-BK', 'WEIGHT_G', '85' UNION ALL
  SELECT 'ACC-LOG-G102-BK', 'SENSOR', '8000_DPI' UNION ALL
  SELECT 'ACC-LOG-G102-BK', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-LOG-G304-BK', 'CONNECTION', 'LIGHTSPEED_2_4GHZ' UNION ALL
  SELECT 'ACC-LOG-G304-BK', 'WEIGHT_G', '99' UNION ALL
  SELECT 'ACC-LOG-G304-BK', 'SENSOR', 'HERO_12K' UNION ALL
  SELECT 'ACC-LOG-G304-BK', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-RAZ-DAV3', 'CONNECTION', 'USB_WIRED_8KHZ' UNION ALL
  SELECT 'ACC-RAZ-DAV3', 'WEIGHT_G', '59' UNION ALL
  SELECT 'ACC-RAZ-DAV3', 'SENSOR', 'FOCUS_PRO_30K' UNION ALL
  SELECT 'ACC-RAZ-DAV3', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-LOG-GPXSL2', 'CONNECTION', 'LIGHTSPEED_WIRELESS' UNION ALL
  SELECT 'ACC-LOG-GPXSL2', 'WEIGHT_G', '60' UNION ALL
  SELECT 'ACC-LOG-GPXSL2', 'SENSOR', 'HERO_2_44K' UNION ALL
  SELECT 'ACC-LOG-GPXSL2', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-LOG-GPROX2-HS', 'CONNECTION', 'LIGHTSPEED_BT_3_5MM' UNION ALL
  SELECT 'ACC-LOG-GPROX2-HS', 'DRIVER', 'GRAPHENE_50MM' UNION ALL
  SELECT 'ACC-LOG-GPROX2-HS', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-COR-MM300P', 'SIZE', '930X300X3MM' UNION ALL
  SELECT 'ACC-COR-MM300P', 'MATERIAL', 'WATER_RESISTANT_CLOTH' UNION ALL
  SELECT 'ACC-COR-MM300P', 'BUILD_ELIGIBLE', 'NO'
) s ON p.sku = s.sku
ON DUPLICATE KEY UPDATE spec_value = VALUES(spec_value);

SET FOREIGN_KEY_CHECKS = 1;
