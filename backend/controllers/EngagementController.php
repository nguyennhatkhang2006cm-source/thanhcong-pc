<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Database;
use App\Core\Request;
use App\Core\Response;
use App\Core\Security;
use PDO;

class EngagementController
{
    public static function listFavorites(): void
    {
        $user = Auth::requireCustomer();
        $pdo = Database::getConnection();
        $stmt = $pdo->prepare(
            "SELECT p.*, c.name AS category_name, c.slug AS category_slug, c.code AS category_code,
                    (SELECT pi.image_url FROM product_images pi WHERE pi.product_id = p.product_id ORDER BY pi.is_primary DESC, pi.sort_order ASC LIMIT 1) AS image_url
             FROM favorites f
             INNER JOIN products p ON p.product_id = f.product_id
             INNER JOIN categories c ON c.category_id = p.category_id
             WHERE f.user_id = ? AND p.status = 'active'
             ORDER BY f.created_at DESC"
        );
        $stmt->execute([(int)$user['user_id']]);
        Response::ok(array_map([ProductController::class, 'formatProductRow'], $stmt->fetchAll(PDO::FETCH_ASSOC)));
    }

    public static function toggleFavorite(): void
    {
        Security::requireCsrf();
        $user = Auth::requireCustomer();
        $b = Request::jsonBody();
        $productId = (int)($b['product_id'] ?? 0);
        if ($productId <= 0) {
            Response::error('Sản phẩm không hợp lệ.', 422);
        }
        $pdo = Database::getConnection();
        $chk = $pdo->prepare("SELECT favorite_id FROM favorites WHERE user_id = ? AND product_id = ? LIMIT 1");
        $chk->execute([(int)$user['user_id'], $productId]);
        $ex = $chk->fetchColumn();
        if ($ex) {
            $pdo->prepare("DELETE FROM favorites WHERE favorite_id = ?")->execute([(int)$ex]);
            $favorited = false;
            $msg = 'Đã xóa khỏi danh sách yêu thích.';
        } else {
            $pdo->prepare("INSERT INTO favorites (user_id, product_id) VALUES (?, ?)")->execute([(int)$user['user_id'], $productId]);
            $favorited = true;
            $msg = 'Đã thêm vào danh sách yêu thích.';
        }
        $all = $pdo->prepare("SELECT product_id FROM favorites WHERE user_id = ?");
        $all->execute([(int)$user['user_id']]);
        Response::ok([
            'favorited'    => $favorited,
            'favorite_ids' => array_map('intval', $all->fetchAll(PDO::FETCH_COLUMN)),
        ], $msg);
    }

    public static function addReview(array $params): void
    {
        Security::requireCsrf();
        $user = Auth::requireCustomer();
        $productId = (int)($params['id'] ?? 0);
        $b = Request::jsonBody();
        $rating = (int)($b['rating'] ?? 5);
        $comment = trim((string)($b['comment'] ?? ''));

        if ($productId <= 0 || $rating < 1 || $rating > 5) {
            Response::error('Vui lòng chọn số sao từ 1 đến 5.', 422);
        }
        if (mb_strlen($comment) < 5) {
            Response::error('Nội dung đánh giá tối thiểu 5 ký tự.', 422);
        }

        $pdo = Database::getConnection();
        $pChk = $pdo->prepare("SELECT product_id FROM products WHERE product_id = ? AND status = 'active' LIMIT 1");
        $pChk->execute([$productId]);
        if (!$pChk->fetchColumn()) {
            Response::error('Không tìm thấy sản phẩm.', 404);
        }

        $pdo->prepare("INSERT INTO reviews (product_id, user_id, rating, comment, is_approved) VALUES (?, ?, ?, ?, 1)")
            ->execute([$productId, (int)$user['user_id'], $rating, $comment]);

        // Cập nhật điểm trung bình và tổng số đánh giá
        $agg = $pdo->prepare("SELECT COUNT(*) AS cnt, COALESCE(AVG(rating),0) AS avg_r FROM reviews WHERE product_id = ? AND is_approved = 1");
        $agg->execute([$productId]);
        $stat = $agg->fetch(PDO::FETCH_ASSOC);
        $pdo->prepare("UPDATE products SET rating_avg = ?, review_count = ? WHERE product_id = ?")
            ->execute([round((float)$stat['avg_r'], 2), (int)$stat['cnt'], $productId]);

        Response::ok([
            'rating_avg'   => round((float)$stat['avg_r'], 2),
            'review_count' => (int)$stat['cnt'],
        ], 'Cảm ơn bạn đã gửi đánh giá sản phẩm!', 201);
    }
}
