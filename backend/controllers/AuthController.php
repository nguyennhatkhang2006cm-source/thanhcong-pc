<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Database;
use App\Core\Request;
use App\Core\Response;
use App\Core\Security;
use App\Services\CartService;
use PDO;

class AuthController
{
    private static function buildSessionPayload(?array $user): array
    {
        $cartCount = 0;
        $favoriteIds = [];
        $unreadChat = 0;
        if ($user) {
            $pdo = Database::getConnection();
            try {
                if (($user['role_name'] ?? '') === 'customer') {
                    $cart = CartService::getCart((int)$user['user_id']);
                    $cartCount = (int)$cart['total_items'];
                    $f = $pdo->prepare("SELECT product_id FROM favorites WHERE user_id = ?");
                    $f->execute([(int)$user['user_id']]);
                    $favoriteIds = array_map('intval', $f->fetchAll(PDO::FETCH_COLUMN));
                    $cStmt = $pdo->prepare("SELECT COUNT(*) FROM chat_messages WHERE customer_id = ? AND is_read_by_customer = 0");
                    $cStmt->execute([(int)$user['user_id']]);
                    $unreadChat = (int)$cStmt->fetchColumn();
                } elseif (($user['role_name'] ?? '') === 'admin') {
                    $unreadChat = (int)$pdo->query("SELECT COUNT(*) FROM chat_messages WHERE is_read_by_admin = 0")->fetchColumn();
                }
            } catch (\Throwable $e) {
                // Bỏ qua nếu bảng chat_messages chưa migrate xong
            }
        }
        return [
            'user'              => $user,
            'csrf_token'        => Security::csrfToken(),
            'cart_count'        => $cartCount,
            'favorite_ids'      => $favoriteIds,
            'unread_chat_count' => $unreadChat,
            'store_info'        => $GLOBALS['APP_CONFIG']['store_info'] ?? [],
            'bank_info'         => $GLOBALS['APP_CONFIG']['bank'] ?? [],
        ];
    }

    public static function me(): void
    {
        Response::ok(self::buildSessionPayload(Auth::user()));
    }

    public static function register(): void
    {
        Security::requireCsrf();
        $b = Request::jsonBody();
        $fullName = trim((string)($b['full_name'] ?? ''));
        $email = strtolower(trim((string)($b['email'] ?? '')));
        $password = (string)($b['password'] ?? '');
        $phone = trim((string)($b['phone'] ?? ''));
        $address = trim((string)($b['address'] ?? ''));

        if (mb_strlen($fullName) < 2) {
            Response::error('Vui lòng nhập họ tên tối thiểu 2 ký tự.', 422);
        }
        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            Response::error('Địa chỉ email không hợp lệ.', 422);
        }
        if (strlen($password) < 6) {
            Response::error('Mật khẩu phải có tối thiểu 6 ký tự.', 422);
        }

        $pdo = Database::getConnection();
        $chk = $pdo->prepare("SELECT user_id FROM users WHERE email = ? LIMIT 1");
        $chk->execute([$email]);
        if ($chk->fetchColumn()) {
            Response::error('Email này đã được đăng ký. Vui lòng dùng email khác hoặc đăng nhập.', 409);
        }

        $roleId = (int)($pdo->query("SELECT role_id FROM roles WHERE role_name = 'customer' LIMIT 1")->fetchColumn() ?: 2);
        $hash = Security::hashPassword($password);

        $ins = $pdo->prepare(
            "INSERT INTO users (role_id, full_name, email, password_hash, phone, address, is_locked)
             VALUES (?, ?, ?, ?, ?, ?, 0)"
        );
        $ins->execute([$roleId, $fullName, $email, $hash, $phone, $address]);
        $userId = (int)$pdo->lastInsertId();

        // Tự động tạo giỏ hàng rỗng trên cloud DB
        $pdo->prepare("INSERT INTO carts (user_id) VALUES (?)")->execute([$userId]);

