<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Database;
use App\Core\Request;
use App\Core\Response;
use App\Core\Security;
use PDO;

class ChatController
{
    // -----------------------------------------------------------------
    // KHÁCH HÀNG: Chỉ xem & gửi tin nhắn trong thread của chính mình
    // -----------------------------------------------------------------
    public static function customerUnread(): void
    {
        $user = Auth::requireCustomer();
        $pdo = Database::getConnection();
        $stmt = $pdo->prepare("SELECT COUNT(*) FROM chat_messages WHERE customer_id = ? AND is_read_by_customer = 0");
        $stmt->execute([(int)$user['user_id']]);
        Response::ok(['unread_count' => (int)$stmt->fetchColumn()]);
    }

    public static function customerMessages(): void
    {
        $user = Auth::requireCustomer();
        $cid = (int)$user['user_id'];
        $pdo = Database::getConnection();

        // Đánh dấu Admin replies đã đọc khi khách mở khung chat (trừ khi truyền silent=1)
        if (empty($_GET['silent'])) {
            $pdo->prepare("UPDATE chat_messages SET is_read_by_customer = 1 WHERE customer_id = ? AND is_read_by_customer = 0")
                ->execute([$cid]);
        }

        $stmt = $pdo->prepare(
            "SELECT m.message_id, m.customer_id, m.sender_id, m.sender_role, m.message,
                    m.is_read_by_customer, m.is_read_by_admin, m.created_at,
                    u.full_name AS sender_name
             FROM chat_messages m
             INNER JOIN users u ON u.user_id = m.sender_id
             WHERE m.customer_id = ?
             ORDER BY m.created_at ASC, m.message_id ASC
             LIMIT 200"
        );
        $stmt->execute([$cid]);
        $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
        foreach ($rows as &$r) {
            $r['message_id'] = (int)$r['message_id'];
            $r['is_read_by_customer'] = (int)$r['is_read_by_customer'];
            $r['is_read_by_admin'] = (int)$r['is_read_by_admin'];
        }
        Response::ok(['messages' => $rows, 'unread_count' => 0]);
    }

    public static function customerSend(): void
    {
        Security::requireCsrf();
        $user = Auth::requireCustomer();
        $b = Request::jsonBody();
        $msg = trim((string)($b['message'] ?? ''));
        if ($msg === '' || mb_strlen($msg) > 2000) {
            Response::error('Nội dung tin nhắn phải từ 1 đến 2000 ký tự.', 422);
        }

        $cid = (int)$user['user_id'];
        $nowVn = date('Y-m-d H:i:s');
        $pdo = Database::getConnection();
        $ins = $pdo->prepare(
            "INSERT INTO chat_messages (customer_id, sender_id, sender_role, message, is_read_by_customer, is_read_by_admin, created_at)
             VALUES (?, ?, 'customer', ?, 1, 0, ?)"
        );
        $ins->execute([$cid, $cid, $msg, $nowVn]);
        $id = (int)$pdo->lastInsertId();

        Response::ok([
            'message_id'          => $id,
            'customer_id'         => $cid,
            'sender_id'           => $cid,
            'sender_role'         => 'customer',
            'sender_name'         => $user['full_name'],
            'message'             => $msg,
            'is_read_by_customer' => 1,
            'is_read_by_admin'    => 0,
            'created_at'          => $nowVn,
        ], 'Đã gửi tin nhắn.', 201);
    }

