<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Database;
use App\Core\Response;
use App\Services\CompatibilityService;
use PDO;

class ProductController
{
    public static function formatProductRow(array $row): array
    {
        $row['product_id'] = (int)$row['product_id'];
        $row['category_id'] = (int)$row['category_id'];
        $row['price'] = (int)$row['price'];
        $row['sale_price'] = $row['sale_price'] !== null ? (int)$row['sale_price'] : null;
        $row['effective_price'] = $row['sale_price'] ?: $row['price'];
        $row['discount_percent'] = ($row['sale_price'] && $row['price'] > 0)
            ? (int)round((($row['price'] - $row['sale_price']) / $row['price']) * 100)
            : 0;
        $row['stock'] = (int)$row['stock'];
        $row['warranty_months'] = isset($row['warranty_months']) ? (int)$row['warranty_months'] : 36;
        $row['sold_count'] = (int)($row['sold_count'] ?? 0);
        $row['view_count'] = (int)($row['view_count'] ?? 0);
        $row['rating_avg'] = (float)($row['rating_avg'] ?? 0);
        $row['review_count'] = (int)($row['review_count'] ?? 0);
        $row['is_featured'] = (int)($row['is_featured'] ?? 0);
        $row['is_new'] = (int)($row['is_new'] ?? 0);
        return $row;
    }

    private static function baseSelect(): string
    {
        return "SELECT p.*, c.name AS category_name, c.slug AS category_slug, c.code AS category_code,
                       (SELECT pi.image_url FROM product_images pi WHERE pi.product_id = p.product_id ORDER BY pi.is_primary DESC, pi.sort_order ASC LIMIT 1) AS image_url
                FROM products p
                INNER JOIN categories c ON c.category_id = p.category_id";
    }

    public static function categories(): void
    {
        $pdo = Database::getConnection();
        $hasParent = Database::hasColumn('categories', 'parent_id');
        $parentExpr = $hasParent ? 'c.parent_id' : 'NULL AS parent_id';
        $countSql = $hasParent
            ? "(SELECT COUNT(*) FROM products p INNER JOIN categories pc ON pc.category_id = p.category_id WHERE (pc.category_id = c.category_id OR pc.parent_id = c.category_id) AND p.status = 'active')"
            : "(SELECT COUNT(*) FROM products p WHERE p.category_id = c.category_id AND p.status = 'active')";
        $stmt = $pdo->query(
            "SELECT c.category_id, {$parentExpr}, c.name, c.slug, c.code, c.description, c.icon_key, c.image_url, c.sort_order, c.is_active, c.created_at,
                    {$countSql} AS product_count
             FROM categories c
             WHERE c.is_active = 1
             ORDER BY c.sort_order ASC, c.category_id ASC"
        );
        Response::ok($stmt->fetchAll(PDO::FETCH_ASSOC));
    }

