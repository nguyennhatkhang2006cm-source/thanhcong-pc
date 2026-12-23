<?php
/**
 * Script migrate & seed tự động an toàn (idempotent) cho môi trường Cloud (Docker / Render / Railway).
 * Chạy: php database/migrate.php [--force]
 */
declare(strict_types=1);

require_once __DIR__ . '/../backend/bootstrap.php';

use App\Core\Database;

$force = in_array('--force', $argv, true);
try {
    $pdo = Database::getConnection();
} catch (Throwable $e) {
    // Nếu DB chưa tồn tại (SQLSTATE 1049), kết nối không chỉ định dbname để tự tạo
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

// Kiểm tra xem database đã có bảng roles & dữ liệu hay chưa
$hasTables = false;
$hasData = false;
try {
    $stmt = $pdo->query("SHOW TABLES LIKE 'roles'");
    $hasTables = (bool)$stmt->fetchColumn();
    if ($hasTables) {
        $hasData = ((int)$pdo->query("SELECT COUNT(*) FROM products")->fetchColumn()) > 0;
    }
} catch (Throwable $e) {
    $hasTables = false;
}

if ($hasTables && $hasData && !$force) {
    echo "[migrate] Cơ sở dữ liệu đã được khởi tạo đầy đủ (bỏ qua seed). Dùng --force để reset.\n";
    exit(0);
}

$execSqlFile = static function (PDO $pdo, string $path): void {
    if (!is_file($path)) {
        throw new RuntimeException("Không tìm thấy file SQL: $path");
    }
    $sql = file_get_contents($path);
    if ($sql === false) {
        throw new RuntimeException("Không đọc được file SQL: $path");
    }
    // Bỏ comment đơn dòng và thực thi từng câu lệnh kết thúc bằng dấu ;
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

echo "[migrate] Đang import 15 bảng từ database/schema.sql...\n";
$execSqlFile($pdo, __DIR__ . '/schema.sql');
echo "[migrate] Đang import dữ liệu mẫu từ database/seed.sql...\n";
$execSqlFile($pdo, __DIR__ . '/seed.sql');

$tableCount = (int)$pdo->query("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE()")->fetchColumn();
$productCount = (int)$pdo->query("SELECT COUNT(*) FROM products")->fetchColumn();
$ruleCount = (int)$pdo->query("SELECT COUNT(*) FROM compatibility_rules")->fetchColumn();
echo "[migrate] HOÀN TẤT: {$tableCount} bảng, {$productCount} sản phẩm, {$ruleCount} quy tắc tương thích.\n";
