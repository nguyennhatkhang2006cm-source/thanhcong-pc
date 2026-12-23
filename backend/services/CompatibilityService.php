<?php
declare(strict_types=1);

namespace App\Services;

use App\Core\Database;
use PDO;

class CompatibilityService
{
    public static function formatMatchLabel(string $targetSpecKey, string $targetVal, string $sourceSpecKey, string $sourceVal, string $matchType): string
    {
        $tierNames = ['1' => 'Mini-ITX', '2' => 'mATX', '3' => 'ATX'];
        $ifaceNames = ['NVME_M2' => 'NVMe M.2', 'SATA' => 'SATA III'];

        if ($matchType === '>=' && $sourceSpecKey === 'MIN_PSU' && $targetSpecKey === 'WATTAGE') {
            return "Nguồn {$targetVal}W ≥ khuyến nghị {$sourceVal}W";
        }
        if ($matchType === '>=' && $targetSpecKey === 'MAX_FORM_FACTOR_TIER') {
            $sName = $tierNames[$sourceVal] ?? $sourceVal;
            $tName = $tierNames[$targetVal] ?? $targetVal;
            return $targetVal === $sourceVal
                ? "Gắn vừa chuẩn {$sName}"
                : "Gắn vừa chuẩn {$sName} (hỗ trợ đến {$tName})";
        }
        if ($targetSpecKey === 'SOCKET' || $targetSpecKey === 'SUPPORTED_SOCKET') {
            return "Khớp socket {$targetVal}";
        }
        if ($targetSpecKey === 'RAM_TYPE') {
            return "Khớp chuẩn RAM {$targetVal}";
        }
        if ($targetSpecKey === 'STORAGE_INTERFACE') {
            $label = $ifaceNames[$targetVal] ?? $targetVal;
            return "Hỗ trợ chuẩn {$label}";
        }
        if ($targetSpecKey === 'FORM_FACTOR' || $targetSpecKey === 'SUPPORTED_FORM_FACTOR') {
            $label = $targetVal === 'ITX' ? 'Mini-ITX' : ($targetVal === 'MATX' ? 'mATX' : $targetVal);
            return "Vừa chuẩn {$label}";
        }
        if ($matchType === '>=') {
            return "{$targetVal} ≥ {$sourceVal}";
        }
        return "Khớp {$targetSpecKey}: {$targetVal}";
    }

