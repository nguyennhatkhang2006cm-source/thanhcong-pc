<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Database;
use App\Core\Request;
use App\Core\Response;
use App\Core\Security;
use App\Services\OrderService;
use App\Services\UploadService;
use PDO;

class AdminController
{
    // -----------------------------------------------------------------
    // 4.6 THỐNG KÊ & BÁO CÁO DOANH THU
    // -----------------------------------------------------------------
    public static function stats(): void
    {
        Auth::requireAdmin();
        $pdo = Database::getConnection();
        $period = (string)($_GET['period'] ?? 'month'); // day | month | year

        $totalRevenue = (int)$pdo->query(
            "SELECT COALESCE(SUM(total_amount),0) FROM orders WHERE status <> 'cancelled'"
        )->fetchColumn();
        $deliveredRevenue = (int)$pdo->query(
            "SELECT COALESCE(SUM(total_amount),0) FROM orders WHERE status = 'delivered'"
        )->fetchColumn();
        $totalOrders = (int)$pdo->query("SELECT COUNT(*) FROM orders")->fetchColumn();
        $pendingOrders = (int)$pdo->query("SELECT COUNT(*) FROM orders WHERE status = 'pending'")->fetchColumn();
        $totalCustomers = (int)$pdo->query(
            "SELECT COUNT(*) FROM users u INNER JOIN roles r ON r.role_id = u.role_id WHERE r.role_name = 'customer'"
        )->fetchColumn();
        $totalProducts = (int)$pdo->query("SELECT COUNT(*) FROM products")->fetchColumn();
        $lowStockCount = (int)$pdo->query("SELECT COUNT(*) FROM products WHERE stock <= 10")->fetchColumn();

        if ($period === 'day') {
            $chartStmt = $pdo->query(
                "SELECT DATE_FORMAT(created_at, '%d/%m') AS label,
                        DATE(created_at) AS sort_key,
                        COUNT(*) AS orders_count,
                        COALESCE(SUM(total_amount),0) AS revenue
                 FROM orders
                 WHERE status <> 'cancelled' AND created_at >= DATE_SUB(CURDATE(), INTERVAL 14 DAY)
                 GROUP BY DATE(created_at), DATE_FORMAT(created_at, '%d/%m')
                 ORDER BY sort_key ASC"
            );
        } elseif ($period === 'year') {
            $chartStmt = $pdo->query(
                "SELECT CAST(YEAR(created_at) AS CHAR) AS label,
                        YEAR(created_at) AS sort_key,
                        COUNT(*) AS orders_count,
                        COALESCE(SUM(total_amount),0) AS revenue
                 FROM orders
                 WHERE status <> 'cancelled'
                 GROUP BY YEAR(created_at)
                 ORDER BY sort_key ASC"
            );
        } else {
            $chartStmt = $pdo->query(
                "SELECT DATE_FORMAT(created_at, '%m/%Y') AS label,
                        DATE_FORMAT(created_at, '%Y-%m') AS sort_key,
                        COUNT(*) AS orders_count,
                        COALESCE(SUM(total_amount),0) AS revenue
                 FROM orders
                 WHERE status <> 'cancelled'
                 GROUP BY DATE_FORMAT(created_at, '%Y-%m'), DATE_FORMAT(created_at, '%m/%Y')
                 ORDER BY sort_key ASC
                 LIMIT 12"
            );
        }
        $chart = array_map(static function ($r) {
            return [
                'label'        => (string)$r['label'],
                'orders_count' => (int)$r['orders_count'],
                'revenue'      => (int)$r['revenue'],
            ];
        }, $chartStmt->fetchAll(PDO::FETCH_ASSOC));

        $topSelling = $pdo->query(
            "SELECT p.product_id, p.sku, p.name, p.brand, p.stock, p.sold_count,
                    COALESCE(p.sale_price, p.price) AS effective_price,
                    c.name AS category_name
             FROM products p
             INNER JOIN categories c ON c.category_id = p.category_id
             ORDER BY p.sold_count DESC
             LIMIT 8"
        )->fetchAll(PDO::FETCH_ASSOC);

        $inventory = $pdo->query(
            "SELECT p.product_id, p.sku, p.name, p.stock, p.status, c.name AS category_name
             FROM products p
             INNER JOIN categories c ON c.category_id = p.category_id
             ORDER BY p.stock ASC
             LIMIT 10"
        )->fetchAll(PDO::FETCH_ASSOC);

        $statusBreakdown = $pdo->query(
            "SELECT status, COUNT(*) AS cnt FROM orders GROUP BY status"
        )->fetchAll(PDO::FETCH_ASSOC);

        Response::ok([
            'summary' => [
                'total_revenue'     => $totalRevenue,
                'delivered_revenue' => $deliveredRevenue,
                'total_orders'      => $totalOrders,
                'pending_orders'    => $pendingOrders,
                'total_customers'   => $totalCustomers,
                'total_products'    => $totalProducts,
                'low_stock_count'   => $lowStockCount,
            ],
            'period'           => $period,
            'revenue_chart'    => $chart,
            'status_breakdown' => $statusBreakdown,
            'top_selling'      => $topSelling,
            'inventory_watch'  => $inventory,
        ]);
    }

    // -----------------------------------------------------------------
    // 4.1 QUẢN LÝ SẢN PHẨM + THÔNG SỐ CHUẨN HÓA + ẢNH
    // -----------------------------------------------------------------
    public static function listProducts(): void
    {
        Auth::requireAdmin();
        $pdo = Database::getConnection();
        $q = trim((string)($_GET['q'] ?? ''));
        $catId = isset($_GET['category_id']) && $_GET['category_id'] !== '' ? (int)$_GET['category_id'] : 0;

        $where = ['1=1'];
        $params = [];
        if ($q !== '') {
            $where[] = "(p.name LIKE ? OR p.sku LIKE ? OR p.brand LIKE ?)";
            $like = "%{$q}%";
            array_push($params, $like, $like, $like);
        }
        if ($catId > 0) {
            $where[] = "p.category_id = ?";
            $params[] = $catId;
        }
        $sql = "SELECT p.*, c.name AS category_name,
                       (SELECT pi.image_url FROM product_images pi WHERE pi.product_id = p.product_id ORDER BY pi.is_primary DESC, pi.sort_order ASC LIMIT 1) AS image_url,
                       (SELECT COUNT(*) FROM product_specs ps WHERE ps.product_id = p.product_id) AS specs_count
                FROM products p
                INNER JOIN categories c ON c.category_id = p.category_id
                WHERE " . implode(' AND ', $where) . "
                ORDER BY p.product_id DESC";
        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        $items = array_map([ProductController::class, 'formatProductRow'], $stmt->fetchAll(PDO::FETCH_ASSOC));
        Response::ok($items);
    }

