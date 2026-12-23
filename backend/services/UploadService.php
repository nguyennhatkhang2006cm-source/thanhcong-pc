<?php
declare(strict_types=1);

namespace App\Services;

use App\Core\Database;
use RuntimeException;

class UploadService
{
    private const ALLOWED_MIMES = [
        'image/jpeg' => 'jpg',
        'image/png'  => 'png',
        'image/webp' => 'webp',
        'image/gif'  => 'gif',
    ];

    /**
     * Lưu ảnh upload bền vững trực tiếp vào cột image_data (LONGBLOB) của bảng product_images
     * giúp ảnh KHÔNG BAO GIỜ bị mất khi container Render/Railway khởi động lại hoặc redeploy!
     */
    public static function saveUploadedProductImage(int $productId, array $file, bool $isPrimary = true, string $altText = '', ?int $sortOrder = null): array
    {
        if (($file['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK) {
            throw new RuntimeException('Tải ảnh lên thất bại. Vui lòng thử lại.');
        }
        $maxBytes = (int)($GLOBALS['APP_CONFIG']['max_upload_bytes'] ?? (5 * 1024 * 1024));
        if ((int)$file['size'] <= 0 || (int)$file['size'] > $maxBytes) {
            throw new RuntimeException('Kích thước ảnh không hợp lệ (tối đa 5MB).');
        }

        $tmp = (string)$file['tmp_name'];
        $finfo = new \finfo(FILEINFO_MIME_TYPE);
        $mime = (string)$finfo->file($tmp);
        if (!isset(self::ALLOWED_MIMES[$mime])) {
            throw new RuntimeException('Chỉ hỗ trợ ảnh định dạng JPG, PNG, WebP hoặc GIF.');
        }

        $binary = file_get_contents($tmp);
        if ($binary === false || $binary === '') {
            throw new RuntimeException('Không thể đọc dữ liệu file ảnh.');
        }

        $pdo = Database::getConnection();
        if ($isPrimary) {
            $pdo->prepare("UPDATE product_images SET is_primary = 0 WHERE product_id = ?")->execute([$productId]);
            $order = 0;
        } elseif ($sortOrder !== null) {
            $order = $sortOrder;
        } else {
            $maxOrder = (int)$pdo->query("SELECT COALESCE(MAX(sort_order), 0) FROM product_images WHERE product_id = " . (int)$productId)->fetchColumn();
            $order = $maxOrder + 1;
        }

        // Chèn bản ghi trước để lấy image_id, sau đó gắn URL động media/image/{image_id}
        $ins = $pdo->prepare(
            "INSERT INTO product_images (product_id, image_url, image_data, mime_type, alt_text, is_primary, sort_order)
             VALUES (?, '', ?, ?, ?, ?, ?)"
        );
        $ins->bindValue(1, $productId, \PDO::PARAM_INT);
        $ins->bindValue(2, $binary, \PDO::PARAM_LOB);
        $ins->bindValue(3, $mime);
        $ins->bindValue(4, $altText);
        $ins->bindValue(5, $isPrimary ? 1 : 0, \PDO::PARAM_INT);
        $ins->bindValue(6, $order, \PDO::PARAM_INT);
        $ins->execute();

        $imageId = (int)$pdo->lastInsertId();
        $url = "media/image/{$imageId}";
        $pdo->prepare("UPDATE product_images SET image_url = ? WHERE image_id = ?")->execute([$url, $imageId]);

        return [
            'image_id'   => $imageId,
            'image_url'  => $url,
            'mime_type'  => $mime,
            'is_primary' => $isPrimary ? 1 : 0,
        ];
    }

    /**
     * Lưu ảnh banner upload trực tiếp vào cột image_data (LONGBLOB) của bảng site_banners
     * để không bị mất khi container Render/Railway khởi động lại hoặc redeploy.
     */
    public static function saveUploadedBannerImage(int $bannerId, array $file): array
    {
        if (($file['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK) {
            throw new RuntimeException('Tải ảnh banner thất bại. Vui lòng thử lại.');
        }
        $maxBytes = (int)($GLOBALS['APP_CONFIG']['max_upload_bytes'] ?? (5 * 1024 * 1024));
        if ((int)$file['size'] <= 0 || (int)$file['size'] > $maxBytes) {
            throw new RuntimeException('Kích thước ảnh banner không hợp lệ (tối đa 5MB).');
        }

        $tmp = (string)$file['tmp_name'];
        $finfo = new \finfo(FILEINFO_MIME_TYPE);
        $mime = (string)$finfo->file($tmp);
        if (!isset(self::ALLOWED_MIMES[$mime])) {
            throw new RuntimeException('Chỉ hỗ trợ ảnh định dạng JPG, PNG, WebP hoặc GIF.');
        }

        $binary = file_get_contents($tmp);
        if ($binary === false || $binary === '') {
            throw new RuntimeException('Không thể đọc dữ liệu file ảnh.');
        }

        $pdo = Database::getConnection();
        $chk = $pdo->prepare("SELECT banner_id FROM site_banners WHERE banner_id = ? LIMIT 1");
        $chk->execute([$bannerId]);
        if (!$chk->fetchColumn()) {
            throw new RuntimeException('Không tìm thấy banner cần cập nhật ảnh.');
        }

        $url = "media/banner/{$bannerId}?v=" . time();
        $upd = $pdo->prepare(
            "UPDATE site_banners SET image_data = ?, mime_type = ?, image_url = ?, updated_at = ? WHERE banner_id = ?"
        );
        $upd->bindValue(1, $binary, \PDO::PARAM_LOB);
        $upd->bindValue(2, $mime);
        $upd->bindValue(3, $url);
        $upd->bindValue(4, date('Y-m-d H:i:s'));
        $upd->bindValue(5, $bannerId, \PDO::PARAM_INT);
        $upd->execute();

        return [
            'banner_id' => $bannerId,
            'image_url' => $url,
            'mime_type' => $mime,
        ];
    }

    /**
     * Lưu ảnh danh mục upload trực tiếp vào cột image_data (LONGBLOB) của bảng categories.
     */
    public static function saveUploadedCategoryImage(int $categoryId, array $file): array
    {
        if (($file['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK) {
            throw new RuntimeException('Tải ảnh danh mục thất bại. Vui lòng thử lại.');
        }
        $maxBytes = (int)($GLOBALS['APP_CONFIG']['max_upload_bytes'] ?? (5 * 1024 * 1024));
        if ((int)$file['size'] <= 0 || (int)$file['size'] > $maxBytes) {
            throw new RuntimeException('Kích thước ảnh danh mục không hợp lệ (tối đa 5MB).');
        }

        $tmp = (string)$file['tmp_name'];
        $finfo = new \finfo(FILEINFO_MIME_TYPE);
        $mime = (string)$finfo->file($tmp);
        if (!isset(self::ALLOWED_MIMES[$mime])) {
            throw new RuntimeException('Chỉ hỗ trợ ảnh định dạng JPG, PNG, WebP hoặc GIF.');
        }

        $binary = file_get_contents($tmp);
        if ($binary === false || $binary === '') {
            throw new RuntimeException('Không thể đọc dữ liệu file ảnh.');
        }

        $pdo = Database::getConnection();
        $chk = $pdo->prepare("SELECT category_id FROM categories WHERE category_id = ? LIMIT 1");
        $chk->execute([$categoryId]);
        if (!$chk->fetchColumn()) {
            throw new RuntimeException('Không tìm thấy danh mục cần cập nhật ảnh.');
        }

        $url = "media/category/{$categoryId}?v=" . time();
        $upd = $pdo->prepare(
            "UPDATE categories SET image_data = ?, mime_type = ?, image_url = ? WHERE category_id = ?"
        );
        $upd->bindValue(1, $binary, \PDO::PARAM_LOB);
        $upd->bindValue(2, $mime);
        $upd->bindValue(3, $url);
        $upd->bindValue(4, $categoryId, \PDO::PARAM_INT);
        $upd->execute();

        return [
            'category_id' => $categoryId,
            'image_url'   => $url,
            'mime_type'   => $mime,
        ];
    }
}