    /**
     * Trả về danh sách linh kiện tương thích được nhóm theo danh mục (đọc 100% động từ bảng compatibility_rules & product_specs).
     * Chỉ trả về sản phẩm đang bán (status = 'active') và còn hàng (stock > 0).
     */
    public static function getCompatibleForProduct(int $productId): array
    {
        $pdo = Database::getConnection();

        // Lấy thông tin sản phẩm gốc
        $pStmt = $pdo->prepare("SELECT product_id, category_id, name FROM products WHERE product_id = ? LIMIT 1");
        $pStmt->execute([$productId]);
        $source = $pStmt->fetch(PDO::FETCH_ASSOC);
        if (!$source) {
            return [];
        }

        // Lấy tất cả quy tắc có source_category_id = danh mục của sản phẩm hiện tại
        $rStmt = $pdo->prepare(
            "SELECT r.rule_id, r.source_category_id, r.source_spec_key, r.target_category_id, r.target_spec_key, r.match_type,
                    c.name AS target_category_name, c.slug AS target_category_slug, c.code AS target_category_code, c.sort_order
             FROM compatibility_rules r
             INNER JOIN categories c ON c.category_id = r.target_category_id
             WHERE r.source_category_id = ? AND c.is_active = 1
             ORDER BY c.sort_order ASC, r.rule_id ASC"
        );
        $rStmt->execute([(int)$source['category_id']]);
        $rules = $rStmt->fetchAll(PDO::FETCH_ASSOC);
        if (empty($rules)) {
            return [];
        }

        // Lấy tất cả thông số chuẩn hóa của sản phẩm gốc
        $sStmt = $pdo->prepare("SELECT spec_key, spec_value FROM product_specs WHERE product_id = ?");
        $sStmt->execute([$productId]);
        $sourceSpecs = [];
        foreach ($sStmt->fetchAll(PDO::FETCH_ASSOC) as $row) {
            $k = strtoupper(trim((string)$row['spec_key']));
            $v = strtoupper(trim((string)$row['spec_value']));
            $sourceSpecs[$k][] = $v;
        }

        $groups = [];
        foreach ($rules as $rule) {
            $srcKey = strtoupper(trim((string)$rule['source_spec_key']));
            $tgtKey = strtoupper(trim((string)$rule['target_spec_key']));
            $matchType = (string)$rule['match_type'];
            $targetCatId = (int)$rule['target_category_id'];

            if (empty($sourceSpecs[$srcKey])) {
                continue;
            }

            $srcValues = $sourceSpecs[$srcKey];
            $matched = [];

            if ($matchType === '>=') {
                // Chọn giá trị số của sản phẩm nguồn (nếu có nhiều dòng, lấy max để an toàn)
                $numericVals = array_filter($srcValues, static fn($v) => is_numeric($v));
                if (empty($numericVals)) {
                    continue;
                }
                $threshold = max(array_map('floatval', $numericVals));
                $q = $pdo->prepare(
                    "SELECT p.product_id, p.category_id, p.sku, p.name, p.slug, p.brand,
                            p.price, p.sale_price, p.stock, p.rating_avg, p.review_count, p.sold_count,
                            ts.spec_value AS matched_value,
                            (SELECT pi.image_url FROM product_images pi WHERE pi.product_id = p.product_id ORDER BY pi.is_primary DESC, pi.sort_order ASC LIMIT 1) AS image_url
                     FROM products p
                     INNER JOIN product_specs ts ON ts.product_id = p.product_id AND ts.spec_key = ?
                     WHERE p.category_id = ?
                       AND p.product_id <> ?
                       AND p.status = 'active'
                       AND p.stock > 0
                       AND CAST(ts.spec_value AS DECIMAL(15,2)) >= ?
                     ORDER BY CAST(ts.spec_value AS DECIMAL(15,2)) ASC, COALESCE(p.sale_price, p.price) ASC"
                );
                $q->execute([$tgtKey, $targetCatId, $productId, $threshold]);
                $thresholdLabel = rtrim(rtrim(number_format($threshold, 2, '.', ''), '0'), '.');
                foreach ($q->fetchAll(PDO::FETCH_ASSOC) as $item) {
                    $item['effective_price'] = (int)($item['sale_price'] ?: $item['price']);
                    $item['price'] = (int)$item['price'];
                    $item['sale_price'] = $item['sale_price'] !== null ? (int)$item['sale_price'] : null;
                    $item['stock'] = (int)$item['stock'];
                    $item['match_label'] = self::formatMatchLabel($tgtKey, (string)$item['matched_value'], $srcKey, $thresholdLabel, '>=');
                    $item['match_rule'] = "{$srcKey} ({$thresholdLabel}) <= {$tgtKey} ({$item['matched_value']})";
                    $matched[(int)$item['product_id']] = $item;
                }
            } else {
                // Khớp chính xác '=' (hỗ trợ đa giá trị như Mainboard có cả NVME_M2 và SATA)
                $placeholders = implode(',', array_fill(0, count($srcValues), '?'));
                $params = array_merge([$tgtKey, $targetCatId, $productId], $srcValues);
                $q = $pdo->prepare(
                    "SELECT p.product_id, p.category_id, p.sku, p.name, p.slug, p.brand,
                            p.price, p.sale_price, p.stock, p.rating_avg, p.review_count, p.sold_count,
                            ts.spec_value AS matched_value,
                            (SELECT pi.image_url FROM product_images pi WHERE pi.product_id = p.product_id ORDER BY pi.is_primary DESC, pi.sort_order ASC LIMIT 1) AS image_url
                     FROM products p
                     INNER JOIN product_specs ts ON ts.product_id = p.product_id AND ts.spec_key = ?
                     WHERE p.category_id = ?
                       AND p.product_id <> ?
                       AND p.status = 'active'
                       AND p.stock > 0
                       AND ts.spec_value IN ({$placeholders})
                     ORDER BY COALESCE(p.sale_price, p.price) ASC, p.sold_count DESC"
                );
                $q->execute($params);
                foreach ($q->fetchAll(PDO::FETCH_ASSOC) as $item) {
                    $pid = (int)$item['product_id'];
                    $label = self::formatMatchLabel($tgtKey, (string)$item['matched_value'], $srcKey, (string)$item['matched_value'], '=');
                    if (isset($matched[$pid])) {
                        if (!str_contains($matched[$pid]['match_label'], $label)) {
                            $matched[$pid]['match_label'] .= ' • ' . $label;
                        }
                        continue;
                    }
                    $item['effective_price'] = (int)($item['sale_price'] ?: $item['price']);
                    $item['price'] = (int)$item['price'];
                    $item['sale_price'] = $item['sale_price'] !== null ? (int)$item['sale_price'] : null;
                    $item['stock'] = (int)$item['stock'];
                    $item['match_label'] = $label;
                    $item['match_rule'] = "{$srcKey} = {$tgtKey} ({$item['matched_value']})";
                    $matched[$pid] = $item;
                }
            }

            if (empty($matched)) {
                continue;
            }

            if (!isset($groups[$targetCatId])) {
                $groups[$targetCatId] = [
                    'category_id'   => $targetCatId,
                    'category_name' => (string)$rule['target_category_name'],
                    'category_slug' => (string)$rule['target_category_slug'],
                    'category_code' => (string)$rule['target_category_code'],
                    'rule_summary'  => "{$srcKey} {$matchType} {$tgtKey}",
                    'items'         => [],
                ];
            }
            foreach ($matched as $pid => $mItem) {
                $groups[$targetCatId]['items'][$pid] = $mItem;
            }
        }

        // Chuyển items map -> mảng tuần tự
        $result = [];
        foreach ($groups as $g) {
            $g['items'] = array_values($g['items']);
            $g['count'] = count($g['items']);
            $result[] = $g;
        }
        return $result;
    }