    public static function getProduct(array $params): void
    {
        Auth::requireAdmin();
        $id = (int)($params['id'] ?? 0);
        $pdo = Database::getConnection();
        $stmt = $pdo->prepare("SELECT * FROM products WHERE product_id = ? LIMIT 1");
        $stmt->execute([$id]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        if (!$row) {
            Response::error('Không tìm thấy sản phẩm.', 404);
        }
        $product = ProductController::formatProductRow($row);
        $imgs = $pdo->prepare("SELECT image_id, image_url, alt_text, is_primary, sort_order FROM product_images WHERE product_id = ? ORDER BY is_primary DESC, sort_order ASC");
        $imgs->execute([$id]);
        $product['images'] = $imgs->fetchAll(PDO::FETCH_ASSOC);
        $sps = $pdo->prepare("SELECT spec_id, spec_key, spec_value FROM product_specs WHERE product_id = ? ORDER BY spec_id ASC");
        $sps->execute([$id]);
        $product['specs'] = $sps->fetchAll(PDO::FETCH_ASSOC);
        Response::ok($product);
    }

    private static function syncSpecs(PDO $pdo, int $productId, array $specs): void
    {
        $pdo->prepare("DELETE FROM product_specs WHERE product_id = ?")->execute([$productId]);
        $ins = $pdo->prepare("INSERT IGNORE INTO product_specs (product_id, spec_key, spec_value) VALUES (?, ?, ?)");
        foreach ($specs as $sp) {
            $k = Security::normalizeSpec((string)($sp['spec_key'] ?? ''));
            $v = Security::normalizeSpec((string)($sp['spec_value'] ?? ''));
            if ($k !== '' && $v !== '') {
                $ins->execute([$productId, $k, $v]);
            }
        }
    }

    public static function saveProduct(?array $params = null): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        $pdo = Database::getConnection();
        $id = isset($params['id']) ? (int)$params['id'] : 0;
        $b = Request::jsonBody();

        $catId = (int)($b['category_id'] ?? 0);
        $sku = strtoupper(trim((string)($b['sku'] ?? '')));
        $name = trim((string)($b['name'] ?? ''));
        $brand = trim((string)($b['brand'] ?? ''));
        $origin = trim((string)($b['origin'] ?? 'Chính hãng'));
        $warranty = max(0, (int)($b['warranty_months'] ?? 36));
        $price = max(0, (int)($b['price'] ?? 0));
        $salePrice = isset($b['sale_price']) && $b['sale_price'] !== '' && $b['sale_price'] !== null ? (int)$b['sale_price'] : null;
        $stock = max(0, (int)($b['stock'] ?? 0));
        $shortDesc = trim((string)($b['short_description'] ?? ''));
        $desc = trim((string)($b['description'] ?? ''));
        $isFeatured = !empty($b['is_featured']) ? 1 : 0;
        $isNew = !empty($b['is_new']) ? 1 : 0;
        $rawStatus = (string)($b['status'] ?? 'active');
        $status = in_array($rawStatus, ['active', 'inactive'], true) ? $rawStatus : 'active';
        $imageUrl = trim((string)($b['image_url'] ?? ''));

        if ($catId <= 0 || $sku === '' || $name === '' || $brand === '' || $price <= 0) {
            Response::error('Vui lòng nhập đầy đủ danh mục, mã SKU, tên sản phẩm, thương hiệu và giá bán.', 422);
        }
        if ($salePrice !== null && ($salePrice < 0 || $salePrice >= $price)) {
            Response::error('Giá khuyến mãi phải nhỏ hơn giá gốc.', 422);
        }

        $slug = Security::slugify($name);
        // Đảm bảo slug duy nhất
        $slugChk = $pdo->prepare("SELECT product_id FROM products WHERE slug = ? AND product_id <> ? LIMIT 1");
        $slugChk->execute([$slug, $id]);
        if ($slugChk->fetchColumn()) {
            $slug .= '-' . strtolower($sku);
        }

        try {
            $pdo->beginTransaction();
            if ($id > 0) {
                $upd = $pdo->prepare(
                    "UPDATE products
                     SET category_id = ?, sku = ?, name = ?, slug = ?, brand = ?, origin = ?, warranty_months = ?,
                         price = ?, sale_price = ?, stock = ?, short_description = ?, description = ?,
                         is_featured = ?, is_new = ?, status = ?
                     WHERE product_id = ?"
                );
                $upd->execute([$catId, $sku, $name, $slug, $brand, $origin, $warranty, $price, $salePrice, $stock, $shortDesc, $desc, $isFeatured, $isNew, $status, $id]);
                $productId = $id;
            } else {
                $ins = $pdo->prepare(
                    "INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
                     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
                );
                $ins->execute([$catId, $sku, $name, $slug, $brand, $origin, $warranty, $price, $salePrice, $stock, $shortDesc, $desc, $isFeatured, $isNew, $status]);
                $productId = (int)$pdo->lastInsertId();
            }

            if (isset($b['images']) && is_array($b['images'])) {
                $cleanUrls = [];
                foreach ($b['images'] as $im) {
                    $u = is_string($im) ? trim($im) : trim((string)($im['image_url'] ?? ''));
                    if ($u !== '') {
                        $cleanUrls[] = $u;
                    }
                }
                if ($id === 0) {
                    foreach ($cleanUrls as $idx => $u) {
                        $pdo->prepare("INSERT INTO product_images (product_id, image_url, alt_text, is_primary, sort_order) VALUES (?, ?, ?, ?, ?)")
                            ->execute([$productId, $u, $name, $idx === 0 ? 1 : 0, $idx]);
                    }
                } else {
                    // Khi sửa: chỉ thêm các URL mới chưa có trên sản phẩm (giữ nguyên ảnh đã upload/đang có)
                    $existingStmt = $pdo->prepare("SELECT image_url FROM product_images WHERE product_id = ?");
                    $existingStmt->execute([$productId]);
                    $existingSet = array_flip($existingStmt->fetchAll(PDO::FETCH_COLUMN));
                    $hasPrimary = (bool)$pdo->query("SELECT 1 FROM product_images WHERE product_id = {$productId} AND is_primary = 1 LIMIT 1")->fetchColumn();
                    $maxSort = (int)$pdo->query("SELECT COALESCE(MAX(sort_order), -1) FROM product_images WHERE product_id = {$productId}")->fetchColumn();
                    foreach ($cleanUrls as $u) {
                        if (isset($existingSet[$u])) {
                            continue;
                        }
                        $maxSort++;
                        $isPri = !$hasPrimary ? 1 : 0;
                        $hasPrimary = true;
                        $pdo->prepare("INSERT INTO product_images (product_id, image_url, alt_text, is_primary, sort_order) VALUES (?, ?, ?, ?, ?)")
                            ->execute([$productId, $u, $name, $isPri, $maxSort]);
                    }
                }
            } elseif ($imageUrl !== '') {
                $hasImg = $pdo->prepare("SELECT image_id FROM product_images WHERE product_id = ? AND is_primary = 1 LIMIT 1");
                $hasImg->execute([$productId]);
                $exImgId = $hasImg->fetchColumn();
                if ($exImgId) {
                    $pdo->prepare("UPDATE product_images SET image_url = ?, alt_text = ? WHERE image_id = ?")
                        ->execute([$imageUrl, $name, (int)$exImgId]);
                } else {
                    $pdo->prepare("INSERT INTO product_images (product_id, image_url, alt_text, is_primary, sort_order) VALUES (?, ?, ?, 1, 0)")
                        ->execute([$productId, $imageUrl, $name]);
                }
            }

            if (isset($b['specs']) && is_array($b['specs'])) {
                self::syncSpecs($pdo, $productId, $b['specs']);
            }
            $pdo->commit();
            Response::ok(['product_id' => $productId], $id > 0 ? 'Cập nhật sản phẩm thành công.' : 'Thêm sản phẩm mới thành công.', $id > 0 ? 200 : 201);
        } catch (\Throwable $e) {
            $pdo->rollBack();
            if (str_contains($e->getMessage(), 'Duplicate')) {
                Response::error('Mã SKU hoặc slug đã tồn tại trên hệ thống.', 409);
            }
            Response::error('Lỗi lưu sản phẩm: ' . $e->getMessage(), 400);
        }
    }

