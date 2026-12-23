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
            PDO::MYSQL_ATTR_INIT_COMMAND => "SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci",
        ];

        // Hỗ trợ kết nối SSL tới Cloud DB (Aiven, TiDB Cloud, PlanetScale, Azure...)
        if ($sslCa !== '' && is_file($sslCa)) {
            $options[PDO::MYSQL_ATTR_SSL_CA] = $sslCa;
            $options[PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT] = true;
        } elseif ($sslMode === 'required' || $sslMode === 'verify_ca') {
            $options[PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT] = false;
            $systemCa = '/etc/ssl/certs/ca-certificates.crt';
            if (is_file($systemCa)) {
                $options[PDO::MYSQL_ATTR_SSL_CA] = $systemCa;
            }
        }

        try {
            self::$instance = new PDO($dsn, $user, $pass, $options);
        } catch (PDOException $e) {
            error_log('[DB_ERROR] ' . $e->getMessage());
            $debug = !empty($GLOBALS['APP_CONFIG']['debug']);
            throw new RuntimeException(
                $debug
                    ? 'Không thể kết nối cơ sở dữ liệu: ' . $e->getMessage()
                    : 'Không thể kết nối cơ sở dữ liệu. Vui lòng kiểm tra cấu hình môi trường.'
            );
        }

        return self::$instance;
    }
}
