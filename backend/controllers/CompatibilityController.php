<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Database;
use App\Core\Response;
use App\Services\CompatibilityService;
use PDO;

class CompatibilityController
{
    public static function compatibleForProduct(array $params): void
    {
        $id = (int)($params['id'] ?? 0);
        if ($id <= 0) {
            Response::error('ID sản phẩm không hợp lệ.', 400);
        }
        Response::ok(CompatibilityService::getCompatibleForProduct($id));
    }

    public static function compare(): void
    {
        $rawIds = (string)($_GET['ids'] ?? '');
        $ids = array_values(array_unique(array_filter(array_map('intval', explode(',', $rawIds)), static fn($x) => $x > 0)));
        if (empty($ids)) {
            Response::ok(['products' => [], 'spec_keys' => []]);
        }
        $ids = array_slice($ids, 0, 4);
        $pdo = Database::getConnection();
        $ph = implode(',', array_fill(0, count($ids), '?'));
        $stmt = $pdo->prepare(
            "SELECT p.*, c.name AS category_name, c.code AS category_code,
                    (SELECT pi.image_url FROM product_images pi WHERE pi.product_id = p.product_id ORDER BY pi.is_primary DESC, pi.sort_order ASC LIMIT 1) AS image_url
             FROM products p
             INNER JOIN categories c ON c.category_id = p.category_id
             WHERE p.product_id IN ({$ph}) AND p.status = 'active'"
        );
        $stmt->execute($ids);
        $products = array_map([ProductController::class, 'formatProductRow'], $stmt->fetchAll(PDO::FETCH_ASSOC));

        $allKeys = [];
        foreach ($products as &$p) {
            $s = $pdo->prepare("SELECT spec_key, spec_value FROM product_specs WHERE product_id = ?");
            $s->execute([$p['product_id']]);
            $map = [];
            foreach ($s->fetchAll(PDO::FETCH_ASSOC) as $row) {
                $k = (string)$row['spec_key'];
                $map[$k][] = (string)$row['spec_value'];
                $allKeys[$k] = true;
            }
            $p['spec_map'] = array_map(static fn($arr) => implode(', ', $arr), $map);
        }

        Response::ok([
            'products'  => $products,
            'spec_keys' => array_keys($allKeys),
        ]);
    }

    public static function buildByBudget(): void
    {
        $budget = max(5000000, min(200000000, (int)($_GET['budget'] ?? 25000000)));
        $platform = (string)($_GET['platform'] ?? 'ANY');
        Response::ok(CompatibilityService::buildPcByBudget($budget, $platform));
    }
}