    public static function home(): void
    {
        $pdo = Database::getConnection();
        $hasParent = Database::hasColumn('categories', 'parent_id');
        $parentExpr = $hasParent ? 'c.parent_id' : 'NULL AS parent_id';
        $countSql = $hasParent
            ? "(SELECT COUNT(*) FROM products p INNER JOIN categories pc ON pc.category_id = p.category_id WHERE (pc.category_id = c.category_id OR pc.parent_id = c.category_id) AND p.status = 'active')"
            : "(SELECT COUNT(*) FROM products p WHERE p.category_id = c.category_id AND p.status = 'active')";
        $cats = $pdo->query(
            "SELECT c.category_id, {$parentExpr}, c.name, c.slug, c.code, c.description, c.icon_key, c.image_url, c.sort_order, c.is_active, c.created_at,
                    {$countSql} AS product_count
             FROM categories c WHERE c.is_active = 1 ORDER BY c.sort_order ASC, c.category_id ASC"
        )->fetchAll(PDO::FETCH_ASSOC);

        // Ưu tiên danh sách "Gợi ý nổi bật" do Admin cấu hình; nếu chưa cấu hình thì fallback theo is_featured = 1
        $curatedFeatured = [];
        $recommended = [];
        try {
            $sugStmt = $pdo->query(
                "SELECT p.*, c.name AS category_name, c.slug AS category_slug, c.code AS category_code,
                        (SELECT pi.image_url FROM product_images pi WHERE pi.product_id = p.product_id ORDER BY pi.is_primary DESC, pi.sort_order ASC LIMIT 1) AS image_url,
                        hs.section_key, hs.badge_text AS suggestion_badge, hs.reason_text AS suggestion_reason
                 FROM homepage_suggestions hs
                 INNER JOIN products p ON p.product_id = hs.product_id
                 INNER JOIN categories c ON c.category_id = p.category_id
                 WHERE hs.is_active = 1 AND p.status = 'active'
                 ORDER BY hs.sort_order ASC, hs.suggestion_id ASC"
            );
            foreach ($sugStmt->fetchAll(PDO::FETCH_ASSOC) as $sRow) {
                $formatted = self::formatProductRow($sRow);
                if (($sRow['section_key'] ?? 'featured') === 'recommended') {
                    $recommended[] = $formatted;
                } else {
                    $curatedFeatured[] = $formatted;
                }
            }
        } catch (\Throwable $e) {
            // Bỏ qua nếu bảng homepage_suggestions chưa tạo
        }

        if (!empty($curatedFeatured)) {
            $featured = array_slice($curatedFeatured, 0, 8);
        } else {
            $featured = array_map([self::class, 'formatProductRow'], $pdo->query(
                self::baseSelect() . " WHERE p.status = 'active' AND p.is_featured = 1 ORDER BY p.stock DESC, p.sold_count DESC LIMIT 8"
            )->fetchAll(PDO::FETCH_ASSOC));
        }

        $newest = array_map([self::class, 'formatProductRow'], $pdo->query(
            self::baseSelect() . " WHERE p.status = 'active' AND p.is_new = 1 ORDER BY p.created_at DESC, p.product_id DESC LIMIT 8"
        )->fetchAll(PDO::FETCH_ASSOC));

        $bestsellers = array_map([self::class, 'formatProductRow'], $pdo->query(
            self::baseSelect() . " WHERE p.status = 'active' ORDER BY p.sold_count DESC LIMIT 8"
        )->fetchAll(PDO::FETCH_ASSOC));

        $brands = $pdo->query("SELECT DISTINCT brand FROM products WHERE status = 'active' ORDER BY brand ASC")->fetchAll(PDO::FETCH_COLUMN);

        // Tải banner & thẻ gợi ý cạnh banner từ DB
        $heroSlides = [];
        $heroSides = [];
        $midBanners = [];
        try {
            $bStmt = $pdo->query(
                "SELECT banner_id, placement, badge_text, badge_variant, title, subtitle, image_url,
                        overlay_theme, cta_primary_text, cta_primary_link, cta_secondary_text, cta_secondary_link, sort_order
                 FROM site_banners
                 WHERE is_active = 1
                 ORDER BY sort_order ASC, banner_id ASC"
            );
            foreach ($bStmt->fetchAll(PDO::FETCH_ASSOC) as $bRow) {
                $bRow['banner_id'] = (int)$bRow['banner_id'];
                $bRow['sort_order'] = (int)$bRow['sort_order'];
                if ($bRow['placement'] === 'hero_side') {
                    $heroSides[] = $bRow;
                } elseif ($bRow['placement'] === 'mid_banner') {
                    $midBanners[] = $bRow;
                } else {
                    $heroSlides[] = $bRow;
                }
            }
        } catch (\Throwable $e) {
            // Bỏ qua nếu bảng site_banners chưa tạo
        }

        Response::ok([
            'categories'  => $cats,
            'featured'    => $featured,
            'newest'      => $newest,
            'bestsellers' => $bestsellers,
            'recommended' => $recommended,
            'brands'      => $brands,
            'banners'     => [
                'hero_slides' => $heroSlides,
                'hero_sides'  => $heroSides,
                'mid_banners' => $midBanners,
            ],
        ]);
    }

