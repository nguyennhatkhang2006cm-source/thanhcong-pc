<?php
/**
 * Script migrate & seed tự động an toàn (idempotent, tương thích ngược) cho Cloud (Render / TiDB Cloud / Railway).
 * Chạy: php database/migrate.php [--force]
 */
declare(strict_types=1);

require_once __DIR__ . '/../backend/bootstrap.php';

use App\Core\Database;

$force = in_array('--force', $argv, true);
try {
    $pdo = Database::getConnection();
} catch (Throwable $e) {
    $cfg = $GLOBALS['APP_CONFIG']['db'] ?? [];
    if (str_contains($e->getMessage(), '1049') || str_contains($e->getMessage(), 'Unknown database')) {
        $dsnNoDb = "mysql:host={$cfg['host']};port={$cfg['port']};charset=utf8mb4";
        $opts = [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION];
        $ca = '/etc/ssl/certs/ca-certificates.crt';
        if (in_array($cfg['ssl_mode'] ?? '', ['required', 'verify_ca', 'verify_identity'], true) && is_file($ca)) {
            $opts[PDO::MYSQL_ATTR_SSL_CA] = $ca;
            $opts[PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT] = false;
        }
        $tmpPdo = new PDO($dsnNoDb, (string)$cfg['user'], (string)$cfg['pass'], $opts);
        $dbNameSafe = str_replace('`', '', (string)$cfg['name']);
        $tmpPdo->exec("CREATE DATABASE IF NOT EXISTS `{$dbNameSafe}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci");
        $pdo = Database::getConnection();
    } else {
        throw $e;
    }
}

$execSqlFile = static function (PDO $pdo, string $path): void {
    if (!is_file($path)) {
        throw new RuntimeException("Không tìm thấy file SQL: $path");
    }
    $sql = file_get_contents($path);
    if ($sql === false) {
        throw new RuntimeException("Không đọc được file SQL: $path");
    }
    $lines = preg_split("/\r\n|\n|\r/", $sql);
    $buffer = '';
    foreach ($lines as $line) {
        $trimmed = trim($line);
        if ($trimmed === '' || str_starts_with($trimmed, '--')) {
            continue;
        }
        $buffer .= $line . "\n";
        if (str_ends_with($trimmed, ';')) {
            $pdo->exec($buffer);
            $buffer = '';
        }
    }
    if (trim($buffer) !== '') {
        $pdo->exec($buffer);
    }
};

$hasRoles = (bool)$pdo->query("SHOW TABLES LIKE 'roles'")->fetchColumn();

