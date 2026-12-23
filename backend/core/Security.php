<?php
declare(strict_types=1);

namespace App\Core;

class Security
{
    public static function isHttpsRequest(): bool
    {
        if (!empty($_SERVER['HTTPS']) && strtolower((string)$_SERVER['HTTPS']) !== 'off') {
            return true;
        }
        $forwardedProto = strtolower((string)($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? ''));
        if ($forwardedProto === 'https') {
            return true;
        }
        $forwardedSsl = strtolower((string)($_SERVER['HTTP_X_FORWARDED_SSL'] ?? ''));
        if ($forwardedSsl === 'on') {
            return true;
        }
        if (isset($_SERVER['HTTP_CF_VISITOR']) && str_contains((string)$_SERVER['HTTP_CF_VISITOR'], '"scheme":"https"')) {
            return true;
        }
        $appUrl = (string)($GLOBALS['APP_CONFIG']['url'] ?? '');
        if ($appUrl !== '' && str_starts_with(strtolower($appUrl), 'https://')) {
            // Nếu reverse proxy không gửi header nhưng APP_URL là HTTPS thì bật Secure trừ khi truy cập loopback dev
            $host = strtolower((string)($_SERVER['HTTP_HOST'] ?? ''));
            if ($host !== '' && !str_starts_with($host, 'localhost') && !str_starts_with($host, '127.0.0.1')) {
                return true;
            }
        }
        return false;
    }

    public static function basePath(): string
    {
        if (PHP_SAPI === 'cli-server') {
            return '';
        }
        $scriptName = str_replace('\\', '/', (string)($_SERVER['SCRIPT_NAME'] ?? ''));
        $dir = rtrim(dirname($scriptName), '/');
        // Nếu Apache rewrite vào /public/index.php từ gốc dự án XAMPP, bỏ hậu tố /public
        if (str_ends_with($dir, '/public')) {
            $requestUri = (string)($_SERVER['REQUEST_URI'] ?? '/');
            $dirWithoutPublic = rtrim(substr($dir, 0, -7), '/');
            if ($dirWithoutPublic !== '' && !str_starts_with($requestUri, $dir . '/')) {
                return $dirWithoutPublic;
            }
            if ($dirWithoutPublic === '' && !str_starts_with($requestUri, '/public/')) {
                return '';
            }
        }
        return ($dir === '.' || $dir === '/') ? '' : $dir;
    }

    public static function cookiePath(): string
    {
        $bp = self::basePath();
        return $bp === '' ? '/' : $bp . '/';
    }

    public static function baseUrl(): string
    {
        $configured = (string)($GLOBALS['APP_CONFIG']['url'] ?? '');
        if ($configured !== '') {
            return rtrim($configured, '/');
        }
        $scheme = self::isHttpsRequest() ? 'https' : 'http';
        $host = (string)($_SERVER['HTTP_HOST'] ?? 'localhost');
        return $scheme . '://' . $host . self::basePath();
    }

    public static function hashPassword(string $password): string
    {
        return password_hash($password, PASSWORD_BCRYPT, ['cost' => 12]);
    }

    public static function verifyPassword(string $password, string $hash): bool
    {
        return password_verify($password, $hash);
    }

    public static function csrfToken(): string
    {
        if (empty($_SESSION['_csrf_token'])) {
            $_SESSION['_csrf_token'] = bin2hex(random_bytes(32));
        }
        return (string)$_SESSION['_csrf_token'];
    }

    public static function verifyCsrf(?string $token): bool
    {
        if ($token === null || $token === '' || empty($_SESSION['_csrf_token'])) {
            return false;
        }
        return hash_equals((string)$_SESSION['_csrf_token'], $token);
    }

    public static function requireCsrf(): void
    {
        $token = $_SERVER['HTTP_X_CSRF_TOKEN'] ?? ($_POST['_csrf'] ?? null);
        if (!self::verifyCsrf($token !== null ? (string)$token : null)) {
            Response::error('Phiên làm việc không hợp lệ (CSRF token sai hoặc hết hạn). Vui lòng tải lại trang.', 419);
        }
    }

    public static function signRememberToken(int $userId, int $expiresAt, string $secretHash): string
    {
        $key = (string)($GLOBALS['APP_CONFIG']['key'] ?? '');
        $payload = "{$userId}.{$expiresAt}";
        $sig = hash_hmac('sha256', "{$payload}.{$secretHash}", $key);
        return "{$payload}.{$sig}";
    }

    public static function parseRememberToken(string $raw): ?array
    {
        $parts = explode('.', $raw);
        if (count($parts) !== 3) {
            return null;
        }
        [$uid, $exp, $sig] = $parts;
        if (!ctype_digit($uid) || !ctype_digit($exp) || !preg_match('/^[a-f0-9]{64}$/', $sig)) {
            return null;
        }
        if ((int)$exp < time()) {
            return null;
        }
        return ['user_id' => (int)$uid, 'expires_at' => (int)$exp, 'sig' => $sig];
    }

