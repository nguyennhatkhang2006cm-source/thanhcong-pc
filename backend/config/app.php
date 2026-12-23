<?php
declare(strict_types=1);

$env = static fn(string $key, string $default = ''): string =>
    (getenv($key) !== false && getenv($key) !== '') ? (string)getenv($key) : $default;

// Hỗ trợ parse DATABASE_URL / MYSQL_URL (Railway, Render, Aiven, PlanetScale, TiDB Cloud)
$dbUrlRaw = trim($env('DATABASE_URL', $env('MYSQL_URL', '')));
$parsedUrl = $dbUrlRaw !== '' ? parse_url($dbUrlRaw) : false;
$parsedPath = ($parsedUrl && isset($parsedUrl['path'])) ? trim((string)$parsedUrl['path'], '/') : '';
$parsedQuery = [];
if ($parsedUrl && !empty($parsedUrl['query'])) {
    parse_str((string)$parsedUrl['query'], $parsedQuery);
}

$dbHost = $parsedUrl ? (string)($parsedUrl['host'] ?? '127.0.0.1') : $env('DB_HOST', '127.0.0.1');
$defaultSslMode = 'preferred';
if (
    !empty($parsedQuery['ssl-mode']) || !empty($parsedQuery['sslmode']) || !empty($parsedQuery['tls'])
    || str_contains($dbHost, 'tidbcloud.com')
    || str_contains($dbHost, 'aivencloud.com')
    || str_contains($dbHost, 'psdb.cloud')
    || str_contains($dbHost, 'ondigitalocean.com')
) {
    $defaultSslMode = 'required';
}

return [
    'name'             => 'Công ty TNHH MTV Thương mại Dịch vụ Tin học Thành Công',
    'short_name'       => 'Thành Công PC',
    'env'              => $env('APP_ENV', 'production'),
    'debug'            => filter_var($env('APP_DEBUG', 'false'), FILTER_VALIDATE_BOOLEAN),
    'url'              => rtrim($env('APP_URL', ''), '/'),
    'key'              => $env('APP_KEY', hash('sha256', __DIR__ . php_uname('n'))),
    'session_name'     => $env('SESSION_NAME', 'tc_session'),
    'session_domain'   => $env('SESSION_DOMAIN', ''),
    'remember_cookie'  => $env('REMEMBER_COOKIE', 'tc_remember'),
    'remember_days'    => max(1, (int)$env('REMEMBER_DAYS', '30')),
    'cors_origins'     => array_values(array_filter(array_map('trim', explode(',', $env('CORS_ALLOWED_ORIGINS', ''))))),
    'allow_demo_reset' => filter_var($env('APP_ALLOW_DEMO_RESET', 'true'), FILTER_VALIDATE_BOOLEAN),
    'upload_dir'       => $env('UPLOAD_DIR', BASE_PATH . '/public/uploads'),
    'max_upload_bytes' => (int)$env('MAX_UPLOAD_BYTES', (string)(5 * 1024 * 1024)),
    'db' => [
        'has_url'  => $dbUrlRaw !== '',
        'host'     => $dbHost,
        'port'     => $parsedUrl ? (int)($parsedUrl['port'] ?? 3306) : (int)$env('DB_PORT', '3306'),
        'name'     => $parsedPath !== '' ? $parsedPath : $env('DB_NAME', 'thanhcong_pc'),
        'user'     => $parsedUrl ? urldecode((string)($parsedUrl['user'] ?? 'root')) : $env('DB_USER', 'root'),
        'pass'     => $parsedUrl ? urldecode((string)($parsedUrl['pass'] ?? '')) : $env('DB_PASS', ''),
        'charset'  => 'utf8mb4',
        'ssl_ca'   => $env('DB_SSL_CA', ''),
        'ssl_mode' => strtolower($env('DB_SSL_MODE', $defaultSslMode)),
    ],
    'store_info' => [
        'company'  => 'Công ty TNHH MTV Thương mại Dịch vụ Tin học Thành Công',
        'brand'    => 'Thành Công PC',
        'tax_code' => '0318899776',
        'hotline'  => '1900 6868',
        'phone'    => '0909 888 999',
        'email'    => 'hotro@thanhcongpc.vn',
        'address'  => '6, Hùng Vương, Khóm 5, Thành phố Cà Mau',
        'hours'    => '08:00 – 21:00 (Thứ 2 – Chủ nhật)',
    ],
    'bank' => [
        'bank_name'       => $env('BANK_NAME', 'VietinBank (CN Cà Mau - PGD Đề Thám)'),
        'bank_bin'        => $env('BANK_BIN', '970415'),
        'bank_code'       => $env('BANK_CODE', 'ICB'),
        'account_no'      => $env('BANK_ACCOUNT_NO', '102879300672'),
        'account_name'    => $env('BANK_ACCOUNT_NAME', 'NGUYEN NHAT KHANG'),
        'transfer_prefix' => $env('BANK_TRANSFER_PREFIX', 'THANHCONGPC'),
        'qr_template'     => $env('VIETQR_TEMPLATE', 'compact2'),
    ],
];