    public static function uploadImage(array $params): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        $productId = (int)($params['id'] ?? 0);
        if ($productId <= 0 || empty($_FILES['image'])) {
            Response::error('Vui lòng chọn file ảnh hợp lệ.', 422);
        }
        try {
            $pdo = Database::getConnection();
            $hasAny = (bool)$pdo->query("SELECT 1 FROM product_images WHERE product_id = {$productId} AND is_primary = 1 LIMIT 1")->fetchColumn();
            $isPrimary = !$hasAny || (($_POST['is_primary'] ?? '') === '1');
            $sortOrder = isset($_POST['sort_order']) ? (int)$_POST['sort_order'] : null;
            $saved = UploadService::saveUploadedProductImage($productId, $_FILES['image'], $isPrimary, trim((string)($_POST['alt_text'] ?? '')), $sortOrder);
            Response::ok($saved, 'Tải ảnh sản phẩm lên thành công (lưu bền vững trong CSDL).', 201);
        } catch (\Throwable $e) {
            Response::error($e->getMessage(), 400);
        }
    }

    public static function setPrimaryImage(array $params): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        $imageId = (int)($params['imageId'] ?? 0);
        $pdo = Database::getConnection();
        $stmt = $pdo->prepare("SELECT product_id FROM product_images WHERE image_id = ? LIMIT 1");
        $stmt->execute([$imageId]);
        $pid = (int)$stmt->fetchColumn();
        if ($pid <= 0) {
            Response::error('Không tìm thấy ảnh sản phẩm.', 404);
        }
        $pdo->prepare("UPDATE product_images SET is_primary = 0 WHERE product_id = ?")->execute([$pid]);
        $pdo->prepare("UPDATE product_images SET is_primary = 1, sort_order = 0 WHERE image_id = ?")->execute([$imageId]);
        Response::ok(['image_id' => $imageId], 'Đã đặt làm ảnh chính.');
    }

    public static function deleteImage(array $params): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        $imageId = (int)($params['imageId'] ?? 0);
        $pdo = Database::getConnection();
        $stmt = $pdo->prepare("SELECT product_id, is_primary FROM product_images WHERE image_id = ? LIMIT 1");
        $stmt->execute([$imageId]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        $pdo->prepare("DELETE FROM product_images WHERE image_id = ?")->execute([$imageId]);
        if ($row && (int)$row['is_primary'] === 1) {
            $pid = (int)$row['product_id'];
            $nextId = (int)$pdo->query("SELECT image_id FROM product_images WHERE product_id = {$pid} ORDER BY sort_order ASC, image_id ASC LIMIT 1")->fetchColumn();
            if ($nextId > 0) {
                $pdo->prepare("UPDATE product_images SET is_primary = 1 WHERE image_id = ?")->execute([$nextId]);
            }
        }
        Response::ok(null, 'Đã xóa ảnh sản phẩm.');
    }

    public static function deleteProduct(array $params): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        $id = (int)($params['id'] ?? 0);
        $pdo = Database::getConnection();
        // Nếu đã có trong đơn hàng, ẩn mềm để giữ nguyên lịch sử đơn
        $inOrder = $pdo->prepare("SELECT COUNT(*) FROM order_details WHERE product_id = ?");
        $inOrder->execute([$id]);
        if ((int)$inOrder->fetchColumn() > 0) {
            $pdo->prepare("UPDATE products SET status = 'inactive', stock = 0 WHERE product_id = ?")->execute([$id]);
            Response::ok(null, 'Sản phẩm đã nằm trong lịch sử đơn hàng nên hệ thống đã chuyển sang trạng thái Ngừng kinh doanh.');
        }
        $pdo->prepare("DELETE FROM products WHERE product_id = ?")->execute([$id]);
        Response::ok(null, 'Đã xóa sản phẩm thành công.');
    }

    // -----------------------------------------------------------------
    // 4.2 QUẢN LÝ DANH MỤC
    // -----------------------------------------------------------------
    public static function listCategories(): void
    {
        Auth::requireAdmin();
        $pdo = Database::getConnection();
        $hasParent = Database::hasColumn('categories', 'parent_id');
        $parentExpr = $hasParent ? 'c.parent_id' : 'NULL AS parent_id';
        $countSql = $hasParent
            ? "(SELECT COUNT(*) FROM products p INNER JOIN categories pc ON pc.category_id = p.category_id WHERE (pc.category_id = c.category_id OR pc.parent_id = c.category_id))"
            : "(SELECT COUNT(*) FROM products p WHERE p.category_id = c.category_id)";
        $rows = $pdo->query(
            "SELECT c.category_id, {$parentExpr}, c.name, c.slug, c.code, c.description, c.icon_key, c.image_url,
                    (c.image_data IS NOT NULL) AS has_uploaded_image,
                    c.sort_order, c.is_active, c.created_at,
                    {$countSql} AS product_count
             FROM categories c ORDER BY c.sort_order ASC, c.category_id ASC"
        )->fetchAll(PDO::FETCH_ASSOC);
        Response::ok($rows);
    }

    public static function saveCategory(?array $params = null): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        $id = isset($params['id']) ? (int)$params['id'] : 0;
        $b = Request::jsonBody();
        $parentId = !empty($b['parent_id']) ? (int)$b['parent_id'] : null;
        if ($parentId !== null && $id > 0 && $parentId === $id) {
            $parentId = null;
        }
        $name = trim((string)($b['name'] ?? ''));
        $code = Security::normalizeSpec((string)($b['code'] ?? ''));
        $desc = trim((string)($b['description'] ?? ''));
        $hasImageUrl = array_key_exists('image_url', $b);
        $imageUrl = $hasImageUrl ? trim((string)($b['image_url'] ?? '')) : null;
        $sortOrder = (int)($b['sort_order'] ?? 10);
        $isActive = !isset($b['is_active']) || !empty($b['is_active']) ? 1 : 0;

        if ($name === '' || $code === '') {
            Response::error('Vui lòng nhập tên danh mục và mã danh mục.', 422);
        }
        $slug = Security::slugify($name);
        $pdo = Database::getConnection();
        $hasParent = Database::hasColumn('categories', 'parent_id');
        try {
            if ($id > 0) {
                if ($hasImageUrl) {
                    if ($hasParent) {
                        $pdo->prepare("UPDATE categories SET parent_id = ?, name = ?, slug = ?, code = ?, description = ?, image_url = ?, sort_order = ?, is_active = ? WHERE category_id = ?")
                            ->execute([$parentId, $name, $slug, $code, $desc, $imageUrl !== '' ? $imageUrl : null, $sortOrder, $isActive, $id]);
                    } else {
                        $pdo->prepare("UPDATE categories SET name = ?, slug = ?, code = ?, description = ?, image_url = ?, sort_order = ?, is_active = ? WHERE category_id = ?")
                            ->execute([$name, $slug, $code, $desc, $imageUrl !== '' ? $imageUrl : null, $sortOrder, $isActive, $id]);
                    }
                } else {
                    if ($hasParent) {
                        $pdo->prepare("UPDATE categories SET parent_id = ?, name = ?, slug = ?, code = ?, description = ?, sort_order = ?, is_active = ? WHERE category_id = ?")
                            ->execute([$parentId, $name, $slug, $code, $desc, $sortOrder, $isActive, $id]);
                    } else {
                        $pdo->prepare("UPDATE categories SET name = ?, slug = ?, code = ?, description = ?, sort_order = ?, is_active = ? WHERE category_id = ?")
                            ->execute([$name, $slug, $code, $desc, $sortOrder, $isActive, $id]);
                    }
                }
            } else {
                if ($hasParent) {
                    $pdo->prepare("INSERT INTO categories (parent_id, name, slug, code, description, image_url, sort_order, is_active) VALUES (?, ?, ?, ?, ?, ?, ?, ?)")
                        ->execute([$parentId, $name, $slug, $code, $desc, ($imageUrl !== null && $imageUrl !== '') ? $imageUrl : null, $sortOrder, $isActive]);
                } else {
                    $pdo->prepare("INSERT INTO categories (name, slug, code, description, image_url, sort_order, is_active) VALUES (?, ?, ?, ?, ?, ?, ?)")
                        ->execute([$name, $slug, $code, $desc, ($imageUrl !== null && $imageUrl !== '') ? $imageUrl : null, $sortOrder, $isActive]);
                }
                $id = (int)$pdo->lastInsertId();
            }
            Response::ok(['category_id' => $id], 'Lưu danh mục thành công.');
        } catch (\Throwable $e) {
            Response::error('Mã hoặc tên danh mục đã tồn tại.', 409);
        }
    }

    public static function uploadCategoryImage(array $params): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        $categoryId = (int)($params['id'] ?? 0);
        if ($categoryId <= 0 || empty($_FILES['image'])) {
            Response::error('Vui lòng chọn file ảnh danh mục hợp lệ.', 422);
        }
        try {
            $saved = UploadService::saveUploadedCategoryImage($categoryId, $_FILES['image']);
            Response::ok($saved, 'Tải ảnh danh mục lên thành công (lưu bền vững trong CSDL).', 201);
        } catch (\Throwable $e) {
            Response::error($e->getMessage(), 400);
        }
    }

    public static function deleteCategory(array $params): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        $id = (int)($params['id'] ?? 0);
        $pdo = Database::getConnection();
        $cnt = $pdo->prepare("SELECT COUNT(*) FROM products WHERE category_id = ?");
        $cnt->execute([$id]);
        if ((int)$cnt->fetchColumn() > 0) {
            Response::error('Không thể xóa danh mục đang chứa sản phẩm. Hãy chuyển sản phẩm sang danh mục khác trước.', 400);
        }
        $pdo->prepare("DELETE FROM categories WHERE category_id = ?")->execute([$id]);
        Response::ok(null, 'Đã xóa danh mục.');
    }

    // -----------------------------------------------------------------
    // 4.3 QUẢN LÝ ĐƠN HÀNG
    // -----------------------------------------------------------------
    public static function listOrders(): void
    {
        Auth::requireAdmin();
        $pdo = Database::getConnection();
        $status = trim((string)($_GET['status'] ?? ''));
        $q = trim((string)($_GET['q'] ?? ''));
        $where = ['1=1'];
        $params = [];
        if ($status !== '' && in_array($status, ['pending','confirmed','shipping','delivered','cancelled'], true)) {
            $where[] = "o.status = ?";
            $params[] = $status;
        }
        if ($q !== '') {
            $where[] = "(o.order_code LIKE ? OR o.customer_name LIKE ? OR o.customer_phone LIKE ? OR u.email LIKE ?)";
            $like = "%{$q}%";
            array_push($params, $like, $like, $like, $like);
        }
        $stmt = $pdo->prepare(
            "SELECT o.*, u.email AS user_email, p.method AS payment_method, p.status AS payment_status,
                    (SELECT COALESCE(SUM(od.quantity),0) FROM order_details od WHERE od.order_id = o.order_id) AS item_qty
             FROM orders o
             LEFT JOIN users u ON u.user_id = o.user_id
             LEFT JOIN payments p ON p.order_id = o.order_id
             WHERE " . implode(' AND ', $where) . "
             ORDER BY o.created_at DESC, o.order_id DESC"
        );
        $stmt->execute($params);
        $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
        foreach ($rows as &$r) {
            $r = OrderService::enrichOrderRow($r);
        }
        Response::ok($rows);
    }

    public static function getOrder(array $params): void
    {
        Auth::requireAdmin();
        try {
            Response::ok(OrderService::getOrderDetail((int)($params['id'] ?? 0), null, true));
        } catch (\Throwable $e) {
            Response::error($e->getMessage(), 404);
        }
    }

    public static function updateOrderStatus(array $params): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        $id = (int)($params['id'] ?? 0);
        $b = Request::jsonBody();
        $status = (string)($b['status'] ?? '');
        $reason = trim((string)($b['reason'] ?? ''));

        if (!in_array($status, ['pending','confirmed','shipping','delivered','cancelled'], true)) {
            Response::error('Trạng thái đơn hàng không hợp lệ.', 422);
        }
        if ($status === 'cancelled') {
            try {
                Response::ok(OrderService::cancelOrder($id, null, true, $reason), 'Đã hủy đơn hàng.');
            } catch (\Throwable $e) {
                Response::error($e->getMessage(), 400);
            }
        }
        $pdo = Database::getConnection();
        $nowVn = date('Y-m-d H:i:s');
        $pdo->prepare("UPDATE orders SET status = ?, updated_at = ? WHERE order_id = ?")->execute([$status, $nowVn, $id]);
        if ($status === 'delivered') {
            $pdo->prepare("UPDATE payments SET status = 'paid', paid_at = COALESCE(paid_at, ?), updated_at = ? WHERE order_id = ?")
                ->execute([$nowVn, $nowVn, $id]);
        }
        Response::ok(OrderService::getOrderDetail($id, null, true), 'Đã cập nhật trạng thái đơn hàng.');
    }

    public static function updatePaymentStatus(array $params): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        $id = (int)($params['id'] ?? 0);
        $b = Request::jsonBody();
        $payStatus = (string)($b['payment_status'] ?? '');
        $txRef = trim((string)($b['transaction_ref'] ?? ''));

        if (!in_array($payStatus, ['unpaid', 'paid', 'refunded'], true)) {
            Response::error('Trạng thái thanh toán không hợp lệ.', 422);
        }

        $pdo = Database::getConnection();
        $nowVn = date('Y-m-d H:i:s');
        if ($payStatus === 'paid') {
            $pdo->prepare(
                "UPDATE payments
                 SET status = 'paid',
                     paid_at = COALESCE(paid_at, ?),
                     transaction_ref = CASE WHEN ? <> '' THEN ? ELSE transaction_ref END,
                     updated_at = ?
                 WHERE order_id = ?"
            )->execute([$nowVn, $txRef, $txRef, $nowVn, $id]);
        } else {
            $pdo->prepare("UPDATE payments SET status = ?, paid_at = IF(? = 'unpaid', NULL, paid_at), updated_at = ? WHERE order_id = ?")
                ->execute([$payStatus, $payStatus, $nowVn, $id]);
        }
        Response::ok(OrderService::getOrderDetail($id, null, true), 'Đã cập nhật trạng thái thanh toán.');
    }

    // -----------------------------------------------------------------
    // 4.4 QUẢN LÝ KHÁCH HÀNG
    // -----------------------------------------------------------------
    public static function listCustomers(): void
    {
        Auth::requireAdmin();
        $pdo = Database::getConnection();
        $q = trim((string)($_GET['q'] ?? ''));
        $where = ["r.role_name = 'customer'"];
        $params = [];
        if ($q !== '') {
            $where[] = "(u.full_name LIKE ? OR u.email LIKE ? OR u.phone LIKE ?)";
            $like = "%{$q}%";
            array_push($params, $like, $like, $like);
        }
        $stmt = $pdo->prepare(
            "SELECT u.user_id, u.full_name, u.email, u.phone, u.address, u.is_locked, u.last_login_at, u.created_at,
                    (SELECT COUNT(*) FROM orders o WHERE o.user_id = u.user_id) AS orders_count,
                    (SELECT COALESCE(SUM(o.total_amount),0) FROM orders o WHERE o.user_id = u.user_id AND o.status <> 'cancelled') AS total_spent
             FROM users u
             INNER JOIN roles r ON r.role_id = u.role_id
             WHERE " . implode(' AND ', $where) . "
             ORDER BY u.created_at DESC"
        );
        $stmt->execute($params);
        $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
        foreach ($rows as &$r) {
            $r['is_locked'] = (int)$r['is_locked'];
            $r['orders_count'] = (int)$r['orders_count'];
            $r['total_spent'] = (int)$r['total_spent'];
        }
        Response::ok($rows);
    }

    public static function updateCustomer(array $params): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        $id = (int)($params['id'] ?? 0);
        $b = Request::jsonBody();
        $pdo = Database::getConnection();

        $stmt = $pdo->prepare("SELECT u.user_id, r.role_name FROM users u INNER JOIN roles r ON r.role_id = u.role_id WHERE u.user_id = ? LIMIT 1");
        $stmt->execute([$id]);
        $target = $stmt->fetch(PDO::FETCH_ASSOC);
        if (!$target || $target['role_name'] !== 'customer') {
            Response::error('Không tìm thấy khách hàng.', 404);
        }

        if (isset($b['is_locked'])) {
            $locked = !empty($b['is_locked']) ? 1 : 0;
            $pdo->prepare("UPDATE users SET is_locked = ? WHERE user_id = ?")->execute([$locked, $id]);
            if ($locked === 1) {
                $pdo->prepare("UPDATE users SET remember_token_hash = NULL, remember_expires_at = NULL WHERE user_id = ?")->execute([$id]);
            }
        }
        if (isset($b['full_name'])) {
            $pdo->prepare("UPDATE users SET full_name = ?, phone = ?, address = ? WHERE user_id = ?")
                ->execute([trim((string)$b['full_name']), trim((string)($b['phone'] ?? '')), trim((string)($b['address'] ?? '')), $id]);
        }
        Response::ok(Auth::fetchUserById($id), 'Đã cập nhật thông tin khách hàng.');
    }

    public static function customerOrders(array $params): void
    {
        Auth::requireAdmin();
        $id = (int)($params['id'] ?? 0);
        $pdo = Database::getConnection();
        $stmt = $pdo->prepare(
            "SELECT o.*, p.method AS payment_method, p.status AS payment_status
             FROM orders o LEFT JOIN payments p ON p.order_id = o.order_id
             WHERE o.user_id = ? ORDER BY o.created_at DESC"
        );
        $stmt->execute([$id]);
        Response::ok($stmt->fetchAll(PDO::FETCH_ASSOC));
    }

    // -----------------------------------------------------------------
    // 4.5 QUẢN LÝ KHUYẾN MÃI (COUPONS)
    // -----------------------------------------------------------------
    public static function listCoupons(): void
    {
        Auth::requireAdmin();
        Response::ok(Database::getConnection()->query("SELECT * FROM coupons ORDER BY coupon_id DESC")->fetchAll(PDO::FETCH_ASSOC));
    }

    public static function saveCoupon(?array $params = null): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        $id = isset($params['id']) ? (int)$params['id'] : 0;
        $b = Request::jsonBody();

        $code = strtoupper(preg_replace('/\s+/', '', trim((string)($b['code'] ?? ''))) ?? '');
        $desc = trim((string)($b['description'] ?? ''));
        $type = ($b['discount_type'] ?? 'fixed') === 'percent' ? 'percent' : 'fixed';
        $val = (int)($b['discount_value'] ?? 0);
        $maxDisc = isset($b['max_discount']) && $b['max_discount'] !== '' && $b['max_discount'] !== null ? (int)$b['max_discount'] : null;
        $minOrder = max(0, (int)($b['min_order_amount'] ?? 0));
        $limit = isset($b['usage_limit']) && $b['usage_limit'] !== '' && $b['usage_limit'] !== null ? (int)$b['usage_limit'] : null;
        $startAt = str_replace('T', ' ', trim((string)($b['start_at'] ?? date('Y-m-d 00:00:00'))));
        $endAt = str_replace('T', ' ', trim((string)($b['end_at'] ?? date('Y-m-d 23:59:59', strtotime('+1 year')))));
        $isActive = !isset($b['is_active']) || !empty($b['is_active']) ? 1 : 0;

        if ($code === '' || $val <= 0) {
            Response::error('Vui lòng nhập mã giảm giá và giá trị giảm hợp lệ.', 422);
        }
        if ($type === 'percent' && $val > 90) {
            Response::error('Giảm theo phần trăm tối đa 90%.', 422);
        }
        if (strlen($startAt) === 16) $startAt .= ':00';
        if (strlen($endAt) === 16) $endAt .= ':59';

        $pdo = Database::getConnection();
        try {
            if ($id > 0) {
                $pdo->prepare(
                    "UPDATE coupons SET code = ?, description = ?, discount_type = ?, discount_value = ?, max_discount = ?,
                                        min_order_amount = ?, usage_limit = ?, start_at = ?, end_at = ?, is_active = ?
                     WHERE coupon_id = ?"
                )->execute([$code, $desc, $type, $val, $maxDisc, $minOrder, $limit, $startAt, $endAt, $isActive, $id]);
            } else {
                $pdo->prepare(
                    "INSERT INTO coupons (code, description, discount_type, discount_value, max_discount, min_order_amount, usage_limit, start_at, end_at, is_active)
                     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
                )->execute([$code, $desc, $type, $val, $maxDisc, $minOrder, $limit, $startAt, $endAt, $isActive]);
                $id = (int)$pdo->lastInsertId();
            }
            Response::ok(['coupon_id' => $id], 'Lưu mã giảm giá thành công.');
        } catch (\Throwable $e) {
            Response::error('Mã giảm giá đã tồn tại hoặc thời gian không hợp lệ.', 409);
        }
    }

    public static function deleteCoupon(array $params): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        Database::getConnection()->prepare("DELETE FROM coupons WHERE coupon_id = ?")->execute([(int)($params['id'] ?? 0)]);
        Response::ok(null, 'Đã xóa mã giảm giá.');
    }

    // -----------------------------------------------------------------
    // 4.7 QUẢN LÝ QUY TẮC TƯƠNG THÍCH
    // -----------------------------------------------------------------
    public static function listRules(): void
    {
        Auth::requireAdmin();
        $pdo = Database::getConnection();
        $rows = $pdo->query(
            "SELECT r.*, sc.name AS source_category_name, sc.code AS source_category_code,
                    tc.name AS target_category_name, tc.code AS target_category_code
             FROM compatibility_rules r
             INNER JOIN categories sc ON sc.category_id = r.source_category_id
             INNER JOIN categories tc ON tc.category_id = r.target_category_id
             ORDER BY r.source_category_id ASC, r.rule_id ASC"
        )->fetchAll(PDO::FETCH_ASSOC);
        Response::ok($rows);
    }

    public static function saveRule(?array $params = null): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        $id = isset($params['id']) ? (int)$params['id'] : 0;
        $b = Request::jsonBody();

        $srcCat = (int)($b['source_category_id'] ?? 0);
        $srcKey = Security::normalizeSpec((string)($b['source_spec_key'] ?? ''));
        $tgtCat = (int)($b['target_category_id'] ?? 0);
        $tgtKey = Security::normalizeSpec((string)($b['target_spec_key'] ?? ''));
        $matchType = ($b['match_type'] ?? '=') === '>=' ? '>=' : '=';

        if ($srcCat <= 0 || $tgtCat <= 0 || $srcKey === '' || $tgtKey === '') {
            Response::error('Vui lòng chọn đầy đủ danh mục nguồn, đích và khóa thông số chuẩn hóa.', 422);
        }

        $pdo = Database::getConnection();
        try {
            if ($id > 0) {
                $pdo->prepare(
                    "UPDATE compatibility_rules
                     SET source_category_id = ?, source_spec_key = ?, target_category_id = ?, target_spec_key = ?, match_type = ?
                     WHERE rule_id = ?"
                )->execute([$srcCat, $srcKey, $tgtCat, $tgtKey, $matchType, $id]);
            } else {
                $pdo->prepare(
                    "INSERT INTO compatibility_rules (source_category_id, source_spec_key, target_category_id, target_spec_key, match_type)
                     VALUES (?, ?, ?, ?, ?)"
                )->execute([$srcCat, $srcKey, $tgtCat, $tgtKey, $matchType]);
                $id = (int)$pdo->lastInsertId();
            }
            Response::ok(['rule_id' => $id], 'Lưu quy tắc tương thích thành công.');
        } catch (\Throwable $e) {
            Response::error('Quy tắc tương thích này đã tồn tại.', 409);
        }
    }

    public static function deleteRule(array $params): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        Database::getConnection()->prepare("DELETE FROM compatibility_rules WHERE rule_id = ?")->execute([(int)($params['id'] ?? 0)]);
        Response::ok(null, 'Đã xóa quy tắc tương thích.');
    }

    // -----------------------------------------------------------------
    // 4.8 QUẢN LÝ BANNER TRANG WEB & GỢI Ý SẢN PHẨM TRANG CHỦ
    // -----------------------------------------------------------------
    public static function listBanners(): void
    {
        Auth::requireAdmin();
        $pdo = Database::getConnection();
        $rows = $pdo->query(
            "SELECT banner_id, placement, badge_text, badge_variant, title, subtitle, image_url,
                    (image_data IS NOT NULL) AS has_uploaded_image,
                    overlay_theme, cta_primary_text, cta_primary_link,
                    cta_secondary_text, cta_secondary_link, sort_order, is_active, created_at, updated_at
             FROM site_banners
             ORDER BY FIELD(placement, 'hero_slide', 'hero_side', 'mid_banner'), sort_order ASC, banner_id ASC"
        )->fetchAll(PDO::FETCH_ASSOC);
        foreach ($rows as &$r) {
            $r['banner_id'] = (int)$r['banner_id'];
            $r['sort_order'] = (int)$r['sort_order'];
            $r['is_active'] = (int)$r['is_active'];
            $r['has_uploaded_image'] = (int)$r['has_uploaded_image'];
        }
        Response::ok($rows);
    }

    public static function saveBanner(?array $params = null): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        $id = isset($params['id']) ? (int)$params['id'] : 0;
        $b = Request::jsonBody();

        $placement = (string)($b['placement'] ?? 'hero_slide');
        if (!in_array($placement, ['hero_slide', 'hero_side', 'mid_banner'], true)) {
            $placement = 'hero_slide';
        }
        $badgeText = trim((string)($b['badge_text'] ?? ''));
        $badgeVariant = (string)($b['badge_variant'] ?? 'primary');
        if (!in_array($badgeVariant, ['primary', 'success', 'warning'], true)) {
            $badgeVariant = 'primary';
        }
        $title = trim((string)($b['title'] ?? ''));
        $subtitle = trim((string)($b['subtitle'] ?? ''));
        $imageUrl = trim((string)($b['image_url'] ?? ''));
        $overlayTheme = (string)($b['overlay_theme'] ?? 'dark');
        if (!in_array($overlayTheme, ['dark', 'light', 'light-side'], true)) {
            $overlayTheme = 'dark';
        }
        $cta1Text = trim((string)($b['cta_primary_text'] ?? ''));
        $cta1Link = trim((string)($b['cta_primary_link'] ?? ''));
        $cta2Text = trim((string)($b['cta_secondary_text'] ?? ''));
        $cta2Link = trim((string)($b['cta_secondary_link'] ?? ''));
        $sortOrder = (int)($b['sort_order'] ?? 0);
        $isActive = !isset($b['is_active']) || !empty($b['is_active']) ? 1 : 0;

        if ($title === '') {
            Response::error('Vui lòng nhập tiêu đề cho banner / thẻ gợi ý.', 422);
        }

        $pdo = Database::getConnection();
        $nowVn = date('Y-m-d H:i:s');
        if ($id > 0) {
            $chk = $pdo->prepare("SELECT banner_id, image_url FROM site_banners WHERE banner_id = ? LIMIT 1");
            $chk->execute([$id]);
            $ex = $chk->fetch(PDO::FETCH_ASSOC);
            if (!$ex) {
                Response::error('Không tìm thấy banner.', 404);
            }
            $pdo->prepare(
                "UPDATE site_banners
                 SET placement = ?, badge_text = ?, badge_variant = ?, title = ?, subtitle = ?, image_url = ?,
                     overlay_theme = ?, cta_primary_text = ?, cta_primary_link = ?,
                     cta_secondary_text = ?, cta_secondary_link = ?, sort_order = ?, is_active = ?, updated_at = ?
                 WHERE banner_id = ?"
            )->execute([
                $placement, $badgeText ?: null, $badgeVariant, $title, $subtitle ?: null, $imageUrl ?: null,
                $overlayTheme, $cta1Text ?: null, $cta1Link ?: null,
                $cta2Text ?: null, $cta2Link ?: null, $sortOrder, $isActive, $nowVn, $id,
            ]);
            Response::ok(['banner_id' => $id], 'Cập nhật banner thành công.');
        } else {
            $pdo->prepare(
                "INSERT INTO site_banners (placement, badge_text, badge_variant, title, subtitle, image_url, overlay_theme,
                                           cta_primary_text, cta_primary_link, cta_secondary_text, cta_secondary_link,
                                           sort_order, is_active, created_at, updated_at)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            )->execute([
                $placement, $badgeText ?: null, $badgeVariant, $title, $subtitle ?: null, $imageUrl ?: null,
                $overlayTheme, $cta1Text ?: null, $cta1Link ?: null,
                $cta2Text ?: null, $cta2Link ?: null, $sortOrder, $isActive, $nowVn, $nowVn,
            ]);
            $newId = (int)$pdo->lastInsertId();
            Response::ok(['banner_id' => $newId], 'Thêm banner mới thành công.', 201);
        }
    }

    public static function uploadBannerImage(array $params): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        $bannerId = (int)($params['id'] ?? 0);
        if ($bannerId <= 0 || empty($_FILES['image'])) {
            Response::error('Vui lòng chọn file ảnh banner hợp lệ.', 422);
        }
        try {
            $saved = UploadService::saveUploadedBannerImage($bannerId, $_FILES['image']);
            Response::ok($saved, 'Tải ảnh banner lên thành công (lưu bền vững trong CSDL).', 201);
        } catch (\Throwable $e) {
            Response::error($e->getMessage(), 400);
        }
    }

    public static function deleteBanner(array $params): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        Database::getConnection()->prepare("DELETE FROM site_banners WHERE banner_id = ?")->execute([(int)($params['id'] ?? 0)]);
        Response::ok(null, 'Đã xóa banner.');
    }

    public static function listSuggestions(): void
    {
        Auth::requireAdmin();
        $pdo = Database::getConnection();
        $suggestions = $pdo->query(
            "SELECT hs.suggestion_id, hs.section_key, hs.product_id, hs.badge_text, hs.reason_text,
                    hs.sort_order, hs.is_active, hs.created_at,
                    p.sku, p.name AS product_name, p.price, p.sale_price, p.stock, p.status AS product_status,
                    c.name AS category_name,
                    (SELECT pi.image_url FROM product_images pi WHERE pi.product_id = p.product_id ORDER BY pi.is_primary DESC, pi.sort_order ASC LIMIT 1) AS image_url
             FROM homepage_suggestions hs
             INNER JOIN products p ON p.product_id = hs.product_id
             INNER JOIN categories c ON c.category_id = p.category_id
             ORDER BY FIELD(hs.section_key, 'featured', 'recommended'), hs.sort_order ASC, hs.suggestion_id ASC"
        )->fetchAll(PDO::FETCH_ASSOC);

        foreach ($suggestions as &$s) {
            $s['suggestion_id'] = (int)$s['suggestion_id'];
            $s['product_id'] = (int)$s['product_id'];
            $s['price'] = (int)$s['price'];
            $s['sale_price'] = $s['sale_price'] !== null ? (int)$s['sale_price'] : null;
            $s['stock'] = (int)$s['stock'];
            $s['sort_order'] = (int)$s['sort_order'];
            $s['is_active'] = (int)$s['is_active'];
        }

        $products = $pdo->query(
            "SELECT p.product_id, p.sku, p.name, p.price, p.sale_price, p.stock, p.is_featured, p.status,
                    c.name AS category_name
             FROM products p
             INNER JOIN categories c ON c.category_id = p.category_id
             ORDER BY p.product_id DESC"
        )->fetchAll(PDO::FETCH_ASSOC);

        Response::ok([
            'suggestions' => $suggestions,
            'products'    => $products,
        ]);
    }

    public static function saveSuggestion(?array $params = null): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        $id = isset($params['id']) ? (int)$params['id'] : 0;
        $b = Request::jsonBody();

        $sectionKey = ($b['section_key'] ?? 'featured') === 'recommended' ? 'recommended' : 'featured';
        $productId = (int)($b['product_id'] ?? 0);
        $badgeText = trim((string)($b['badge_text'] ?? ''));
        $reasonText = trim((string)($b['reason_text'] ?? ''));
        $sortOrder = (int)($b['sort_order'] ?? 0);
        $isActive = !isset($b['is_active']) || !empty($b['is_active']) ? 1 : 0;

        if ($productId <= 0 && $id <= 0) {
            Response::error('Vui lòng chọn sản phẩm cần gợi ý.', 422);
        }

        $pdo = Database::getConnection();
        $nowVn = date('Y-m-d H:i:s');
        if ($id > 0) {
            $pdo->prepare(
                "UPDATE homepage_suggestions
                 SET section_key = ?, badge_text = ?, reason_text = ?, sort_order = ?, is_active = ?
                 WHERE suggestion_id = ?"
            )->execute([$sectionKey, $badgeText ?: null, $reasonText ?: null, $sortOrder, $isActive, $id]);
            Response::ok(['suggestion_id' => $id], 'Cập nhật gợi ý sản phẩm thành công.');
        }

        $chkProd = $pdo->prepare("SELECT product_id FROM products WHERE product_id = ? LIMIT 1");
        $chkProd->execute([$productId]);
        if (!$chkProd->fetchColumn()) {
            Response::error('Sản phẩm được chọn không tồn tại.', 404);
        }

        $pdo->prepare(
            "INSERT INTO homepage_suggestions (section_key, product_id, badge_text, reason_text, sort_order, is_active, created_at)
             VALUES (?, ?, ?, ?, ?, ?, ?)
             ON DUPLICATE KEY UPDATE
                badge_text = VALUES(badge_text),
                reason_text = VALUES(reason_text),
                sort_order = VALUES(sort_order),
                is_active = VALUES(is_active)"
        )->execute([$sectionKey, $productId, $badgeText ?: null, $reasonText ?: null, $sortOrder, $isActive, $nowVn]);

        $newId = (int)$pdo->lastInsertId();
        if ($newId <= 0) {
            $getStmt = $pdo->prepare("SELECT suggestion_id FROM homepage_suggestions WHERE section_key = ? AND product_id = ? LIMIT 1");
            $getStmt->execute([$sectionKey, $productId]);
            $newId = (int)$getStmt->fetchColumn();
        }
        Response::ok(['suggestion_id' => $newId], 'Đã lưu sản phẩm vào danh sách gợi ý trang chủ.', 201);
    }

    public static function deleteSuggestion(array $params): void
    {
        Security::requireCsrf();
        Auth::requireAdmin();
        Database::getConnection()->prepare("DELETE FROM homepage_suggestions WHERE suggestion_id = ?")->execute([(int)($params['id'] ?? 0)]);
        Response::ok(null, 'Đã gỡ sản phẩm khỏi danh sách gợi ý.');
    }
}