    // -----------------------------------------------------------------
    // ADMIN: Xem tất cả cuộc hội thoại & phản hồi khách hàng
    // -----------------------------------------------------------------
    public static function adminThreads(): void
    {
        Auth::requireAdmin();
        $pdo = Database::getConnection();
        $stmt = $pdo->query(
            "SELECT u.user_id AS customer_id, u.full_name, u.email, u.phone,
                    (SELECT m.message FROM chat_messages m WHERE m.customer_id = u.user_id ORDER BY m.created_at DESC, m.message_id DESC LIMIT 1) AS last_message,
                    (SELECT m.sender_role FROM chat_messages m WHERE m.customer_id = u.user_id ORDER BY m.created_at DESC, m.message_id DESC LIMIT 1) AS last_sender_role,
                    (SELECT m.created_at FROM chat_messages m WHERE m.customer_id = u.user_id ORDER BY m.created_at DESC, m.message_id DESC LIMIT 1) AS last_message_at,
                    (SELECT COUNT(*) FROM chat_messages m WHERE m.customer_id = u.user_id AND m.is_read_by_admin = 0) AS unread_count,
                    (SELECT COUNT(*) FROM chat_messages m WHERE m.customer_id = u.user_id) AS total_messages
             FROM users u
             INNER JOIN roles r ON r.role_id = u.role_id
             WHERE r.role_name = 'customer'
             ORDER BY (last_message_at IS NULL) ASC, last_message_at DESC, u.user_id DESC"
        );
        $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
        $totalUnread = 0;
        foreach ($rows as &$r) {
            $r['customer_id'] = (int)$r['customer_id'];
            $r['unread_count'] = (int)$r['unread_count'];
            $r['total_messages'] = (int)$r['total_messages'];
            $totalUnread += $r['unread_count'];
        }
        Response::ok(['threads' => $rows, 'total_unread' => $totalUnread]);
    }

    public static function adminMessages(array $params): void
    {
        Auth::requireAdmin();
        $cid = (int)($params['customerId'] ?? 0);
        if ($cid <= 0) {
            Response::error('Khách hàng không hợp lệ.', 422);
        }
        $pdo = Database::getConnection();
        if (empty($_GET['silent'])) {
            $pdo->prepare("UPDATE chat_messages SET is_read_by_admin = 1 WHERE customer_id = ? AND is_read_by_admin = 0")
                ->execute([$cid]);
        }
        $stmt = $pdo->prepare(
            "SELECT m.message_id, m.customer_id, m.sender_id, m.sender_role, m.message,
                    m.is_read_by_customer, m.is_read_by_admin, m.created_at,
                    u.full_name AS sender_name
             FROM chat_messages m
             INNER JOIN users u ON u.user_id = m.sender_id
             WHERE m.customer_id = ?
             ORDER BY m.created_at ASC, m.message_id ASC
             LIMIT 300"
        );
        $stmt->execute([$cid]);
        $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
        foreach ($rows as &$r) {
            $r['message_id'] = (int)$r['message_id'];
            $r['is_read_by_customer'] = (int)$r['is_read_by_customer'];
            $r['is_read_by_admin'] = (int)$r['is_read_by_admin'];
        }
        Response::ok(['messages' => $rows]);
    }

    public static function adminSend(array $params): void
    {
        Security::requireCsrf();
        $admin = Auth::requireAdmin();
        $cid = (int)($params['customerId'] ?? 0);
        $b = Request::jsonBody();
        $msg = trim((string)($b['message'] ?? ''));

        if ($cid <= 0) {
            Response::error('Khách hàng không hợp lệ.', 422);
        }
        if ($msg === '' || mb_strlen($msg) > 2000) {
            Response::error('Nội dung phản hồi phải từ 1 đến 2000 ký tự.', 422);
        }

        $pdo = Database::getConnection();
        $chk = $pdo->prepare(
            "SELECT u.user_id FROM users u INNER JOIN roles r ON r.role_id = u.role_id WHERE u.user_id = ? AND r.role_name = 'customer' LIMIT 1"
        );
        $chk->execute([$cid]);
        if (!$chk->fetchColumn()) {
            Response::error('Không tìm thấy tài khoản khách hàng.', 404);
        }

        $nowVn = date('Y-m-d H:i:s');
        $ins = $pdo->prepare(
            "INSERT INTO chat_messages (customer_id, sender_id, sender_role, message, is_read_by_customer, is_read_by_admin, created_at)
             VALUES (?, ?, 'admin', ?, 0, 1, ?)"
        );
        $ins->execute([$cid, (int)$admin['user_id'], $msg, $nowVn]);

        Response::ok([
            'message_id'          => (int)$pdo->lastInsertId(),
            'customer_id'         => $cid,
            'sender_id'           => (int)$admin['user_id'],
            'sender_role'         => 'admin',
            'sender_name'         => $admin['full_name'],
            'message'             => $msg,
            'is_read_by_customer' => 0,
            'is_read_by_admin'    => 1,
            'created_at'          => $nowVn,
        ], 'Đã gửi phản hồi cho khách hàng.', 201);
    }
}