    public static function list(): void
    {
        $pdo = Database::getConnection();
        $where = ["p.status = 'active'"];
        $params = [];

        $q = trim((string)($_GET['q'] ?? ''));
        if ($q !== '') {
            $where[] = "(p.name LIKE ? OR p.sku LIKE ? OR p.brand LIKE ? OR p.short_description LIKE ?)";
            $like = "%{$q}%";
            array_push($params, $like, $like, $like, $like);
        }

        $category = trim((string)($_GET['category'] ?? ''));
        if ($category !== '') {
            $hasCatParent = Database::hasColumn('categories', 'parent_id');
            if (ctype_digit($category)) {
                $catId = (int)$category;
                if ($hasCatParent) {
                    $where[] = "(c.category_id = ? OR c.parent_id = ?)";
                    $params[] = $catId;
                    $params[] = $catId;
                } else {
                    $where[] = "p.category_id = ?";
                    $params[] = $catId;
                }
            } else {
                if ($hasCatParent) {
                    $where[] = "(c.slug = ? OR UPPER(c.code) = UPPER(?) OR c.parent_id IN (SELECT cp_id FROM (SELECT category_id AS cp_id FROM categories WHERE slug = ? OR UPPER(code) = UPPER(?)) AS cp_sub))";
                    $params[] = $category;
                    $params[] = $category;
                    $params[] = $category;
                    $params[] = $category;
                } else {
                    $where[] = "(c.slug = ? OR UPPER(c.code) = UPPER(?))";
                    $params[] = $category;
                    $params[] = $category;
                }
            }
        }

        $brand = trim((string)($_GET['brand'] ?? ''));
        if ($brand !== '') {
            $where[] = "p.brand = ?";
            $params[] = $brand;
        }

        $minPrice = isset($_GET['min_price']) && $_GET['min_price'] !== '' ? (int)$_GET['min_price'] : null;
        if ($minPrice !== null && $minPrice >= 0) {
            $where[] = "COALESCE(p.sale_price, p.price) >= ?";
            $params[] = $minPrice;
        }

        $maxPrice = isset($_GET['max_price']) && $_GET['max_price'] !== '' ? (int)$_GET['max_price'] : null;
        if ($maxPrice !== null && $maxPrice > 0) {
            $where[] = "COALESCE(p.sale_price, p.price) <= ?";
            $params[] = $maxPrice;
        }

        if (!empty($_GET['in_stock'])) {
            $where[] = "p.stock > 0";
        }
        if (!empty($_GET['sale_only'])) {
            $where[] = "p.sale_price IS NOT NULL AND p.sale_price < p.price";
        }

        $sort = (string)($_GET['sort'] ?? 'popular');
        $orderBy = match ($sort) {
            'price_asc'  => 'COALESCE(p.sale_price, p.price) ASC, p.product_id DESC',
            'price_desc' => 'COALESCE(p.sale_price, p.price) DESC, p.product_id DESC',
            'newest'     => 'p.is_new DESC, p.created_at DESC, p.product_id DESC',
            'bestseller' => 'p.sold_count DESC, p.view_count DESC',
            default      => 'p.is_featured DESC, p.sold_count DESC, p.product_id DESC',
        };

        $page = max(1, (int)($_GET['page'] ?? 1));
        $limit = min(48, max(4, (int)($_GET['limit'] ?? 12)));
        $offset = ($page - 1) * $limit;

        $whereSql = implode(' AND ', $where);
        $cntStmt = $pdo->prepare(
            "SELECT COUNT(*) FROM products p INNER JOIN categories c ON c.category_id = p.category_id WHERE {$whereSql}"
        );
        $cntStmt->execute($params);
        $total = (int)$cntStmt->fetchColumn();

        $sql = self::baseSelect() . " WHERE {$whereSql} ORDER BY {$orderBy} LIMIT {$limit} OFFSET {$offset}";
        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        $items = array_map([self::class, 'formatProductRow'], $stmt->fetchAll(PDO::FETCH_ASSOC));

        // Nạp spec nhanh (SOCKET / RAM_TYPE / WATTAGE / FORM_FACTOR) cho hiển thị thẻ sản phẩm
        if (!empty($items)) {
            $ids = array_column($items, 'product_id');
            $ph = implode(',', array_fill(0, count($ids), '?'));
            $spStmt = $pdo->prepare(
                "SELECT product_id, spec_key, spec_value FROM product_specs
                 WHERE product_id IN ({$ph})
                   AND spec_key IN ('SOCKET','CHIPSET','RAM_TYPE','FORM_FACTOR','MIN_PSU','WATTAGE','TDP','IGPU','STORAGE_INTERFACE','VRAM','VRAM_GB','CAPACITY_GB','SPEED_MHZ','REFRESH_RATE','COOLER_TYPE','PCIE_GEN')"
            );
            $spStmt->execute($ids);
            $specMap = [];
            foreach ($spStmt->fetchAll(PDO::FETCH_ASSOC) as $s) {
                $specMap[(int)$s['product_id']][] = $s;
            }
            foreach ($items as &$it) {
                $it['badges'] = $specMap[$it['product_id']] ?? [];
            }
        }

        $brands = $pdo->query("SELECT DISTINCT brand FROM products WHERE status = 'active' ORDER BY brand ASC")->fetchAll(PDO::FETCH_COLUMN);

        Response::ok([
            'items'      => $items,
            'brands'     => $brands,
            'pagination' => [
                'page'        => $page,
                'limit'       => $limit,
                'total'       => $total,
                'total_pages' => max(1, (int)ceil($total / $limit)),
            ],
        ]);
    }

