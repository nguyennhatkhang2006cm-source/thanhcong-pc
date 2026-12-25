<?php
declare(strict_types=1);

namespace App\Core;

use PDO;
use PDOException;
use RuntimeException;

class Database
{
    private static ?PDO $instance = null;

    public static function getConnection(): PDO
    {
        if (self::$instance instanceof PDO) {
            return self::$instance;
        }

        $cfg = $GLOBALS['APP_CONFIG']['db'] ?? [];
        $host = (string)($cfg['host'] ?? '127.0.0.1');
        $port = (int)($cfg['port'] ?? 3306);
        $name = (string)($cfg['name'] ?? 'thanhcong_pc');
        $user = (string)($cfg['user'] ?? 'root');
        $pass = (string)($cfg['pass'] ?? '');
        $charset = (string)($cfg['charset'] ?? 'utf8mb4');
        $sslCa = (string)($cfg['ssl_ca'] ?? '');
        $sslMode = (string)($cfg['ssl_mode'] ?? 'preferred');

        $dsn = "mysql:host={$host};port={$port};dbname={$name};charset={$charset}";
        $options = [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES   => false,
            PDO::ATTR_TIMEOUT            => 8,
            PDO::MYSQL_ATTR_INIT_COMMAND => "SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci",
        ];

        // Hỗ trợ cả đường dẫn file CA lẫn nội dung PEM dán trực tiếp vào biến môi trường DB_SSL_CA
        if ($sslCa !== '' && str_contains($sslCa, 'BEGIN CERTIFICATE')) {
            $tmpCa = sys_get_temp_dir() . '/thanhcong_db_ca.pem';
            @file_put_contents($tmpCa, $sslCa);
            $sslCa = $tmpCa;
        }

        // Hỗ trợ kết nối SSL tới Cloud DB (Aiven, TiDB Cloud, PlanetScale, Azure...)
        if ($sslCa !== '' && is_file($sslCa)) {
            $options[PDO::MYSQL_ATTR_SSL_CA] = $sslCa;
            $options[PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT] = ($sslMode === 'verify_ca' || $sslMode === 'verify_identity');
        } elseif ($sslMode === 'required' || $sslMode === 'verify_ca' || $sslMode === 'verify_identity') {
            $systemCa = '/etc/ssl/certs/ca-certificates.crt';
            if (is_file($systemCa)) {
                $options[PDO::MYSQL_ATTR_SSL_CA] = $systemCa;
            }
            $options[PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT] = ($sslMode === 'verify_ca' || $sslMode === 'verify_identity');
        }

        try {
            self::$instance = new PDO($dsn, $user, $pass, $options);
            self::$instance->exec("SET time_zone = '+07:00'");
        } catch (PDOException $e) {
            error_log('[DB_ERROR] ' . $e->getMessage());
            $debug = !empty($GLOBALS['APP_CONFIG']['debug']);
            throw new RuntimeException(
                $debug
                    ? 'Không thể kết nối cơ sở dữ liệu: ' . $e->getMessage()
                    : 'Không thể kết nối cơ sở dữ liệu (' . $e->getCode() . '). Vui lòng kiểm tra cấu hình môi trường.'
            );
        }

        return self::$instance;
    }

    private static array $columnCache = [];

    public static function hasColumn(string $table, string $column): bool
    {
        $key = strtolower($table . '.' . $column);
        if (array_key_exists($key, self::$columnCache)) {
            return self::$columnCache[$key];
        }
        try {
            $pdo = self::getConnection();
            $stmt = $pdo->prepare(
                "SELECT 1 FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = ? AND column_name = ? LIMIT 1"
            );
            $stmt->execute([$table, $column]);
            self::$columnCache[$key] = (bool)$stmt->fetchColumn();
        } catch (\Throwable $e) {
            self::$columnCache[$key] = false;
        }
        return self::$columnCache[$key];
    }

    public static function safeDiagnostics(): array
    {
        $cfg = $GLOBALS['APP_CONFIG']['db'] ?? [];
        return [
            'has_database_url' => !empty($cfg['has_url']),
            'host'             => (string)($cfg['host'] ?? ''),
            'port'             => (int)($cfg['port'] ?? 3306),
            'database'         => (string)($cfg['name'] ?? ''),
            'ssl_mode'         => (string)($cfg['ssl_mode'] ?? ''),
        ];
    }
}
