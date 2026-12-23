<?php
declare(strict_types=1);

require_once __DIR__ . '/../backend/bootstrap.php';

use App\Controllers\AdminController;
use App\Controllers\AuthController;
use App\Controllers\CartController;
use App\Controllers\ChatController;
use App\Controllers\CompatibilityController;
use App\Controllers\EngagementController;
use App\Controllers\MediaController;
use App\Controllers\OrderController;
use App\Controllers\ProductController;
use App\Core\Response;
use App\Core\Router;
use App\Core\Security;

// Xử lý đường dẫn request tương thích cả domain gốc (cloud) lẫn thư mục con (XAMPP)
$requestUri = (string)($_SERVER['REQUEST_URI'] ?? '/');
$rawPath = (string)(parse_url($requestUri, PHP_URL_PATH) ?: '/');
// Nếu chạy PHP built-in server trực tiếp trên public/, phục vụ file tĩnh có thật trước tiên
if (PHP_SAPI === 'cli-server' && $rawPath !== '/') {
    $staticFile = realpath(__DIR__ . $rawPath);
    if ($staticFile !== false && str_starts_with($staticFile, realpath(__DIR__) . DIRECTORY_SEPARATOR) && is_file($staticFile)) {
        return false;
    }
}
$basePath = Security::basePath();
$path = $rawPath;
if ($basePath !== '' && str_starts_with($path, $basePath)) {
    $path = substr($path, strlen($basePath)) ?: '/';
}

$method = strtoupper((string)($_SERVER['REQUEST_METHOD'] ?? 'GET'));

// CORS preflight
if ($method === 'OPTIONS') {
    Response::applyCors();
    http_response_code(204);
    exit;
}

// Health check cho Render / Railway
if ($path === '/health' || $path === '/api/health') {
    try {
        \App\Core\Database::getConnection()->query('SELECT 1');
        Response::ok(['status' => 'healthy', 'timestamp' => date(DATE_ATOM)]);
    } catch (\Throwable $e) {
        Response::error(
            'Database unavailable: ' . $e->getMessage(),
            503,
            ['db' => \App\Core\Database::safeDiagnostics()]
        );
    }
}