if (!$hasRoles || $force) {
    echo "[migrate] Đang khởi tạo toàn bộ cấu trúc bảng từ database/schema.sql...\n";
    $execSqlFile($pdo, __DIR__ . '/schema.sql');
    echo "[migrate] Đang nạp dữ liệu nền sạch từ database/seed.sql...\n";
    $execSqlFile($pdo, __DIR__ . '/seed.sql');
    echo "[migrate] Đang nạp bộ sản phẩm CPU & Mainboard mới từ database/seed_cpu_mainboard_2026.sql...\n";
    $execSqlFile($pdo, __DIR__ . '/seed_cpu_mainboard_2026.sql');
    $pdo->prepare("INSERT IGNORE INTO system_migrations (migration_key) VALUES (?)")
        ->execute(['2026_12_24_seed_cpu_mainboard_2026_v4']);
    echo "[migrate] Đang nạp bộ sản phẩm 8 danh mục còn lại từ database/seed_remaining_8_categories_2026.sql...\n";
    $execSqlFile($pdo, __DIR__ . '/seed_remaining_8_categories_2026.sql');
    $pdo->prepare("INSERT IGNORE INTO system_migrations (migration_key) VALUES (?)")
        ->execute(['2026_12_24_seed_8_categories_2026_v5']);
} else {
    // -----------------------------------------------------------------
    // 1. Nâng cấp schema tương thích ngược (VAT invoice, transfer_content, Chat, SystemMigrations)
    // -----------------------------------------------------------------
    $pdo->exec("
        CREATE TABLE IF NOT EXISTS system_migrations (
            migration_key VARCHAR(120) PRIMARY KEY,
            applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ");

    $pdo->exec("
        CREATE TABLE IF NOT EXISTS chat_messages (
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
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ");

    $orderColsStmt = $pdo->query(
        "SELECT column_name FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'orders'"
    );
    $existingCols = array_flip(array_map('strtolower', $orderColsStmt->fetchAll(PDO::FETCH_COLUMN)));

    $alterCols = [
        'need_vat_invoice'    => "ALTER TABLE orders ADD COLUMN need_vat_invoice TINYINT(1) NOT NULL DEFAULT 0 AFTER total_amount",
        'vat_company_name'    => "ALTER TABLE orders ADD COLUMN vat_company_name VARCHAR(255) NULL AFTER need_vat_invoice",
        'vat_tax_code'        => "ALTER TABLE orders ADD COLUMN vat_tax_code VARCHAR(50) NULL AFTER vat_company_name",
        'vat_company_address' => "ALTER TABLE orders ADD COLUMN vat_company_address VARCHAR(500) NULL AFTER vat_tax_code",
        'vat_email'           => "ALTER TABLE orders ADD COLUMN vat_email VARCHAR(190) NULL AFTER vat_company_address",
        'transfer_content'    => "ALTER TABLE orders ADD COLUMN transfer_content VARCHAR(120) NULL AFTER vat_email",
    ];
    foreach ($alterCols as $col => $ddl) {
        if (!isset($existingCols[$col])) {
            echo "[migrate] Thêm cột {$col} vào bảng orders...\n";
            $pdo->exec($ddl);
        }
    }

    $catColsStmt = $pdo->query(
        "SELECT column_name FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'categories'"
    );
    $existingCatCols = array_flip(array_map('strtolower', $catColsStmt->fetchAll(PDO::FETCH_COLUMN)));
    if (!isset($existingCatCols['parent_id'])) {
        echo "[migrate] Thêm cột parent_id vào bảng categories...\n";
        $pdo->exec("ALTER TABLE categories ADD COLUMN parent_id INT UNSIGNED NULL AFTER category_id");
    }
    $idxParentExists = $pdo->query(
        "SELECT 1 FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'categories' AND index_name = 'idx_categories_parent' LIMIT 1"
    )->fetchColumn();
    if (!$idxParentExists) {
        echo "[migrate] Tạo index idx_categories_parent cho bảng categories...\n";
        $pdo->exec("CREATE INDEX idx_categories_parent ON categories (parent_id)");
    }
    if (!isset($existingCatCols['image_data'])) {
        echo "[migrate] Thêm cột image_data vào bảng categories...\n";
        $pdo->exec("ALTER TABLE categories ADD COLUMN image_data LONGBLOB NULL AFTER image_url");
    }
    if (!isset($existingCatCols['mime_type'])) {
        echo "[migrate] Thêm cột mime_type vào bảng categories...\n";
        $pdo->exec("ALTER TABLE categories ADD COLUMN mime_type VARCHAR(80) NULL AFTER image_data");
    }

    // -----------------------------------------------------------------
    // 2. Migration dọn dẹp dữ liệu 1 lần (chỉ chạy đúng 1 lần trên DB hiện có)
    // -----------------------------------------------------------------
    $cleanKey = '2026_12_23_clean_catalog_orders_and_setup_v2';
    $chkMig = $pdo->prepare("SELECT 1 FROM system_migrations WHERE migration_key = ? LIMIT 1");
    $chkMig->execute([$cleanKey]);

    if (!$chkMig->fetchColumn()) {
        echo "[migrate] Chạy migration dọn dẹp dữ liệu sản phẩm, đơn hàng & tài khoản thường (giữ nguyên danh mục, quy tắc, Admin & demo sạch)...\n";
        $pdo->exec("SET FOREIGN_KEY_CHECKS = 0");
        try {
            $pdo->exec("DELETE FROM cart_details");
            $pdo->exec("DELETE FROM carts");
            $pdo->exec("DELETE FROM payments");
            $pdo->exec("DELETE FROM order_details");
            $pdo->exec("DELETE FROM orders");
            $pdo->exec("DELETE FROM reviews");
            $pdo->exec("DELETE FROM favorites");
            $pdo->exec("DELETE FROM product_specs");
            $pdo->exec("DELETE FROM product_images");
            $pdo->exec("DELETE FROM products");
            $pdo->exec("DELETE FROM chat_messages");

            // Xóa tất cả user thường không phải admin và không phải tài khoản demo khachhang@thanhcongpc.vn
            $pdo->exec(
                "DELETE u FROM users u
                 INNER JOIN roles r ON r.role_id = u.role_id
                 WHERE r.role_name <> 'admin' AND u.email <> 'khachhang@thanhcongpc.vn'"
            );

            // Cập nhật địa chỉ Admin về Cà Mau
            $pdo->prepare("UPDATE users SET address = '6, Hùng Vương, Khóm 5, Thành phố Cà Mau' WHERE email = 'admin@thanhcongpc.vn'")
                ->execute();

            // Đảm bảo tài khoản demo khachhang@thanhcongpc.vn sạch, thông tin chung chung
            $custRoleId = (int)($pdo->query("SELECT role_id FROM roles WHERE role_name = 'customer' LIMIT 1")->fetchColumn() ?: 2);
            $demoStmt = $pdo->prepare("SELECT user_id FROM users WHERE email = 'khachhang@thanhcongpc.vn' LIMIT 1");
            $demoStmt->execute();
            $demoId = $demoStmt->fetchColumn();
            if ($demoId) {
                $pdo->prepare(
                    "UPDATE users SET full_name = 'Nguyen Van A', phone = '', address = 'Khóm 5, Thành phố Cà Mau',
                                      is_locked = 0, remember_token_hash = NULL, remember_expires_at = NULL
                     WHERE user_id = ?"
                )->execute([(int)$demoId]);
            } else {
                $demoHash = '$2y$12$Oc37mbFH/MzyK0kwd.dxoObD4Gvjw/ov9IeiZUaq4mycxQyuIAxR6';
                $pdo->prepare(
                    "INSERT INTO users (role_id, full_name, email, password_hash, phone, address, is_locked, created_at)
                     VALUES (?, 'Nguyen Van A', 'khachhang@thanhcongpc.vn', ?, '', 'Khóm 5, Thành phố Cà Mau', 0, NOW())"
                )->execute([$custRoleId, $demoHash]);
                $demoId = (int)$pdo->lastInsertId();
            }
            $pdo->prepare("INSERT INTO carts (user_id) VALUES (?)")->execute([(int)$demoId]);

            // Reset bộ đếm lượt dùng coupon
            $pdo->exec("UPDATE coupons SET used_count = 0");

            $pdo->prepare("INSERT INTO system_migrations (migration_key) VALUES (?)")->execute([$cleanKey]);
        } finally {
            $pdo->exec("SET FOREIGN_KEY_CHECKS = 1");
        }
        echo "[migrate] Đã dọn dẹp dữ liệu sạch và giữ nguyên 100% danh mục & quy tắc tương thích.\n";
    } else {
        echo "[migrate] Cơ sở dữ liệu đã được nâng cấp và dọn dẹp trước đó (bỏ qua).\n";
    }

    // -----------------------------------------------------------------
    // 3. Nâng cấp tương thích ngược cho Banner & Gợi ý sản phẩm (v3)
    // -----------------------------------------------------------------
    $pdo->exec("
        CREATE TABLE IF NOT EXISTS site_banners (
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
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ");

    $pdo->exec("
        CREATE TABLE IF NOT EXISTS homepage_suggestions (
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
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ");

    $v3Key = '2026_12_24_admin_banners_and_suggestions_v3';
    $chkMig->execute([$v3Key]);
    if (!$chkMig->fetchColumn()) {
        if ((int)$pdo->query("SELECT COUNT(*) FROM site_banners")->fetchColumn() === 0) {
            $pdo->exec("
                INSERT INTO site_banners (banner_id, placement, badge_text, badge_variant, title, subtitle, image_url, overlay_theme, cta_primary_text, cta_primary_link, cta_secondary_text, cta_secondary_link, sort_order, is_active) VALUES
                (1, 'hero_slide', 'Tin học Thành Công • Chính hãng 100%', 'primary', 'Nâng cấp PC chuẩn xác với gợi ý tương thích tự động', 'Hệ thống linh kiện CPU, Mainboard, RAM, VGA, SSD, Nguồn & Case chuẩn hóa thông số. Tự động lọc linh kiện lắp vừa, đủ nguồn, còn hàng ngay trên từng sản phẩm.', 'assets/images/banners/hero-pc.jpg', 'dark', 'Mua sắm linh kiện', 'san-pham', 'Build PC theo ngân sách', 'build-pc', 1, 1),
                (2, 'hero_slide', 'Ưu đãi mùa mua sắm 2026', 'primary', 'Giảm ngay 10% tối đa 1.500.000₫ khi nhập mã THANHCONG10', 'Áp dụng cho đơn linh kiện từ 5.000.000₫. Miễn phí lắp ráp, kiểm tra tương thích và giao hàng nhanh từ 3.000.000₫ toàn quốc.', 'assets/images/banners/hero-build.jpg', 'light-side', 'Thử gợi ý từ Mainboard', 'san-pham?category=mainboard', 'Xem giá khuyến mãi', 'san-pham?sale_only=1', 2, 1),
                (3, 'hero_side', 'Gợi ý tương thích', 'primary', 'Chọn Mainboard → Tự lọc CPU cùng socket & RAM chuẩn DDR4/DDR5', 'Kiểm tra tự động CPU, RAM, SSD, Case & Tản nhiệt còn hàng.', NULL, 'dark', 'Xem danh mục Mainboard →', 'san-pham?category=mainboard', NULL, NULL, 1, 1),
                (4, 'hero_side', 'Kiểm tra nguồn VGA', 'success', 'Chọn VGA → Gợi ý PSU công suất thực đạt chuẩn', 'Đảm bảo an toàn công suất thực trước khi đặt mua.', NULL, 'light', 'Xem danh mục VGA →', 'san-pham?category=vga', NULL, NULL, 2, 1),
                (5, 'mid_banner', 'Tư vấn cấu hình tự động', 'primary', 'Chưa biết phối linh kiện sao cho tương thích?', 'Chỉ cần nhập ngân sách (VD: 25.000.000₫) và chọn nền tảng Intel LGA1700 / AMD AM4 / AM5. Hệ thống tự động đề xuất bộ 8 linh kiện khớp chuẩn 100% còn hàng trong kho.', NULL, 'dark', 'Xây dựng cấu hình ngay', 'build-pc', NULL, NULL, 1, 1)
            ");
        }
        $pdo->prepare("INSERT INTO system_migrations (migration_key) VALUES (?)")->execute([$v3Key]);
        echo "[migrate] Đã bổ sung bảng quản lý banner & gợi ý sản phẩm.\n";
    }

    // -----------------------------------------------------------------
    // 4. Nạp bộ CPU (AM5, LGA1851, ARM tham khảo) & Mainboard 2026 (v4)
    // -----------------------------------------------------------------
    $v4Key = '2026_12_24_seed_cpu_mainboard_2026_v4';
    $chkMig->execute([$v4Key]);
    if (!$chkMig->fetchColumn()) {
        echo "[migrate] Đang nạp danh sách CPU & Mainboard mới 2026 (an toàn không trùng lặp)...\n";
        $execSqlFile($pdo, __DIR__ . '/seed_cpu_mainboard_2026.sql');
        $pdo->prepare("INSERT INTO system_migrations (migration_key) VALUES (?)")->execute([$v4Key]);
        echo "[migrate] Đã nạp xong bộ sản phẩm CPU & Mainboard 2026.\n";
    }

    // -----------------------------------------------------------------
    // 5. Nạp 80 sản phẩm cho 8 danh mục còn lại (v5)
    // -----------------------------------------------------------------
    $v5Key = '2026_12_24_seed_8_categories_2026_v5';
    $chkMig->execute([$v5Key]);
    if (!$chkMig->fetchColumn()) {
        echo "[migrate] Đang nạp 80 sản phẩm chuẩn hóa cho 8 danh mục còn lại (an toàn không trùng lặp)...\n";
        $execSqlFile($pdo, __DIR__ . '/seed_remaining_8_categories_2026.sql');
        $pdo->prepare("INSERT INTO system_migrations (migration_key) VALUES (?)")->execute([$v5Key]);
        echo "[migrate] Đã nạp xong bộ sản phẩm cho đủ 10 danh mục.\n";
    }
}

$catCount = (int)$pdo->query("SELECT COUNT(*) FROM categories")->fetchColumn();
$prodCount = (int)$pdo->query("SELECT COUNT(*) FROM products")->fetchColumn();
$orderCount = (int)$pdo->query("SELECT COUNT(*) FROM orders")->fetchColumn();
$ruleCount = (int)$pdo->query("SELECT COUNT(*) FROM compatibility_rules")->fetchColumn();
echo "[migrate] HIỆN TRẠNG: {$catCount} danh mục, {$ruleCount} quy tắc tương thích, {$prodCount} sản phẩm, {$orderCount} đơn hàng.\n";
