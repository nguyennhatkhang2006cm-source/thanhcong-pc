<?php
declare(strict_types=1);

namespace App\Core;

use PDO;

class Auth
{
    private static ?array $cachedUser = null;
    private static bool $loaded = false;

    public static function user(): ?array
    {
        if (self::$loaded) {
            return self::$cachedUser;
        }
        self::$loaded = true;
        $userId = isset($_SESSION['user_id']) ? (int)$_SESSION['user_id'] : 0;
        if ($userId <= 0) {
            return null;
        }
        $user = self::fetchUserById($userId);
        if (!$user || (int)$user['is_locked'] === 1) {
            self::logout();
            return null;
        }
        self::$cachedUser = $user;
        return $user;
    }

    public static function fetchUserById(int $userId): ?array
    {
        $pdo = Database::getConnection();
        $stmt = $pdo->prepare(
            "SELECT u.user_id, u.role_id, r.role_name, r.display_name AS role_display,
                    u.full_name, u.email, u.phone, u.address, u.is_locked,
                    u.last_login_at, u.created_at
             FROM users u
             INNER JOIN roles r ON r.role_id = u.role_id
             WHERE u.user_id = ?
             LIMIT 1"
        );
        $stmt->execute([$userId]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        return $row ?: null;
    }

    public static function login(int $userId, bool $remember = false): array
    {
        session_regenerate_id(true);
        $_SESSION['user_id'] = $userId;
        self::$loaded = false;

        $pdo = Database::getConnection();
        $pdo->prepare("UPDATE users SET last_login_at = NOW() WHERE user_id = ?")->execute([$userId]);

        if ($remember) {
            // Tạo secret bền vững một lần cho user để hỗ trợ đăng nhập song song trên cả điện thoại và máy tính
            $stmt = $pdo->prepare("SELECT remember_token_hash, remember_expires_at FROM users WHERE user_id = ?");
            $stmt->execute([$userId]);
            $row = $stmt->fetch(PDO::FETCH_ASSOC);
            $days = (int)($GLOBALS['APP_CONFIG']['remember_days'] ?? 30);
            $expiresAt = time() + ($days * 86400);
            $secretHash = (string)($row['remember_token_hash'] ?? '');
            $existingExp = !empty($row['remember_expires_at']) ? strtotime((string)$row['remember_expires_at']) : 0;

            if ($secretHash === '' || $existingExp < time()) {
                $secretHash = hash('sha256', bin2hex(random_bytes(32)));
            }
            $pdo->prepare("UPDATE users SET remember_token_hash = ?, remember_expires_at = ? WHERE user_id = ?")
                ->execute([$secretHash, date('Y-m-d H:i:s', $expiresAt), $userId]);

            $token = Security::signRememberToken($userId, $expiresAt, $secretHash);
            Security::setRememberCookie($token, $expiresAt);
        } else {
            Security::clearRememberCookie();
        }

        $user = self::fetchUserById($userId);
        self::$cachedUser = $user;
        self::$loaded = true;
        return $user ?? [];
    }

    public static function attemptRestoreRemembered(): void
    {
        if (!empty($_SESSION['user_id'])) {
            return;
        }
        $cookieName = (string)($GLOBALS['APP_CONFIG']['remember_cookie'] ?? 'tc_remember');
        $raw = (string)($_COOKIE[$cookieName] ?? '');
        if ($raw === '') {
            return;
        }
        $parsed = Security::parseRememberToken($raw);
        if (!$parsed) {
            Security::clearRememberCookie();
            return;
        }
        try {
            $pdo = Database::getConnection();
            $stmt = $pdo->prepare(
                "SELECT user_id, is_locked, remember_token_hash, remember_expires_at
                 FROM users WHERE user_id = ? LIMIT 1"
            );
            $stmt->execute([$parsed['user_id']]);
            $row = $stmt->fetch(PDO::FETCH_ASSOC);
            if (!$row || (int)$row['is_locked'] === 1 || empty($row['remember_token_hash'])) {
                Security::clearRememberCookie();
                return;
            }
            $dbExp = strtotime((string)$row['remember_expires_at']);
            if ($dbExp < time()) {
                Security::clearRememberCookie();
                return;
            }
            $expected = Security::signRememberToken((int)$row['user_id'], (int)$parsed['expires_at'], (string)$row['remember_token_hash']);
            if (!hash_equals($expected, $raw)) {
                Security::clearRememberCookie();
                return;
            }
            // Khôi phục phiên mượt mà khi mở lại trình duyệt trên điện thoại / máy tính
            $_SESSION['user_id'] = (int)$row['user_id'];
            self::$loaded = false;
            $pdo->prepare("UPDATE users SET last_login_at = NOW() WHERE user_id = ?")->execute([(int)$row['user_id']]);
        } catch (\Throwable $e) {
            error_log('[REMEMBER_RESTORE] ' . $e->getMessage());
        }
    }

    public static function revokeRememberToken(int $userId): void
    {
        $pdo = Database::getConnection();
        $pdo->prepare("UPDATE users SET remember_token_hash = NULL, remember_expires_at = NULL WHERE user_id = ?")
            ->execute([$userId]);
        Security::clearRememberCookie();
    }

    public static function logout(bool $revokeAllDevices = true): void
    {
        $uid = isset($_SESSION['user_id']) ? (int)$_SESSION['user_id'] : 0;
        if ($uid > 0 && $revokeAllDevices) {
            try {
                self::revokeRememberToken($uid);
            } catch (\Throwable $e) {
                Security::clearRememberCookie();
            }
        } else {
            Security::clearRememberCookie();
        }
        $_SESSION = [];
        if (ini_get('session.use_cookies')) {
            $params = session_get_cookie_params();
            setcookie(session_name(), '', [
                'expires'  => time() - 3600,
                'path'     => $params['path'],
                'domain'   => $params['domain'],
                'secure'   => (bool)$params['secure'],
                'httponly' => true,
                'samesite' => 'Lax',
            ]);
        }
        if (session_status() === PHP_SESSION_ACTIVE) {
            session_regenerate_id(true);
        }
        self::$cachedUser = null;
        self::$loaded = true;
    }

    public static function requireAuth(): array
    {
        $user = self::user();
        if (!$user) {
            Response::error('Vui lòng đăng nhập để tiếp tục.', 401);
        }
        return $user;
    }

    public static function requireAdmin(): array
    {
        $user = self::requireAuth();
        if (($user['role_name'] ?? '') !== 'admin') {
            Response::error('Bạn không có quyền truy cập khu vực Quản trị viên.', 403);
        }
        return $user;
    }

    public static function requireCustomer(): array
    {
        $user = self::requireAuth();
        if (($user['role_name'] ?? '') !== 'customer') {
            Response::error('Tài khoản Quản trị viên không thực hiện chức năng mua hàng, giỏ hàng hoặc đánh giá.', 403);
        }
        return $user;
    }
}
