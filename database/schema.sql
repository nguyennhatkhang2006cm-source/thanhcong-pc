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