    /**
     * Xây dựng cấu hình PC tự động theo ngân sách & nền tảng, đảm bảo 100% tương thích qua bảng ProductSpecs.
     */
    public static function buildPcByBudget(int $budgetVnd, string $platform = 'ANY'): array
    {
        $pdo = Database::getConnection();
        $platform = strtoupper(trim($platform));

        $loadByCat = static function (string $code) use ($pdo): array {
            $stmt = $pdo->prepare(
                "SELECT p.product_id, p.sku, p.name, p.slug, p.brand, p.price, p.sale_price, p.stock,
                        COALESCE(p.sale_price, p.price) AS eff_price,
                        (SELECT pi.image_url FROM product_images pi WHERE pi.product_id = p.product_id ORDER BY pi.is_primary DESC, pi.sort_order ASC LIMIT 1) AS image_url
                 FROM products p
                 INNER JOIN categories c ON c.category_id = p.category_id
                 WHERE c.code = ? AND p.status = 'active' AND p.stock > 0
                 ORDER BY eff_price ASC"
            );
            $stmt->execute([$code]);
            $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
            foreach ($rows as &$r) {
                $s = $pdo->prepare("SELECT spec_key, spec_value FROM product_specs WHERE product_id = ?");
                $s->execute([(int)$r['product_id']]);
                $specs = [];
                foreach ($s->fetchAll(PDO::FETCH_ASSOC) as $sp) {
                    $specs[$sp['spec_key']][] = $sp['spec_value'];
                }
                $r['specs'] = $specs;
                $r['eff_price'] = (int)$r['eff_price'];
                $r['price'] = (int)$r['price'];
                $r['sale_price'] = $r['sale_price'] !== null ? (int)$r['sale_price'] : null;
            }
            return $rows;
        };

        $cpus    = $loadByCat('CPU');
        $mbs     = $loadByCat('MAINBOARD');
        $rams    = $loadByCat('RAM');
        $vgas    = $loadByCat('VGA');
        $ssds    = $loadByCat('STORAGE');
        $psus    = $loadByCat('PSU');
        $cases   = $loadByCat('CASE');
        $coolers = $loadByCat('COOLER');

        if ($platform !== 'ANY' && in_array($platform, ['LGA1700', 'AM4', 'AM5'], true)) {
            $cpus = array_values(array_filter($cpus, static fn($x) => in_array($platform, $x['specs']['SOCKET'] ?? [], true)));
        }

        $bestBuild = null;
        $bestScore = -1;

        foreach ($cpus as $cpu) {
            $socket = $cpu['specs']['SOCKET'][0] ?? '';
            foreach ($mbs as $mb) {
                if (($mb['specs']['SOCKET'][0] ?? '') !== $socket) {
                    continue;
                }
                $ramType = $mb['specs']['RAM_TYPE'][0] ?? '';
                $ffTier = (int)($mb['specs']['FORM_FACTOR_TIER'][0] ?? 3);
                $ifaces = $mb['specs']['STORAGE_INTERFACE'] ?? [];

                $compatRams = array_values(array_filter($rams, static fn($x) => ($x['specs']['RAM_TYPE'][0] ?? '') === $ramType));
                $compatCases = array_values(array_filter($cases, static fn($x) => (int)($x['specs']['MAX_FORM_FACTOR_TIER'][0] ?? 0) >= $ffTier));
                $compatSsds = array_values(array_filter($ssds, static fn($x) => !empty(array_intersect($x['specs']['STORAGE_INTERFACE'] ?? [], $ifaces))));
                $compatCoolers = array_values(array_filter($coolers, static fn($x) => in_array($socket, $x['specs']['SUPPORTED_SOCKET'] ?? [], true)));

                if (empty($compatRams) || empty($compatCases) || empty($compatSsds) || empty($compatCoolers)) {
                    continue;
                }

                // Chọn SSD NVMe ưu tiên nếu có, RAM vừa túi tiền, Case/Cooler phù hợp
                $ram = $compatRams[0];
                $case = $compatCases[0];
                $ssd = $compatSsds[0];
                foreach ($compatSsds as $candSsd) {
                    if (in_array('NVME_M2', $candSsd['specs']['STORAGE_INTERFACE'] ?? [], true)) {
                        $ssd = $candSsd;
                        break;
                    }
                }
                $cooler = $compatCoolers[0];

                foreach ($vgas as $vga) {
                    $minPsu = (int)($vga['specs']['MIN_PSU'][0] ?? 500);
                    $compatPsus = array_values(array_filter($psus, static fn($x) => (int)($x['specs']['WATTAGE'][0] ?? 0) >= $minPsu));
                    if (empty($compatPsus)) {
                        continue;
                    }
                    $psu = $compatPsus[0];

                    // Thử nâng RAM / Cooler / Case nhẹ nếu ngân sách còn rộng
                    $baseParts = ['CPU'=>$cpu, 'Mainboard'=>$mb, 'RAM'=>$ram, 'VGA'=>$vga, 'Ổ cứng'=>$ssd, 'Nguồn (PSU)'=>$psu, 'Vỏ Case'=>$case, 'Tản nhiệt'=>$cooler];
                    $sum = array_sum(array_map(static fn($p) => $p['eff_price'], $baseParts));
                    if ($sum <= $budgetVnd) {
                        // Ưu tiên nâng SSD NVMe 1TB, Case đẹp hơn, hoặc RAM 32GB nếu vừa ngân sách
                        foreach (array_reverse($compatRams) as $rr) {
                            if ($sum - $baseParts['RAM']['eff_price'] + $rr['eff_price'] <= $budgetVnd) {
                                $sum = $sum - $baseParts['RAM']['eff_price'] + $rr['eff_price'];
                                $baseParts['RAM'] = $rr;
                                break;
                            }
                        }
                        foreach (array_reverse($compatCoolers) as $cc) {
                            if ($sum - $baseParts['Tản nhiệt']['eff_price'] + $cc['eff_price'] <= $budgetVnd) {
                                $sum = $sum - $baseParts['Tản nhiệt']['eff_price'] + $cc['eff_price'];
                                $baseParts['Tản nhiệt'] = $cc;
                                break;
                            }
                        }
                        foreach (array_reverse($compatCases) as $cs) {
                            if ($sum - $baseParts['Vỏ Case']['eff_price'] + $cs['eff_price'] <= $budgetVnd) {
                                $sum = $sum - $baseParts['Vỏ Case']['eff_price'] + $cs['eff_price'];
                                $baseParts['Vỏ Case'] = $cs;
                                break;
                            }
                        }
                        // Chấm điểm ưu tiên hiệu năng (VGA + CPU + RAM chiếm tỷ trọng cao)
                        $score = ($vga['eff_price'] * 1.4) + ($cpu['eff_price'] * 1.2) + $sum * 0.5;
                        if ($score > $bestScore) {
                            $bestScore = $score;
                            $bestBuild = ['total' => $sum, 'parts' => $baseParts, 'socket' => $socket, 'ram_type' => $ramType, 'min_psu' => $minPsu, 'psu_wattage' => (int)($psu['specs']['WATTAGE'][0] ?? 0)];
                        }
                    }
                }
            }
        }

        if (!$bestBuild) {
            return [
                'found'   => false,
                'budget'  => $budgetVnd,
                'message' => 'Ngân sách hiện tại chưa đủ cho trọn bộ 8 linh kiện tương thích. Gợi ý tối thiểu từ ~19.000.000₫ (ví dụ: 22.000.000₫ – 45.000.000₫).',
            ];
        }

        $items = [];
        foreach ($bestBuild['parts'] as $slot => $p) {
            $items[] = [
                'slot'        => $slot,
                'product_id'  => (int)$p['product_id'],
                'sku'         => $p['sku'],
                'name'        => $p['name'],
                'slug'        => $p['slug'],
                'brand'       => $p['brand'],
                'image_url'   => $p['image_url'],
                'price'       => $p['price'],
                'sale_price'  => $p['sale_price'],
                'eff_price'   => $p['eff_price'],
                'stock'       => (int)$p['stock'],
            ];
        }

        return [
            'found'         => true,
            'budget'        => $budgetVnd,
            'total'         => $bestBuild['total'],
            'remaining'     => $budgetVnd - $bestBuild['total'],
            'checks'        => [
                "Socket CPU & Mainboard khớp chuẩn {$bestBuild['socket']}",
                "RAM & Mainboard khớp chuẩn {$bestBuild['ram_type']}",
                "Nguồn {$bestBuild['psu_wattage']}W ≥ mức khuyến nghị VGA {$bestBuild['min_psu']}W",
                'Vỏ Case lắp vừa form factor Mainboard & Tản nhiệt hỗ trợ đúng Socket',
            ],
            'items'         => $items,
        ];
    }
}