    public static function detail(array $params): void
    {
        $slugOrId = (string)($params['id'] ?? '');
        $pdo = Database::getConnection();

        if (ctype_digit($slugOrId)) {
            $stmt = $pdo->prepare(self::baseSelect() . " WHERE p.product_id = ? LIMIT 1");
            $stmt->execute([(int)$slugOrId]);
        } else {
            $stmt = $pdo->prepare(self::baseSelect() . " WHERE p.slug = ? LIMIT 1");
            $stmt->execute([$slugOrId]);
        }
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        if (!$row || $row['status'] !== 'active') {
            Response::error('Không tìm thấy sản phẩm.', 404);
        }

        $product = self::formatProductRow($row);
        $pid = $product['product_id'];

        // Tăng lượt xem
        $pdo->prepare("UPDATE products SET view_count = view_count + 1 WHERE product_id = ?")->execute([$pid]);

        // Hình ảnh
        $imgStmt = $pdo->prepare(
            "SELECT image_id, image_url, alt_text, is_primary, sort_order
             FROM product_images WHERE product_id = ?
             ORDER BY is_primary DESC, sort_order ASC"
        );
        $imgStmt->execute([$pid]);
        $product['images'] = $imgStmt->fetchAll(PDO::FETCH_ASSOC);

        // Thông số chuẩn hóa
        $spStmt = $pdo->prepare(
            "SELECT spec_id, spec_key, spec_value FROM product_specs
             WHERE product_id = ? ORDER BY spec_id ASC"
        );
        $spStmt->execute([$pid]);
        $specs = $spStmt->fetchAll(PDO::FETCH_ASSOC);
        $product['specs'] = $specs;

        $requiresDiscreteGpu = false;
        $isBuildEligible = true;
        foreach ($specs as $sp) {
            if ($sp['spec_key'] === 'IGPU' && $sp['spec_value'] === 'NO') {
                $requiresDiscreteGpu = true;
            }
            if ($sp['spec_key'] === 'BUILD_ELIGIBLE' && $sp['spec_value'] === 'NO') {
                $isBuildEligible = false;
            }
        }
        $product['requires_discrete_gpu'] = $requiresDiscreteGpu;
        $product['is_build_eligible'] = $isBuildEligible;

        // Đánh giá đã duyệt
        $revStmt = $pdo->prepare(
            "SELECT r.review_id, r.rating, r.comment, r.created_at, u.full_name AS author_name
             FROM reviews r
             INNER JOIN users u ON u.user_id = r.user_id
             WHERE r.product_id = ? AND r.is_approved = 1
             ORDER BY r.created_at DESC"
        );
        $revStmt->execute([$pid]);
        $product['reviews'] = $revStmt->fetchAll(PDO::FETCH_ASSOC);

        // Kiểm tra yêu thích
        $user = Auth::user();
        $product['is_favorite'] = false;
        if ($user && ($user['role_name'] ?? '') === 'customer') {
            $f = $pdo->prepare("SELECT 1 FROM favorites WHERE user_id = ? AND product_id = ? LIMIT 1");
            $f->execute([(int)$user['user_id'], $pid]);
            $product['is_favorite'] = (bool)$f->fetchColumn();
        }

        // Gợi ý linh kiện tương thích tự động (đọc động từ DB!)
        $product['compatible_groups'] = CompatibilityService::getCompatibleForProduct($pid);

        Response::ok($product);
    }

    public static function coupons(): void
    {
        $pdo = Database::getConnection();
        $stmt = $pdo->query(
            "SELECT code, description, discount_type, discount_value, max_discount, min_order_amount, end_at
             FROM coupons
             WHERE is_active = 1 AND start_at <= NOW() AND end_at >= NOW()
               AND (usage_limit IS NULL OR used_count < usage_limit)
             ORDER BY min_order_amount ASC"
        );
        Response::ok($stmt->fetchAll(PDO::FETCH_ASSOC));
    }
}