        $user = Auth::login($userId, !empty($b['remember']));
        Response::ok(self::buildSessionPayload($user), 'Đăng ký tài khoản thành công!', 201);
    }

    public static function login(): void
    {
        Security::requireCsrf();
        $b = Request::jsonBody();
        $email = strtolower(trim((string)($b['email'] ?? '')));
        $password = (string)($b['password'] ?? '');
        $remember = !empty($b['remember']);

        if ($email === '' || $password === '') {
            Response::error('Vui lòng nhập đầy đủ email và mật khẩu.', 422);
        }

        $pdo = Database::getConnection();
        $stmt = $pdo->prepare(
            "SELECT user_id, password_hash, is_locked FROM users WHERE email = ? LIMIT 1"
        );
        $stmt->execute([$email]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);

        if (!$row || !Security::verifyPassword($password, (string)$row['password_hash'])) {
            Response::error('Email hoặc mật khẩu không chính xác.', 401);
        }
        if ((int)$row['is_locked'] === 1) {
            Response::error('Tài khoản của bạn đã bị khóa. Vui lòng liên hệ bộ phận hỗ trợ.', 403);
        }

        $user = Auth::login((int)$row['user_id'], $remember);
        Response::ok(self::buildSessionPayload($user), 'Đăng nhập thành công!');
    }

    public static function logout(): void
    {
        Security::requireCsrf();
        Auth::logout(true);
        // Tạo CSRF token mới sau khi hủy phiên
        $newToken = Security::csrfToken();
        Response::ok(['user' => null, 'csrf_token' => $newToken, 'cart_count' => 0, 'favorite_ids' => []], 'Đã đăng xuất khỏi tài khoản.');
    }

    public static function forgotPassword(): void
    {
        Security::requireCsrf();
        $b = Request::jsonBody();
        $email = strtolower(trim((string)($b['email'] ?? '')));
        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            Response::error('Vui lòng nhập email hợp lệ.', 422);
        }

        $pdo = Database::getConnection();
        $stmt = $pdo->prepare("SELECT user_id, is_locked FROM users WHERE email = ? LIMIT 1");
        $stmt->execute([$email]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);

        if (!$row) {
            Response::ok(['sent' => true], 'Nếu email tồn tại trên hệ thống, hướng dẫn đặt lại mật khẩu đã được tạo.');
        }
        if ((int)$row['is_locked'] === 1) {
            Response::error('Tài khoản này hiện đang bị khóa.', 403);
        }

        $rawToken = bin2hex(random_bytes(24));
        $hashToken = hash('sha256', $rawToken);
        $exp = date('Y-m-d H:i:s', time() + 1800);
        $pdo->prepare("UPDATE users SET reset_token_hash = ?, reset_expires_at = ? WHERE user_id = ?")
            ->execute([$hashToken, $exp, (int)$row['user_id']]);

        $allowDemo = !empty($GLOBALS['APP_CONFIG']['allow_demo_reset']);
        $payload = ['sent' => true];
        if ($allowDemo) {
            $payload['demo_reset_token'] = $rawToken;
            $payload['demo_reset_url'] = Security::baseUrl() . '/reset-password?token=' . urlencode($rawToken);
            $payload['note'] = 'Chế độ demo (chưa cấu hình SMTP): bạn có thể dùng mã/đường dẫn bên dưới để đặt lại mật khẩu ngay trong 30 phút.';
        }
        Response::ok($payload, 'Yêu cầu đặt lại mật khẩu đã được ghi nhận.');
    }

    public static function resetPassword(): void
    {
        Security::requireCsrf();
        $b = Request::jsonBody();
        $token = trim((string)($b['token'] ?? ''));
        $newPass = (string)($b['new_password'] ?? '');

        if ($token === '' || strlen($newPass) < 6) {
            Response::error('Mã đặt lại không hợp lệ hoặc mật khẩu mới ít hơn 6 ký tự.', 422);
        }

        $hashToken = hash('sha256', $token);
        $pdo = Database::getConnection();
        $stmt = $pdo->prepare(
            "SELECT user_id FROM users
             WHERE reset_token_hash = ? AND reset_expires_at >= NOW()
             LIMIT 1"
        );
        $stmt->execute([$hashToken]);
        $userId = $stmt->fetchColumn();
        if (!$userId) {
            Response::error('Mã đặt lại mật khẩu không hợp lệ hoặc đã hết hạn (30 phút).', 400);
        }

        $pdo->prepare(
            "UPDATE users SET password_hash = ?, reset_token_hash = NULL, reset_expires_at = NULL,
                              remember_token_hash = NULL, remember_expires_at = NULL
             WHERE user_id = ?"
        )->execute([Security::hashPassword($newPass), (int)$userId]);

        Response::ok(null, 'Đặt lại mật khẩu thành công! Vui lòng đăng nhập lại bằng mật khẩu mới.');
    }

    public static function updateProfile(): void
    {
        Security::requireCsrf();
        $user = Auth::requireAuth();
        $b = Request::jsonBody();
        $fullName = trim((string)($b['full_name'] ?? ''));
        $phone = trim((string)($b['phone'] ?? ''));
        $address = trim((string)($b['address'] ?? ''));

        if (mb_strlen($fullName) < 2) {
            Response::error('Họ tên phải có tối thiểu 2 ký tự.', 422);
        }

        $pdo = Database::getConnection();
        $pdo->prepare("UPDATE users SET full_name = ?, phone = ?, address = ? WHERE user_id = ?")
            ->execute([$fullName, $phone, $address, (int)$user['user_id']]);

        Response::ok(self::buildSessionPayload(Auth::fetchUserById((int)$user['user_id'])), 'Cập nhật thông tin cá nhân thành công.');
    }

    public static function changePassword(): void
    {
        Security::requireCsrf();
        $user = Auth::requireAuth();
        $b = Request::jsonBody();
        $oldPass = (string)($b['current_password'] ?? '');
        $newPass = (string)($b['new_password'] ?? '');

        if ($oldPass === '' || strlen($newPass) < 6) {
            Response::error('Mật khẩu mới phải có tối thiểu 6 ký tự.', 422);
        }

        $pdo = Database::getConnection();
        $stmt = $pdo->prepare("SELECT password_hash FROM users WHERE user_id = ? LIMIT 1");
        $stmt->execute([(int)$user['user_id']]);
        $currentHash = (string)$stmt->fetchColumn();

        if (!Security::verifyPassword($oldPass, $currentHash)) {
            Response::error('Mật khẩu hiện tại không chính xác.', 400);
        }

        $pdo->prepare("UPDATE users SET password_hash = ?, remember_token_hash = NULL, remember_expires_at = NULL WHERE user_id = ?")
            ->execute([Security::hashPassword($newPass), (int)$user['user_id']]);

        // Giữ phiên hiện tại nhưng buộc đăng nhập lại các thiết bị khác
        Security::clearRememberCookie();
        Response::ok(null, 'Đổi mật khẩu thành công!');
    }
}
