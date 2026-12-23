<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Database;
use App\Core\Request;
use App\Core\Response;
use App\Core\Security;
use App\Services\CartService;
use App\Services\OrderService;
use PDO;

class OrderController
{
    public static function applyCoupon(): void
    {
        Security::requireCsrf();
        $user = Auth::requireCustomer();
        $b = Request::jsonBody();
        $code = (string)($b['code'] ?? '');
        $cart = CartService::getCart((int)$user['user_id']);
        $eval = OrderService::evaluateCoupon($code, (int)$cart['subtotal']);
        if (!$eval['valid']) {
            Response::error($eval['message'], 400);
        }
        Response::ok($eval, $eval['message']);
    }

    public static function checkout(): void
    {
        Security::requireCsrf();
        $user = Auth::requireCustomer();
        $b = Request::jsonBody();
        try {
            $order = OrderService::createOrder((int)$user['user_id'], $b);
            Response::ok($order, 'Đặt hàng thành công! Cảm ơn quý khách đã mua sắm tại Thành Công PC.', 201);
        } catch (\Throwable $e) {
            Response::error($e->getMessage(), 400);
        }
    }

    public static function myOrders(): void
    {
        $user = Auth::requireCustomer();
        $pdo = Database::getConnection();
        $stmt = $pdo->prepare(
            "SELECT o.*, p.method AS payment_method, p.status AS payment_status,
                    (SELECT COUNT(*) FROM order_details od WHERE od.order_id = o.order_id) AS item_lines,
                    (SELECT COALESCE(SUM(od.quantity),0) FROM order_details od WHERE od.order_id = o.order_id) AS item_qty
             FROM orders o
             LEFT JOIN payments p ON p.order_id = o.order_id
             WHERE o.user_id = ?
             ORDER BY o.created_at DESC, o.order_id DESC"
        );
        $stmt->execute([(int)$user['user_id']]);
        $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
        foreach ($rows as &$r) {
            $r['subtotal'] = (int)$r['subtotal'];
            $r['discount_amount'] = (int)$r['discount_amount'];
            $r['shipping_fee'] = (int)$r['shipping_fee'];
            $r['total_amount'] = (int)$r['total_amount'];
            $r['item_qty'] = (int)$r['item_qty'];
        }
        Response::ok($rows);
    }

    public static function detail(array $params): void
    {
        $user = Auth::requireCustomer();
        $orderId = (int)($params['id'] ?? 0);
        try {
            Response::ok(OrderService::getOrderDetail($orderId, (int)$user['user_id'], false));
        } catch (\Throwable $e) {
            Response::error($e->getMessage(), 404);
        }
    }

    public static function cancel(array $params): void
    {
        Security::requireCsrf();
        $user = Auth::requireCustomer();
        $orderId = (int)($params['id'] ?? 0);
        $b = Request::jsonBody();
        try {
            $order = OrderService::cancelOrder($orderId, (int)$user['user_id'], false, trim((string)($b['reason'] ?? '')));
            Response::ok($order, 'Đã hủy đơn hàng và hoàn lại tồn kho.');
        } catch (\Throwable $e) {
            Response::error($e->getMessage(), 400);
        }
    }
}
