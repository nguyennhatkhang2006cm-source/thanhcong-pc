<?php
declare(strict_types=1);

namespace App\Services;

use App\Core\Database;
use PDO;
use RuntimeException;

class OrderService
{
    public static function calculateShippingFee(string $method, int $subtotal): int
    {
        return match ($method) {
            'pickup'   => 0,
            'express'  => 50000,
            default    => ($subtotal >= 3000000 ? 0 : 30000),
        };
    }

    public static function evaluateCoupon(string $code, int $subtotal): array
    {
        $code = strtoupper(trim($code));
        if ($code === '') {
            return ['valid' => false, 'discount' => 0, 'message' => 'Vui lòng nhập mã giảm giá.'];
        }
        $pdo = Database::getConnection();
        $stmt = $pdo->prepare("SELECT * FROM coupons WHERE UPPER(code) = ? LIMIT 1");
        $stmt->execute([$code]);
        $coupon = $stmt->fetch(PDO::FETCH_ASSOC);

        if (!$coupon || (int)$coupon['is_active'] !== 1) {
            return ['valid' => false, 'discount' => 0, 'message' => 'Mã giảm giá không tồn tại hoặc đã bị vô hiệu hóa.'];
        }
        $now = time();
        if (strtotime((string)$coupon['start_at']) > $now) {
            return ['valid' => false, 'discount' => 0, 'message' => 'Mã giảm giá chưa đến thời gian áp dụng.'];
        }
        if (strtotime((string)$coupon['end_at']) < $now) {
            return ['valid' => false, 'discount' => 0, 'message' => 'Mã giảm giá đã hết hạn sử dụng.'];
        }
        if ($coupon['usage_limit'] !== null && (int)$coupon['used_count'] >= (int)$coupon['usage_limit']) {
            return ['valid' => false, 'discount' => 0, 'message' => 'Mã giảm giá đã hết lượt sử dụng.'];
        }
        $minOrder = (int)$coupon['min_order_amount'];
        if ($subtotal < $minOrder) {
            return [
                'valid'    => false,
                'discount' => 0,
                'message'  => 'Đơn hàng chưa đạt mức tối thiểu ' . number_format($minOrder, 0, ',', '.') . '₫ để áp dụng mã này.',
            ];
        }

        if ($coupon['discount_type'] === 'percent') {
            $discount = (int)round($subtotal * ((float)$coupon['discount_value'] / 100));
            if ($coupon['max_discount'] !== null) {
                $discount = min($discount, (int)$coupon['max_discount']);
            }
        } else {
            $discount = (int)$coupon['discount_value'];
        }
        $discount = max(0, min($discount, $subtotal));

        return [
            'valid'       => true,
            'coupon_id'   => (int)$coupon['coupon_id'],
            'code'        => (string)$coupon['code'],
            'description' => (string)$coupon['description'],
            'discount'    => $discount,
            'message'     => 'Áp dụng thành công mã ' . $coupon['code'] . ' (-' . number_format($discount, 0, ',', '.') . '₫).',
        ];
    }

    public static function buildBankTransferInfo(string $orderCode, int $amount, ?string $transferContent = null): array
    {
        $bank = $GLOBALS['APP_CONFIG']['bank'] ?? [];
        $bankName = (string)($bank['bank_name'] ?? 'VietinBank (CN Cà Mau - PGD Đề Thám)');
        $bankBin = (string)($bank['bank_bin'] ?? '970415');
        $bankCode = (string)($bank['bank_code'] ?? 'ICB');
        $accountNo = (string)($bank['account_no'] ?? '102879300672');
        $accountName = (string)($bank['account_name'] ?? 'NGUYEN NHAT KHANG');
        $prefix = trim((string)($bank['transfer_prefix'] ?? 'THANHCONGPC'));
        $template = trim((string)($bank['qr_template'] ?? 'compact2'));

        $content = trim((string)($transferContent ?: trim($prefix . ' ' . $orderCode)));
        $qrUrl = sprintf(
            'https://img.vietqr.io/image/%s-%s-%s.png?amount=%d&addInfo=%s&accountName=%s',
            rawurlencode($bankBin),
            rawurlencode($accountNo),
            rawurlencode($template),
            max(0, $amount),
            rawurlencode($content),
            rawurlencode($accountName)
        );

        return [
            'bank_name'        => $bankName,
            'bank_bin'         => $bankBin,
            'bank_code'        => $bankCode,
            'account_no'       => $accountNo,
            'account_name'     => $accountName,
            'transfer_content' => $content,
            'amount'           => max(0, $amount),
            'qr_url'           => $qrUrl,
        ];
    }

