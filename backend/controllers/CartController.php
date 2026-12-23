<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Request;
use App\Core\Response;
use App\Core\Security;
use App\Services\CartService;

class CartController
{
    public static function get(): void
    {
        $user = Auth::requireCustomer();
        Response::ok(CartService::getCart((int)$user['user_id']));
    }

    public static function add(): void
    {
        Security::requireCsrf();
        $user = Auth::requireCustomer();
        $b = Request::jsonBody();
        $productId = (int)($b['product_id'] ?? 0);
        $qty = max(1, (int)($b['quantity'] ?? 1));
        if ($productId <= 0) {
            Response::error('Sản phẩm không hợp lệ.', 422);
        }
        try {
            $cart = CartService::addItem((int)$user['user_id'], $productId, $qty);
            Response::ok($cart, 'Đã thêm sản phẩm vào giỏ hàng.');
        } catch (\Throwable $e) {
            Response::error($e->getMessage(), 400);
        }
    }

    public static function update(): void
    {
        Security::requireCsrf();
        $user = Auth::requireCustomer();
        $b = Request::jsonBody();
        $productId = (int)($b['product_id'] ?? 0);
        $qty = (int)($b['quantity'] ?? 0);
        if ($productId <= 0) {
            Response::error('Sản phẩm không hợp lệ.', 422);
        }
        try {
            $cart = CartService::updateItem((int)$user['user_id'], $productId, $qty);
            Response::ok($cart, 'Đã cập nhật giỏ hàng.');
        } catch (\Throwable $e) {
            Response::error($e->getMessage(), 400);
        }
    }

    public static function remove(array $params): void
    {
        Security::requireCsrf();
        $user = Auth::requireCustomer();
        $productId = (int)($params['productId'] ?? 0);
        $cart = CartService::removeItem((int)$user['user_id'], $productId);
        Response::ok($cart, 'Đã xóa sản phẩm khỏi giỏ hàng.');
    }

    public static function clear(): void
    {
        Security::requireCsrf();
        $user = Auth::requireCustomer();
        $cart = CartService::clear((int)$user['user_id']);
        Response::ok($cart, 'Đã xóa toàn bộ giỏ hàng.');
    }
}
