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
}

$catCount = (int)$pdo->query("SELECT COUNT(*) FROM categories")->fetchColumn();
$prodCount = (int)$pdo->query("SELECT COUNT(*) FROM products")->fetchColumn();
$orderCount = (int)$pdo->query("SELECT COUNT(*) FROM orders")->fetchColumn();
$ruleCount = (int)$pdo->query("SELECT COUNT(*) FROM compatibility_rules")->fetchColumn();
echo "[migrate] HIỆN TRẠNG: {$catCount} danh mục, {$ruleCount} quy tắc tương thích, {$prodCount} sản phẩm, {$orderCount} đơn hàng.\n";