    public static function enrichOrderRow(array $order): array
    {
        $order['subtotal'] = (int)$order['subtotal'];
        $order['discount_amount'] = (int)$order['discount_amount'];
        $order['shipping_fee'] = (int)$order['shipping_fee'];
        $order['total_amount'] = (int)$order['total_amount'];
        $order['need_vat_invoice'] = (int)($order['need_vat_invoice'] ?? 0);
        if (isset($order['item_qty'])) {
            $order['item_qty'] = (int)$order['item_qty'];
        }
        $pm = (string)($order['payment_method'] ?? 'cod');
        if ($pm !== 'cod') {
            $order['bank_info'] = self::buildBankTransferInfo(
                (string)$order['order_code'],
                $order['total_amount'],
                $order['transfer_content'] ?? null
            );
        } else {
            $order['bank_info'] = null;
        }
        return $order;
    }

    public static function createOrder(int $userId, array $input): array
    {
        $name = trim((string)($input['customer_name'] ?? ''));
        $phone = trim((string)($input['customer_phone'] ?? ''));
        $address = trim((string)($input['shipping_address'] ?? ''));
        $note = trim((string)($input['note'] ?? ''));
        $shippingMethod = (string)($input['shipping_method'] ?? 'standard');
        $paymentMethod = (string)($input['payment_method'] ?? 'cod');
        $couponCode = strtoupper(trim((string)($input['coupon_code'] ?? '')));

        $needVat = !empty($input['need_vat_invoice']) ? 1 : 0;
        $vatCompany = $needVat ? trim((string)($input['vat_company_name'] ?? '')) : null;
        $vatTaxCode = $needVat ? preg_replace('/\s+/', '', trim((string)($input['vat_tax_code'] ?? ''))) : null;
        $vatAddress = $needVat ? trim((string)($input['vat_company_address'] ?? '')) : null;
        $vatEmail = $needVat ? strtolower(trim((string)($input['vat_email'] ?? ''))) : null;

        if ($name === '' || mb_strlen($name) < 2) {
            throw new RuntimeException('Vui lòng nhập họ tên người nhận hợp lệ.');
        }
        if (!preg_match('/^(0|\+84)[0-9]{8,11}$/', preg_replace('/[\s.-]/', '', $phone) ?? '')) {
            throw new RuntimeException('Số điện thoại không hợp lệ (ví dụ: 0912345678).');
        }
        if ($address === '' || mb_strlen($address) < 8) {
            throw new RuntimeException('Vui lòng nhập địa chỉ giao hàng chi tiết.');
        }
        if ($needVat) {
            if (mb_strlen((string)$vatCompany) < 3) {
                throw new RuntimeException('Vui lòng nhập Tên công ty xuất hóa đơn VAT.');
            }
            if (!preg_match('/^[0-9]{10}(-[0-9]{3})?$/', (string)$vatTaxCode)) {
                throw new RuntimeException('Mã số thuế công ty không hợp lệ (10 số hoặc 10-3 số).');
            }
            if (mb_strlen((string)$vatAddress) < 6) {
                throw new RuntimeException('Vui lòng nhập Địa chỉ công ty xuất hóa đơn VAT.');
            }
            if (!filter_var((string)$vatEmail, FILTER_VALIDATE_EMAIL)) {
                throw new RuntimeException('Email nhận hóa đơn VAT không hợp lệ.');
            }
        }
        if (!in_array($shippingMethod, ['standard', 'express', 'pickup'], true)) {
            $shippingMethod = 'standard';
        }
        if (!in_array($paymentMethod, ['cod', 'bank_transfer', 'momo_qr', 'vnpay'], true)) {
            $paymentMethod = 'cod';
        }

        $pdo = Database::getConnection();
        $pdo->beginTransaction();

        try {
            $cartId = CartService::getOrCreateCartId($userId);
            $cStmt = $pdo->prepare(
                "SELECT cd.product_id, cd.quantity, p.name, p.sku, p.price, p.sale_price, p.stock, p.status
                 FROM cart_details cd
                 INNER JOIN products p ON p.product_id = cd.product_id
                 WHERE cd.cart_id = ?
                 FOR UPDATE"
            );
            $cStmt->execute([$cartId]);
            $cartRows = $cStmt->fetchAll(PDO::FETCH_ASSOC);

            if (empty($cartRows)) {
                throw new RuntimeException('Giỏ hàng của bạn đang trống.');
            }

            $subtotal = 0;
            $lineItems = [];
            foreach ($cartRows as $row) {
                if ($row['status'] !== 'active') {
                    throw new RuntimeException("Sản phẩm \"{$row['name']}\" đã ngừng kinh doanh.");
                }
                $qty = (int)$row['quantity'];
                $stock = (int)$row['stock'];
                if ($qty <= 0 || $stock < $qty) {
                    throw new RuntimeException("Sản phẩm \"{$row['name']}\" chỉ còn {$stock} trong kho.");
                }
                $unit = (int)($row['sale_price'] ?: $row['price']);
                $lineTotal = $unit * $qty;
                $subtotal += $lineTotal;
                $lineItems[] = [
                    'product_id' => (int)$row['product_id'],
                    'name'       => (string)$row['name'],
                    'sku'        => (string)$row['sku'],
                    'unit_price' => $unit,
                    'quantity'   => $qty,
                    'line_total' => $lineTotal,
                ];
            }

            // Kiểm tra và áp dụng mã giảm giá (nếu có)
            $couponId = null;
            $appliedCode = null;
            $discountAmount = 0;
            if ($couponCode !== '') {
                $eval = self::evaluateCoupon($couponCode, $subtotal);
                if (!$eval['valid']) {
                    throw new RuntimeException($eval['message']);
                }
                $couponId = (int)$eval['coupon_id'];
                $appliedCode = (string)$eval['code'];
                $discountAmount = (int)$eval['discount'];

                $pdo->prepare("UPDATE coupons SET used_count = used_count + 1 WHERE coupon_id = ?")->execute([$couponId]);
            }

            $shippingFee = self::calculateShippingFee($shippingMethod, $subtotal);
            $totalAmount = max(0, $subtotal - $discountAmount + $shippingFee);

            // Đồng bộ tuyệt đối giờ Việt Nam (Asia/Ho_Chi_Minh) giữa mã đơn và thời gian lưu DB
            $nowVn = date('Y-m-d H:i:s');
            $orderCode = 'TC' . date('YmdHis') . random_int(10, 99);
            $bankPrefix = trim((string)($GLOBALS['APP_CONFIG']['bank']['transfer_prefix'] ?? 'THANHCONGPC'));
            $transferContent = $paymentMethod === 'cod' ? null : trim($bankPrefix . ' ' . $orderCode);

            $oIns = $pdo->prepare(
                "INSERT INTO orders (
                    order_code, user_id, coupon_id, coupon_code, customer_name, customer_phone, shipping_address, note,
                    shipping_method, shipping_fee, subtotal, discount_amount, total_amount,
                    need_vat_invoice, vat_company_name, vat_tax_code, vat_company_address, vat_email, transfer_content,
                    status, created_at, updated_at
                 ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'pending', ?, ?)"
            );
            $oIns->execute([
                $orderCode, $userId, $couponId, $appliedCode, $name, $phone, $address, $note,
                $shippingMethod, $shippingFee, $subtotal, $discountAmount, $totalAmount,
                $needVat, $vatCompany, $vatTaxCode, $vatAddress, $vatEmail, $transferContent,
                $nowVn, $nowVn,
            ]);
            $orderId = (int)$pdo->lastInsertId();

            $dIns = $pdo->prepare(
                "INSERT INTO order_details (order_id, product_id, product_name, product_sku, unit_price, quantity, line_total)
                 VALUES (?, ?, ?, ?, ?, ?, ?)"
            );
            $stockUpd = $pdo->prepare("UPDATE products SET stock = stock - ?, sold_count = sold_count + ? WHERE product_id = ?");
            foreach ($lineItems as $li) {
                $dIns->execute([$orderId, $li['product_id'], $li['name'], $li['sku'], $li['unit_price'], $li['quantity'], $li['line_total']]);
                $stockUpd->execute([$li['quantity'], $li['quantity'], $li['product_id']]);
            }

            // Tạo thông tin thanh toán (mặc định unpaid cho đến khi thanh toán hoặc giao hàng COD)
            $pRef = $paymentMethod === 'cod' ? null : $transferContent;
            $pdo->prepare(
                "INSERT INTO payments (order_id, method, status, amount, transaction_ref, created_at, updated_at)
                 VALUES (?, ?, 'unpaid', ?, ?, ?, ?)"
            )->execute([$orderId, $paymentMethod, $totalAmount, $pRef, $nowVn, $nowVn]);

            // Xóa giỏ hàng
            $pdo->prepare("DELETE FROM cart_details WHERE cart_id = ?")->execute([$cartId]);

            $pdo->commit();

            return self::getOrderDetail($orderId, $userId, false);
        } catch (\Throwable $e) {
            $pdo->rollBack();
            throw $e;
        }
    }

    public static function getOrderDetail(int $orderId, ?int $userId, bool $isAdmin): array
    {
        $pdo = Database::getConnection();
        $sql = "SELECT o.*, p.method AS payment_method, p.status AS payment_status, p.transaction_ref, p.paid_at,
                       u.email AS user_email
                FROM orders o
                LEFT JOIN payments p ON p.order_id = o.order_id
                LEFT JOIN users u ON u.user_id = o.user_id
                WHERE o.order_id = ?";
        $params = [$orderId];
        if (!$isAdmin && $userId !== null) {
            $sql .= " AND o.user_id = ?";
            $params[] = $userId;
        }
        $stmt = $pdo->prepare($sql . " LIMIT 1");
        $stmt->execute($params);
        $order = $stmt->fetch(PDO::FETCH_ASSOC);
        if (!$order) {
            throw new RuntimeException('Không tìm thấy đơn hàng.');
        }

        $itemsStmt = $pdo->prepare(
            "SELECT od.*,
                    (SELECT pi.image_url FROM product_images pi WHERE pi.product_id = od.product_id ORDER BY pi.is_primary DESC, pi.sort_order ASC LIMIT 1) AS image_url
             FROM order_details od
             WHERE od.order_id = ?"
        );
        $itemsStmt->execute([$orderId]);
        $order['items'] = $itemsStmt->fetchAll(PDO::FETCH_ASSOC);
        return self::enrichOrderRow($order);
    }

    public static function cancelOrder(int $orderId, ?int $userId, bool $isAdmin, string $reason = ''): array
    {
        $pdo = Database::getConnection();
        $pdo->beginTransaction();
        try {
            $sql = "SELECT * FROM orders WHERE order_id = ?";
            $params = [$orderId];
            if (!$isAdmin && $userId !== null) {
                $sql .= " AND user_id = ?";
                $params[] = $userId;
            }
            $stmt = $pdo->prepare($sql . " FOR UPDATE");
            $stmt->execute($params);
            $order = $stmt->fetch(PDO::FETCH_ASSOC);
            if (!$order) {
                throw new RuntimeException('Không tìm thấy đơn hàng.');
            }
            $status = (string)$order['status'];
            if ($status === 'cancelled') {
                throw new RuntimeException('Đơn hàng này đã được hủy trước đó.');
            }
            if (!$isAdmin && !in_array($status, ['pending'], true)) {
                throw new RuntimeException('Chỉ có thể hủy đơn hàng khi đang ở trạng thái "Chờ xác nhận".');
            }
            if ($isAdmin && $status === 'delivered') {
                throw new RuntimeException('Không thể hủy đơn hàng đã giao thành công.');
            }

            // Hoàn tồn kho & trừ sold_count
            $itemsStmt = $pdo->prepare("SELECT product_id, quantity FROM order_details WHERE order_id = ?");
            $itemsStmt->execute([$orderId]);
            $restoreStmt = $pdo->prepare("UPDATE products SET stock = stock + ?, sold_count = GREATEST(0, sold_count - ?) WHERE product_id = ?");
            foreach ($itemsStmt->fetchAll(PDO::FETCH_ASSOC) as $it) {
                $restoreStmt->execute([(int)$it['quantity'], (int)$it['quantity'], (int)$it['product_id']]);
            }

            // Hoàn lượt dùng mã giảm giá nếu có
            if (!empty($order['coupon_id'])) {
                $pdo->prepare("UPDATE coupons SET used_count = GREATEST(0, used_count - 1) WHERE coupon_id = ?")
                    ->execute([(int)$order['coupon_id']]);
            }

            $finalReason = $reason !== '' ? $reason : ($isAdmin ? 'Admin hủy đơn' : 'Khách hàng chủ động hủy đơn');
            $nowVn = date('Y-m-d H:i:s');
            $pdo->prepare("UPDATE orders SET status = 'cancelled', cancel_reason = ?, updated_at = ? WHERE order_id = ?")
                ->execute([$finalReason, $nowVn, $orderId]);
            $pdo->prepare("UPDATE payments SET status = IF(status = 'paid', 'refunded', 'unpaid') WHERE order_id = ?")
                ->execute([$orderId]);

            $pdo->commit();
            return self::getOrderDetail($orderId, $userId, $isAdmin);
        } catch (\Throwable $e) {
            $pdo->rollBack();
            throw $e;
        }
    }
}
