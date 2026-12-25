<?php
use App\Core\Security;
$basePath = Security::basePath();
$csrfToken = Security::csrfToken();
$store = $GLOBALS['APP_CONFIG']['store_info'] ?? [];
$companyName = Security::esc((string)($store['company'] ?? 'Công ty TNHH MTV Thương mại Dịch vụ Tin học Thành Công'));
?>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">
    <meta name="description" content="Thành Công PC - Chuyên cung cấp linh kiện máy tính chính hãng CPU, Mainboard, RAM, VGA, SSD, PSU, Case kèm công cụ gợi ý linh kiện tương thích tự động.">
    <meta name="theme-color" content="#0A111F">
    <meta name="apple-mobile-web-app-capable" content="yes">
    <meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
    <meta name="apple-mobile-web-app-title" content="Thành Công PC">
    <meta name="mobile-web-app-capable" content="yes">
    <meta name="csrf-token" content="<?= Security::esc($csrfToken) ?>">
    <base href="<?= Security::esc($basePath === '' ? '/' : $basePath . '/') ?>">
    <title>Thành Công PC — Linh kiện máy tính chính hãng & Gợi ý tương thích tự động</title>
    <link rel="manifest" href="manifest.webmanifest">
    <link rel="apple-touch-icon" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 180 180'%3E%3Crect width='180' height='180' rx='40' fill='%230062E3'/%3E%3Ctext x='50%25' y='54%25' dominant-baseline='middle' text-anchor='middle' fill='white' font-family='sans-serif' font-weight='800' font-size='78'%3ETC%3C/text%3E%3C/svg%3E">
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 64 64'%3E%3Crect width='64' height='64' rx='14' fill='%230062E3'/%3E%3Ctext x='50%25' y='54%25' dominant-baseline='middle' text-anchor='middle' fill='white' font-family='sans-serif' font-weight='800' font-size='28'%3ETC%3C/text%3E%3C/svg%3E">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&family=JetBrains+Mono:wght@500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="assets/css/style.css?v=2.2.3">
</head>
<body>
    <div id="app" data-company="<?= $companyName ?>">
        <div class="boot-loader">
            <div class="boot-spinner"></div>
            <p>Đang tải Thành Công PC...</p>
        </div>
    </div>
    <div id="toast-root" class="toast-root" aria-live="polite"></div>
    <div id="modal-root"></div>

    <script>
        window.__APP_CONFIG__ = <?= json_encode([
            'basePath'  => $basePath,
            'baseUrl'   => Security::baseUrl(),
            'csrfToken' => $csrfToken,
            'store'     => $store,
            'bank'      => $GLOBALS['APP_CONFIG']['bank'] ?? [],
        ], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES) ?>;
    </script>
    <script src="assets/js/utils.js?v=2.2.3"></script>
    <script src="assets/js/api.js?v=2.2.3"></script>
    <script src="assets/js/components.js?v=2.2.3"></script>
    <script src="assets/js/store-pages.js?v=2.2.3"></script>
    <script src="assets/js/admin-pages.js?v=2.2.3"></script>
    <script src="assets/js/app.js?v=2.2.3"></script>
</body>
</html>
