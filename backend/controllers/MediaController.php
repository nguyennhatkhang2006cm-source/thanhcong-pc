<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Database;
use PDO;

class MediaController
{
    /**
     * Phục vụ ảnh upload bền vững từ MySQL BLOB (không mất ảnh khi Render/Railway restart).
     */
    public static function serveImage(array $params): void
    {
        $imageId = (int)($params['id'] ?? 0);
        if ($imageId <= 0) {
            http_response_code(404);
            exit;
        }
        $pdo = Database::getConnection();
        $stmt = $pdo->prepare("SELECT image_data, mime_type FROM product_images WHERE image_id = ? LIMIT 1");
        $stmt->execute([$imageId]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        if (!$row || empty($row['image_data'])) {
            http_response_code(404);
            exit;
        }
        $mime = (string)($row['mime_type'] ?: 'image/jpeg');
        header("Content-Type: {$mime}");
        header('Cache-Control: public, max-age=604800, immutable');
        echo $row['image_data'];
        exit;
    }

    public static function serveBanner(array $params): void
    {
        $bannerId = (int)($params['id'] ?? 0);
        if ($bannerId <= 0) {
            http_response_code(404);
            exit;
        }
        $pdo = Database::getConnection();
        $stmt = $pdo->prepare("SELECT image_data, mime_type FROM site_banners WHERE banner_id = ? LIMIT 1");
        $stmt->execute([$bannerId]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        if (!$row || empty($row['image_data'])) {
            http_response_code(404);
            exit;
        }
        $mime = (string)($row['mime_type'] ?: 'image/jpeg');
        header("Content-Type: {$mime}");
        header('Cache-Control: public, max-age=604800, immutable');
        echo $row['image_data'];
        exit;
    }

    public static function serveCategory(array $params): void
    {
        $categoryId = (int)($params['id'] ?? 0);
        if ($categoryId <= 0) {
            http_response_code(404);
            exit;
        }
        $pdo = Database::getConnection();
        $stmt = $pdo->prepare("SELECT image_data, mime_type FROM categories WHERE category_id = ? LIMIT 1");
        $stmt->execute([$categoryId]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        if (!$row || empty($row['image_data'])) {
            http_response_code(404);
            exit;
        }
        $mime = (string)($row['mime_type'] ?: 'image/jpeg');
        header("Content-Type: {$mime}");
        header('Cache-Control: public, max-age=604800, immutable');
        echo $row['image_data'];
        exit;
    }
}
