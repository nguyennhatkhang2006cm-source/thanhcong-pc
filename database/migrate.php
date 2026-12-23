<?php
/**
 * Script migrate & seed tự động an toàn (idempotent) cho môi trường Cloud (Docker / Render / Railway).
 * Chạy: php database/migrate.php [--force]
 */
declare(strict_types=1);

require_once __DIR__ . '/../backend/bootstrap.php';

use App\Core\Database;

$force = in_array('--force', $argv, true);
$pdo = Database::getConnection();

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