// Endpoint API & Media
if (str_starts_with($path, '/api/') || str_starts_with($path, '/media/')) {
    $router = new Router();

    // Media (ảnh lưu bền vững trong MySQL BLOB)
    $router->add('GET', '/media/image/{id}', [MediaController::class, 'serveImage']);
    $router->add('GET', '/media/banner/{id}', [MediaController::class, 'serveBanner']);
    $router->add('GET', '/media/category/{id}', [MediaController::class, 'serveCategory']);

    // Auth
    $router->add('GET',  '/api/auth/me',              [AuthController::class, 'me']);
    $router->add('POST', '/api/auth/register',        [AuthController::class, 'register']);
    $router->add('POST', '/api/auth/login',           [AuthController::class, 'login']);
    $router->add('POST', '/api/auth/logout',          [AuthController::class, 'logout']);
    $router->add('POST', '/api/auth/forgot-password', [AuthController::class, 'forgotPassword']);
    $router->add('POST', '/api/auth/reset-password',  [AuthController::class, 'resetPassword']);
    $router->add('PUT',  '/api/auth/profile',         [AuthController::class, 'updateProfile']);
    $router->add('POST', '/api/auth/change-password', [AuthController::class, 'changePassword']);

    // Storefront public
    $router->add('GET', '/api/home',                      [ProductController::class, 'home']);
    $router->add('GET', '/api/categories',                [ProductController::class, 'categories']);
    $router->add('GET', '/api/products',                  [ProductController::class, 'list']);
    $router->add('GET', '/api/products/{id}',             [ProductController::class, 'detail']);
    $router->add('GET', '/api/products/{id}/compatible',  [CompatibilityController::class, 'compatibleForProduct']);
    $router->add('GET', '/api/compare',                   [CompatibilityController::class, 'compare']);
    $router->add('GET', '/api/build-pc',                  [CompatibilityController::class, 'buildByBudget']);
    $router->add('GET', '/api/coupons',                   [ProductController::class, 'coupons']);

    // Customer-only: Cart
    $router->add('GET',    '/api/cart',             [CartController::class, 'get']);
    $router->add('POST',   '/api/cart/items',       [CartController::class, 'add']);
    $router->add('PUT',    '/api/cart/items',       [CartController::class, 'update']);
    $router->add('DELETE', '/api/cart/items/{productId}', [CartController::class, 'remove']);
    $router->add('DELETE', '/api/cart',             [CartController::class, 'clear']);

    // Customer-only: Orders & Coupons
    $router->add('POST', '/api/coupons/apply',      [OrderController::class, 'applyCoupon']);
    $router->add('POST', '/api/orders',             [OrderController::class, 'checkout']);
    $router->add('GET',  '/api/orders',             [OrderController::class, 'myOrders']);
    $router->add('GET',  '/api/orders/{id}',        [OrderController::class, 'detail']);
    $router->add('POST', '/api/orders/{id}/cancel', [OrderController::class, 'cancel']);

    // Customer-only: Favorites & Reviews
    $router->add('GET',  '/api/favorites',            [EngagementController::class, 'listFavorites']);
    $router->add('POST', '/api/favorites/toggle',     [EngagementController::class, 'toggleFavorite']);
    $router->add('POST', '/api/products/{id}/reviews',[EngagementController::class, 'addReview']);

    // Customer-only: Chat trực tiếp với Admin
    $router->add('GET',  '/api/chat/unread',          [ChatController::class, 'customerUnread']);
    $router->add('GET',  '/api/chat/messages',        [ChatController::class, 'customerMessages']);
    $router->add('POST', '/api/chat/messages',        [ChatController::class, 'customerSend']);

    // Admin
    $router->add('GET',    '/api/admin/stats',                         [AdminController::class, 'stats']);
    $router->add('GET',    '/api/admin/products',                      [AdminController::class, 'listProducts']);
    $router->add('GET',    '/api/admin/products/{id}',                 [AdminController::class, 'getProduct']);
    $router->add('POST',   '/api/admin/products',                      [AdminController::class, 'saveProduct']);
    $router->add('PUT',    '/api/admin/products/{id}',                 [AdminController::class, 'saveProduct']);
    $router->add('DELETE', '/api/admin/products/{id}',                 [AdminController::class, 'deleteProduct']);
    $router->add('POST',   '/api/admin/products/{id}/images',          [AdminController::class, 'uploadImage']);
    $router->add('PUT',    '/api/admin/images/{imageId}/primary',      [AdminController::class, 'setPrimaryImage']);
    $router->add('DELETE', '/api/admin/images/{imageId}',              [AdminController::class, 'deleteImage']);
    $router->add('GET',    '/api/admin/categories',                    [AdminController::class, 'listCategories']);
    $router->add('POST',   '/api/admin/categories',                    [AdminController::class, 'saveCategory']);
    $router->add('PUT',    '/api/admin/categories/{id}',               [AdminController::class, 'saveCategory']);
    $router->add('POST',   '/api/admin/categories/{id}/image',         [AdminController::class, 'uploadCategoryImage']);
    $router->add('DELETE', '/api/admin/categories/{id}',               [AdminController::class, 'deleteCategory']);
    $router->add('GET',    '/api/admin/orders',                        [AdminController::class, 'listOrders']);
    $router->add('GET',    '/api/admin/orders/{id}',                   [AdminController::class, 'getOrder']);
    $router->add('PUT',    '/api/admin/orders/{id}/status',            [AdminController::class, 'updateOrderStatus']);
    $router->add('PUT',    '/api/admin/orders/{id}/payment',           [AdminController::class, 'updatePaymentStatus']);
    $router->add('GET',    '/api/admin/customers',                     [AdminController::class, 'listCustomers']);
    $router->add('PUT',    '/api/admin/customers/{id}',                [AdminController::class, 'updateCustomer']);
    $router->add('GET',    '/api/admin/customers/{id}/orders',         [AdminController::class, 'customerOrders']);
    $router->add('GET',    '/api/admin/coupons',                       [AdminController::class, 'listCoupons']);
    $router->add('POST',   '/api/admin/coupons',                       [AdminController::class, 'saveCoupon']);
    $router->add('PUT',    '/api/admin/coupons/{id}',                  [AdminController::class, 'saveCoupon']);
    $router->add('DELETE', '/api/admin/coupons/{id}',                  [AdminController::class, 'deleteCoupon']);
    $router->add('GET',    '/api/admin/compatibility-rules',           [AdminController::class, 'listRules']);
    $router->add('POST',   '/api/admin/compatibility-rules',           [AdminController::class, 'saveRule']);
    $router->add('PUT',    '/api/admin/compatibility-rules/{id}',      [AdminController::class, 'saveRule']);
    $router->add('DELETE', '/api/admin/compatibility-rules/{id}',      [AdminController::class, 'deleteRule']);
    $router->add('GET',    '/api/admin/chat/threads',                  [ChatController::class, 'adminThreads']);
    $router->add('GET',    '/api/admin/chat/threads/{customerId}',     [ChatController::class, 'adminMessages']);
    $router->add('POST',   '/api/admin/chat/threads/{customerId}',     [ChatController::class, 'adminSend']);
    $router->add('GET',    '/api/admin/banners',                       [AdminController::class, 'listBanners']);
    $router->add('POST',   '/api/admin/banners',                       [AdminController::class, 'saveBanner']);
    $router->add('PUT',    '/api/admin/banners/{id}',                  [AdminController::class, 'saveBanner']);
    $router->add('POST',   '/api/admin/banners/{id}/image',            [AdminController::class, 'uploadBannerImage']);
    $router->add('DELETE', '/api/admin/banners/{id}',                  [AdminController::class, 'deleteBanner']);
    $router->add('GET',    '/api/admin/suggestions',                   [AdminController::class, 'listSuggestions']);
    $router->add('POST',   '/api/admin/suggestions',                   [AdminController::class, 'saveSuggestion']);
    $router->add('PUT',    '/api/admin/suggestions/{id}',              [AdminController::class, 'saveSuggestion']);
    $router->add('DELETE', '/api/admin/suggestions/{id}',              [AdminController::class, 'deleteSuggestion']);

    try {
        if (!$router->dispatch($method, $path)) {
            Response::error('Không tìm thấy endpoint API: ' . $path, 404);
        }
    } catch (\Throwable $e) {
        error_log('[API_ERROR] ' . $e->getMessage());
        Response::error(
            !empty($GLOBALS['APP_CONFIG']['debug']) ? $e->getMessage() : 'Có lỗi máy chủ xảy ra. Vui lòng thử lại.',
            500
        );
    }
    exit;
}

// Frontend SPA Shell (SEO-friendly, dynamic BASE_URL, CSRF meta)
Security::sendSecurityHeaders();
require BASE_PATH . '/frontend/views/app.php';