    public static function slugify(string $text): string
    {
        $map = [
            'à'=>'a','á'=>'a','ạ'=>'a','ả'=>'a','ã'=>'a','â'=>'a','ầ'=>'a','ấ'=>'a','ậ'=>'a','ẩ'=>'a','ẫ'=>'a','ă'=>'a','ằ'=>'a','ắ'=>'a','ặ'=>'a','ẳ'=>'a','ẵ'=>'a',
            'è'=>'e','é'=>'e','ẹ'=>'e','ẻ'=>'e','ẽ'=>'e','ê'=>'e','ề'=>'e','ế'=>'e','ệ'=>'e','ể'=>'e','ễ'=>'e',
            'ì'=>'i','í'=>'i','ị'=>'i','ỉ'=>'i','ĩ'=>'i',
            'ò'=>'o','ó'=>'o','ọ'=>'o','ỏ'=>'o','õ'=>'o','ô'=>'o','ồ'=>'o','ố'=>'o','ộ'=>'o','ổ'=>'o','ỗ'=>'o','ơ'=>'o','ờ'=>'o','ớ'=>'o','ợ'=>'o','ở'=>'o','ỡ'=>'o',
            'ù'=>'u','ú'=>'u','ụ'=>'u','ủ'=>'u','ũ'=>'u','ư'=>'u','ừ'=>'u','ứ'=>'u','ự'=>'u','ử'=>'u','ữ'=>'u',
            'ỳ'=>'y','ý'=>'y','ỵ'=>'y','ỷ'=>'y','ỹ'=>'y','đ'=>'d',
            'À'=>'a','Á'=>'a','Ạ'=>'a','Ả'=>'a','Ã'=>'a','Â'=>'a','Ầ'=>'a','Ấ'=>'a','Ậ'=>'a','Ẩ'=>'a','Ẫ'=>'a','Ă'=>'a','Ằ'=>'a','Ắ'=>'a','Ặ'=>'a','Ẳ'=>'a','Ẵ'=>'a',
            'È'=>'e','É'=>'e','Ẹ'=>'e','Ẻ'=>'e','Ẽ'=>'e','Ê'=>'e','Ề'=>'e','Ế'=>'e','Ệ'=>'e','Ể'=>'e','Ễ'=>'e',
            'Ì'=>'i','Í'=>'i','Ị'=>'i','Ỉ'=>'i','Ĩ'=>'i',
            'Ò'=>'o','Ó'=>'o','Ọ'=>'o','Ỏ'=>'o','Õ'=>'o','Ô'=>'o','Ồ'=>'o','Ố'=>'o','Ộ'=>'o','Ổ'=>'o','Ỗ'=>'o','Ơ'=>'o','Ờ'=>'o','Ớ'=>'o','Ợ'=>'o','Ở'=>'o','Ỡ'=>'o',
            'Ù'=>'u','Ú'=>'u','Ụ'=>'u','Ủ'=>'u','Ũ'=>'u','Ư'=>'u','Ừ'=>'u','Ứ'=>'u','Ự'=>'u','Ử'=>'u','Ữ'=>'u',
            'Ỳ'=>'y','Ý'=>'y','Ỵ'=>'y','Ỷ'=>'y','Ỹ'=>'y','Đ'=>'d',
        ];
        $s = strtr($text, $map);
        $s = strtolower($s);
        $s = preg_replace('/[^a-z0-9]+/', '-', $s) ?? '';
        return trim($s, '-') ?: 'san-pham-' . time();
    }

    public static function normalizeSpec(string $value): string
    {
        return strtoupper(preg_replace('/\s+/', '', trim($value)) ?? '');
    }

    public static function esc(string $value): string
    {
        return htmlspecialchars($value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
    }

    public static function setRememberCookie(string $value, int $expiresAt): void
    {
        $name = (string)($GLOBALS['APP_CONFIG']['remember_cookie'] ?? 'tc_remember');
        $domain = (string)($GLOBALS['APP_CONFIG']['session_domain'] ?? '');
        setcookie($name, $value, [
            'expires'  => $expiresAt,
            'path'     => self::cookiePath(),
            'domain'   => $domain !== '' ? $domain : '',
            'secure'   => self::isHttpsRequest(),
            'httponly' => true,
            'samesite' => 'Lax',
        ]);
    }

    public static function clearRememberCookie(): void
    {
        self::setRememberCookie('', time() - 3600);
    }

    public static function sendSecurityHeaders(): void
    {
        header('X-Frame-Options: SAMEORIGIN');
        header('X-Content-Type-Options: nosniff');
        header('Referrer-Policy: strict-origin-when-cross-origin');
        header('Permissions-Policy: camera=(), microphone=(), geolocation=()');
        if (self::isHttpsRequest()) {
            header('Strict-Transport-Security: max-age=31536000; includeSubDomains');
        }
    }
}
