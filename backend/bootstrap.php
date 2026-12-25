<?php
declare(strict_types=1);

// Định nghĩa hằng đường dẫn gốc dự án
if (!defined('BASE_PATH')) {
    define('BASE_PATH', dirname(__DIR__));
}

// Đọc file .env nhẹ (không ghi đè biến môi trường hệ thống từ cloud host như Render/Railway)
$envFile = BASE_PATH . '/.env';
if (is_file($envFile) && is_readable($envFile)) {
    $lines = file($envFile, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) ?: [];
    foreach ($lines as $line) {
        $trimmed = trim($line);
        if ($trimmed === '' || str_starts_with($trimmed, '#') || !str_contains($trimmed, '=')) {
            continue;
        }
        [$k, $v] = explode('=', $trimmed, 2);
        $key = trim($k);
        $val = trim($v);
        if (strlen($val) >= 2 && (($val[0] === '"' && $val[-1] === '"') || ($val[0] === "'" && $val[-1] === "'"))) {
            $val = substr($val, 1, -1);
        }
        if (getenv($key) === false && !isset($_ENV[$key])) {
            putenv("{$key}={$val}");
            $_ENV[$key] = $val;
        }
    }
}

// Múi giờ Việt Nam
date_default_timezone_set((string)(getenv('APP_TIMEZONE') ?: 'Asia/Ho_Chi_Minh'));

// PSR-4 Autoloader gọn cho namespace App\
spl_autoload_register(static function (string $class): void {
    $prefix = 'App\\';
    if (!str_starts_with($class, $prefix)) {
        return;
    }
    $relative = substr($class, strlen($prefix));
    $parts = explode('\\', $relative);
    $fileName = array_pop($parts);
    $dir = strtolower(implode('/', $parts));
    $path = BASE_PATH . '/backend/' . ($dir !== '' ? $dir . '/' : '') . $fileName . '.php';
    if (is_file($path)) {
        require_once $path;
    }
});

// Nạp cấu hình ứng dụng
$GLOBALS['APP_CONFIG'] = require BASE_PATH . '/backend/config/app.php';

// Cấu hình xử lý lỗi an toàn theo môi trường
$isDebug = !empty($GLOBALS['APP_CONFIG']['debug']);
error_reporting($isDebug ? E_ALL : E_ERROR | E_PARSE);
ini_set('display_errors', $isDebug ? '1' : '0');

// Khởi động Session an toàn cho HTTPS & reverse proxy (chỉ khi chạy qua web SAPI và không phải endpoint health check)
$rawReqPath = (string)(parse_url((string)($_SERVER['REQUEST_URI'] ?? ''), PHP_URL_PATH) ?: '');
$isHealthCheck = ($rawReqPath === '/health' || $rawReqPath === '/api/health' || str_ends_with($rawReqPath, '/health'));
if (PHP_SAPI !== 'cli' && !$isHealthCheck && session_status() === PHP_SESSION_NONE) {
    $isHttps = \App\Core\Security::isHttpsRequest();
    $cookiePath = \App\Core\Security::cookiePath();
    $cookieDomain = (string)($GLOBALS['APP_CONFIG']['session_domain'] ?? '');

    ini_set('session.use_strict_mode', '1');
    ini_set('session.use_only_cookies', '1');
    ini_set('session.cookie_httponly', '1');
    ini_set('session.gc_maxlifetime', (string)(60 * 60 * 24 * 7));

    session_name((string)($GLOBALS['APP_CONFIG']['session_name'] ?? 'tc_session'));
    session_set_cookie_params([
        'lifetime' => 0,
        'path'     => $cookiePath,
        'domain'   => $cookieDomain !== '' ? $cookieDomain : '',
        'secure'   => $isHttps,
        'httponly' => true,
        'samesite' => 'Lax',
    ]);
    session_start();

    // Đảm bảo luôn có CSRF token trong phiên
    \App\Core\Security::csrfToken();
    // Tự động khôi phục phiên từ cookie "Ghi nhớ đăng nhập" nếu có
    \App\Core\Auth::attemptRestoreRemembered();
}
