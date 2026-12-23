<?php
declare(strict_types=1);

namespace App\Services;

use App\Core\Database;
use PDO;
use RuntimeException;

class CartService
{
    public static function getOrCreateCartId(int $userId): int
    {
        $pdo = Database::getConnection();
        $stmt = $pdo->prepare("SELECT cart_id FROM carts WHERE user_id = ? LIMIT 1");
        $stmt->execute([$userId]);
        $id = $stmt->fetchColumn();
        if ($id) {
            return (int)$id;
        }
        $ins = $pdo->prepare("INSERT INTO carts (user_id) VALUES (?)");
        $ins->execute([$userId]);
        return (int)$pdo->lastInsertId();
    }

    public static function getCart(int $userId): array
    {
        $pdo = Database::getConnection();
        $cartId = self::getOrCreateCartId($userId);

        $stmt = $pdo->prepare(
            "SELECT cd.cart_detail_id, cd.product_id, cd.quantity,
                    p.sku, p.name, p.slug, p.brand, p.price, p.sale_price, p.stock, p.status,
                    c.name AS category_name,
                    (SELECT pi.image_url FROM product_images pi WHERE pi.product_id = p.product_id ORDER BY pi.is_primary DESC, pi.sort_order ASC LIMIT 1) AS image_url
             FROM cart_details cd
             INNER JOIN products p ON p.product_id = cd.product_id
             INNER JOIN categories c ON c.category_id = p.category_id
             WHERE cd.cart_id = ?
             ORDER BY cd.added_at DESC"
        );
        $stmt->execute([$cartId]);
        $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

        $items = [];
        $subtotal = 0;
        $totalQty = 0;

        foreach ($rows as $row) {
            $unitPrice = (int)($row['sale_price'] ?: $row['price']);
            $qty = (int)$row['quantity'];
            $stock = (int)$row['stock'];
            $lineTotal = $unitPrice * $qty;
            $subtotal += $lineTotal;
            $totalQty += $qty;
            $items[] = [
                'cart_detail_id' => (int)$row['cart_detail_id'],
                'product_id'     => (int)$row['product_id'],
                'sku'            => $row['sku'],
                'name'           => $row['name'],
                'slug'           => $row['slug'],
                'brand'          => $row['brand'],
                'category_name'  => $row['category_name'],
                'image_url'      => $row['image_url'],
                'price'          => (int)$row['price'],
                'sale_price'     => $row['sale_price'] !== null ? (int)$row['sale_price'] : null,
                'unit_price'     => $unitPrice,
                'quantity'       => $qty,
                'stock'          => $stock,
                'available'      => ($row['status'] === 'active' && $stock >= $qty && $stock > 0),
                'line_total'     => $lineTotal,
            ];
        }

        return [
            'cart_id'     => $cartId,
            'items'       => $items,
            'total_items' => $totalQty,
            'subtotal'    => $subtotal,
        ];
    }

    public static function addItem(int $userId, int $productId, int $quantity = 1): array
    {
        if ($quantity < 1) {
            throw new RuntimeException('Số lượng phải lớn hơn hoặc bằng 1.');
        }
        $pdo = Database::getConnection();
        $cartId = self::getOrCreateCartId($userId);

        $pStmt = $pdo->prepare("SELECT product_id, name, stock, status FROM products WHERE product_id = ? LIMIT 1");
        $pStmt->execute([$productId]);
        $product = $pStmt->fetch(PDO::FETCH_ASSOC);
        if (!$product || $product['status'] !== 'active') {
            throw new RuntimeException('Sản phẩm không tồn tại hoặc đã ngừng kinh doanh.');
        }
        $stock = (int)$product['stock'];
        if ($stock <= 0) {
            throw new RuntimeException("Sản phẩm \"{$product['name']}\" hiện đã hết hàng.");
        }

        $exStmt = $pdo->prepare("SELECT cart_detail_id, quantity FROM cart_details WHERE cart_id = ? AND product_id = ? LIMIT 1");
        $exStmt->execute([$cartId, $productId]);
        $existing = $exStmt->fetch(PDO::FETCH_ASSOC);

        if ($existing) {
            $newQty = (int)$existing['quantity'] + $quantity;
            if ($newQty > $stock) {
                throw new RuntimeException("Số lượng vượt quá tồn kho hiện có ({$stock} sản phẩm).");
            }
            $pdo->prepare("UPDATE cart_details SET quantity = ? WHERE cart_detail_id = ?")
                ->execute([$newQty, (int)$existing['cart_detail_id']]);
        } else {
            if ($quantity > $stock) {
                throw new RuntimeException("Số lượng vượt quá tồn kho hiện có ({$stock} sản phẩm).");
            }
            $pdo->prepare("INSERT INTO cart_details (cart_id, product_id, quantity) VALUES (?, ?, ?)")
                ->execute([$cartId, $productId, $quantity]);
        }

        return self::getCart($userId);
    }

    public static function updateItem(int $userId, int $productId, int $quantity): array
    {
        $pdo = Database::getConnection();
        $cartId = self::getOrCreateCartId($userId);

        if ($quantity <= 0) {
            return self::removeItem($userId, $productId);
        }

        $pStmt = $pdo->prepare("SELECT stock, status FROM products WHERE product_id = ? LIMIT 1");
        $pStmt->execute([$productId]);
        $product = $pStmt->fetch(PDO::FETCH_ASSOC);
        if (!$product || $product['status'] !== 'active') {
            throw new RuntimeException('Sản phẩm không còn kinh doanh.');
        }
        $stock = (int)$product['stock'];
        if ($quantity > $stock) {
            throw new RuntimeException("Tồn kho chỉ còn {$stock} sản phẩm.");
        }

        $pdo->prepare("UPDATE cart_details SET quantity = ? WHERE cart_id = ? AND product_id = ?")
            ->execute([$quantity, $cartId, $productId]);

        return self::getCart($userId);
    }

    public static function removeItem(int $userId, int $productId): array
    {
        $pdo = Database::getConnection();
        $cartId = self::getOrCreateCartId($userId);
        $pdo->prepare("DELETE FROM cart_details WHERE cart_id = ? AND product_id = ?")->execute([$cartId, $productId]);
        return self::getCart($userId);
    }

    public static function clear(int $userId): array
    {
        $pdo = Database::getConnection();
        $cartId = self::getOrCreateCartId($userId);
        $pdo->prepare("DELETE FROM cart_details WHERE cart_id = ?")->execute([$cartId]);
        return self::getCart($userId);
    }
}
