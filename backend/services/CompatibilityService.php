<?php
declare(strict_types=1);

namespace App\Services;

use App\Core\Database;
use App\Core\Security;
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
            $displaySocket = $targetVal === 'LGA1851' ? 'LGA 1851' : $targetVal;
            return "Khớp socket {$displaySocket}";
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

    private static function isValidChipsetForSocket(string $socket, string $chipset): bool
    {
        if ($chipset === '') {
            return true;
        }
        return match ($socket) {
            'AM5'     => in_array($chipset, ['B650', 'B650E', 'X670', 'X670E', 'B840', 'B850', 'X870', 'X870E'], true),
            'LGA1851' => in_array($chipset, ['Z890', 'B860', 'H810'], true),
            'LGA1700' => in_array($chipset, ['H610', 'B660', 'Z690', 'B760', 'H770', 'Z790'], true),
            'AM4'     => in_array($chipset, ['A320', 'B450', 'X470', 'A520', 'B550', 'X570'], true),
            default   => true,
        };
    }

    /**
     * Trả về danh sách linh kiện tương thích được nhóm theo danh mục (đọc 100% động từ bảng compatibility_rules & product_specs).
     * Chỉ trả về sản phẩm đang bán (status = 'active'), còn hàng (stock > 0) và hợp lệ để build PC desktop.
     */
    public static function getCompatibleForProduct(int $productId): array
    {
        $pdo = Database::getConnection();

        $pStmt = $pdo->prepare("SELECT product_id, category_id, name FROM products WHERE product_id = ? LIMIT 1");
        $pStmt->execute([$productId]);
        $source = $pStmt->fetch(PDO::FETCH_ASSOC);
        if (!$source) {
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

        // Loại trừ chip ARM/SoC tích hợp (Apple Silicon, Qualcomm Snapdragon...) khỏi gợi ý linh kiện Desktop
        if (($sourceSpecs['BUILD_ELIGIBLE'][0] ?? 'YES') === 'NO') {
            return [];
        }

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
                       AND NOT EXISTS (
                           SELECT 1 FROM product_specs ex
                           WHERE ex.product_id = p.product_id AND ex.spec_key = 'BUILD_ELIGIBLE' AND ex.spec_value = 'NO'
                       )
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
                       AND NOT EXISTS (
                           SELECT 1 FROM product_specs ex
                           WHERE ex.product_id = p.product_id AND ex.spec_key = 'BUILD_ELIGIBLE' AND ex.spec_value = 'NO'
                       )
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

        $result = [];
        foreach ($groups as $g) {
            $g['items'] = array_values($g['items']);
            $g['count'] = count($g['items']);
            $result[] = $g;
        }
        return $result;
    }

    /**
     * Xây dựng cấu hình PC tự động theo ngân sách & nền tảng:
     * - Hỗ trợ AM5, LGA1851 (LGA 1851), LGA1700, AM4, ANY
     * - Loại trừ chip ARM/SoC tích hợp (BUILD_ELIGIBLE = NO)
     * - Kiểm tra chặt Socket, Chipset, RAM_TYPE (DDR5), Form Factor, PSU >= max(VGA.MIN_PSU, CPU.RECOMMENDED_PSU)
     * - Cân bằng phân khúc giá CPU <-> Mainboard (tránh ghép CPU ~5tr với Main ~17tr hoặc ngược lại)
     * - Kiểm tra CPU không iGPU (VD: 245KF) yêu cầu VGA rời
     */
    public static function buildPcByBudget(int $budgetVnd, string $platform = 'ANY'): array
    {
        $pdo = Database::getConnection();
        $platform = Security::normalizeSpec($platform);
        if ($platform === '') {
            $platform = 'ANY';
        }

        $hasCatParent = Database::hasColumn('categories', 'parent_id');
        $loadByCat = static function (string $code) use ($pdo, $hasCatParent): array {
            $catCond = $hasCatParent
                ? "(c.code = ? OR c.parent_id IN (SELECT cp_id FROM (SELECT category_id AS cp_id FROM categories WHERE code = ?) AS cp_sub))"
                : "c.code = ?";
            $stmt = $pdo->prepare(
                "SELECT p.product_id, p.sku, p.name, p.slug, p.brand, p.price, p.sale_price, p.stock,
                        COALESCE(p.sale_price, p.price) AS eff_price,
                        (SELECT pi.image_url FROM product_images pi WHERE pi.product_id = p.product_id ORDER BY pi.is_primary DESC, pi.sort_order ASC LIMIT 1) AS image_url
                 FROM products p
                 INNER JOIN categories c ON c.category_id = p.category_id
                 WHERE {$catCond}
                   AND p.status = 'active' AND p.stock > 0
                   AND NOT EXISTS (
                       SELECT 1 FROM product_specs ex
                       WHERE ex.product_id = p.product_id AND ex.spec_key = 'BUILD_ELIGIBLE' AND ex.spec_value = 'NO'
                   )
                 ORDER BY eff_price ASC"
            );
            $stmt->execute($hasCatParent ? [$code, $code] : [$code]);
            $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
            if (empty($rows)) {
                return [];
            }
            $ids = array_map(static fn($r) => (int)$r['product_id'], $rows);
            $ph = implode(',', array_fill(0, count($ids), '?'));
            $s = $pdo->prepare("SELECT product_id, spec_key, spec_value FROM product_specs WHERE product_id IN ({$ph})");
            $s->execute($ids);
            $specByProd = [];
            foreach ($s->fetchAll(PDO::FETCH_ASSOC) as $sp) {
                $specByProd[(int)$sp['product_id']][strtoupper(trim((string)$sp['spec_key']))][] = strtoupper(trim((string)$sp['spec_value']));
            }
            foreach ($rows as &$r) {
                $pid = (int)$r['product_id'];
                $r['specs'] = $specByProd[$pid] ?? [];
                $r['eff_price'] = (int)$r['eff_price'];
                $r['price'] = (int)$r['price'];
                $r['sale_price'] = $r['sale_price'] !== null ? (int)$r['sale_price'] : null;
            }
            return $rows;
        };

        $desktopSockets = ['AM5', 'LGA1851', 'LGA1700', 'AM4'];
        $cpus = array_values(array_filter($loadByCat('CPU'), static function ($x) use ($desktopSockets) {
            $socket = $x['specs']['SOCKET'][0] ?? '';
            return in_array($socket, $desktopSockets, true);
        }));
        $mbs     = $loadByCat('MAINBOARD');
        $rams    = $loadByCat('RAM');
        $vgas    = $loadByCat('VGA');
        $ssds    = $loadByCat('STORAGE');
        $psus    = $loadByCat('PSU');
        $cases   = $loadByCat('CASE');
        $coolers = $loadByCat('COOLER');

        if ($platform !== 'ANY' && in_array($platform, $desktopSockets, true)) {
            $cpus = array_values(array_filter($cpus, static fn($x) => in_array($platform, $x['specs']['SOCKET'] ?? [], true)));
        }

        if (empty($cpus) || empty($mbs)) {
            return [
                'found'   => false,
                'budget'  => $budgetVnd,
                'message' => 'Hiện chưa có đủ CPU và Mainboard còn hàng khớp với nền tảng đã chọn.',
            ];
        }

        $vgaFitsCase = static function (?array $vga, array $pcCase): bool {
            if ($vga === null) {
                return true;
            }
            $vgaLen = (int)($vga['specs']['LENGTH_MM'][0] ?? 0);
            if ($vgaLen <= 0) {
                return true;
            }
            $maxLen = (int)($pcCase['specs']['MAX_GPU_LENGTH_MM'][0] ?? 999);
            return $maxLen >= $vgaLen;
        };

        $coolerFitsCase = static function (array $cooler, array $pcCase): bool {
            $cType = $cooler['specs']['COOLER_TYPE'][0] ?? 'AIR';
            if ($cType === 'AIO_LIQUID' || !empty($cooler['specs']['RADIATOR_MM'][0])) {
                $radMm = (int)($cooler['specs']['RADIATOR_MM'][0] ?? 240);
                $maxRad = (int)($pcCase['specs']['MAX_RADIATOR_MM'][0] ?? 360);
                return $maxRad >= $radMm;
            }
            $hMm = (int)($cooler['specs']['HEIGHT_MM'][0] ?? 155);
            $maxH = (int)($pcCase['specs']['MAX_COOLER_HEIGHT_MM'][0] ?? 170);
            return $maxH >= $hMm;
        };

        // Xác định chế độ Full 8 món vs Partial Stock (khi một số nhóm phụ chưa nhập kho)
        $hasAllSupportCats = !empty($rams) && !empty($vgas) && !empty($ssds) && !empty($psus) && !empty($cases) && !empty($coolers);

        $evaluateBuilds = static function (bool $strictBalance, float $platformBudgetCapRatio) use (
            $cpus, $mbs, $rams, $vgas, $ssds, $psus, $cases, $coolers, $budgetVnd, $hasAllSupportCats, $vgaFitsCase, $coolerFitsCase
        ): ?array {
            $bestBuild = null;
            $bestScore = -1e12;

            foreach ($cpus as $cpu) {
                $socket = $cpu['specs']['SOCKET'][0] ?? '';
                $cpuRam = $cpu['specs']['RAM_TYPE'][0] ?? '';
                $cpuRecPsu = (int)($cpu['specs']['RECOMMENDED_PSU'][0] ?? 500);
                $cpuTdp = (int)($cpu['specs']['TDP'][0] ?? 65);
                $hasIgpu = ($cpu['specs']['IGPU'][0] ?? 'YES') !== 'NO';
                $cpuPrice = $cpu['eff_price'];

                foreach ($mbs as $mb) {
                    if (($mb['specs']['SOCKET'][0] ?? '') !== $socket) {
                        continue;
                    }
                    $mbChipset = $mb['specs']['CHIPSET'][0] ?? '';
                    if (!self::isValidChipsetForSocket($socket, $mbChipset)) {
                        continue;
                    }
                    $mbRam = $mb['specs']['RAM_TYPE'][0] ?? '';
                    if ($cpuRam !== '' && $mbRam !== '' && $cpuRam !== $mbRam) {
                        continue;
                    }

                    $mbPrice = $mb['eff_price'];
                    // Tránh ghép CPU giá rẻ (~5tr) với Mainboard siêu đắt (~17tr) hoặc ngược lại
                    if ($strictBalance) {
                        if ($mbPrice > $cpuPrice * 1.45 || $cpuPrice > $mbPrice * 2.35) {
                            continue;
                        }
                    }

                    $ramType = $mbRam !== '' ? $mbRam : $cpuRam;
                    $ffTier = (int)($mb['specs']['FORM_FACTOR_TIER'][0] ?? 3);
                    $ifaces = $mb['specs']['STORAGE_INTERFACE'] ?? [];

                    $compatRams = !empty($rams)
                        ? array_values(array_filter($rams, static fn($x) => ($x['specs']['RAM_TYPE'][0] ?? '') === $ramType))
                        : [];
                    $compatCases = !empty($cases)
                        ? array_values(array_filter($cases, static fn($x) => (int)($x['specs']['MAX_FORM_FACTOR_TIER'][0] ?? 0) >= $ffTier))
                        : [];
                    $compatSsds = !empty($ssds)
                        ? array_values(array_filter($ssds, static fn($x) => empty($ifaces) || !empty(array_intersect($x['specs']['STORAGE_INTERFACE'] ?? [], $ifaces))))
                        : [];
                    $compatCoolers = !empty($coolers)
                        ? array_values(array_filter($coolers, static fn($x) =>
                            in_array($socket, $x['specs']['SUPPORTED_SOCKET'] ?? [], true)
                            && (int)($x['specs']['MAX_TDP'][0] ?? 999) >= $cpuTdp
                        ))
                        : [];

                    if ($hasAllSupportCats && (empty($compatRams) || empty($compatCases) || empty($compatSsds) || empty($compatCoolers))) {
                        continue;
                    }

                    $missingSlots = [];
                    $baseParts = ['CPU' => $cpu, 'Mainboard' => $mb];

                    if (!empty($rams)) {
                        if (empty($compatRams)) {
                            continue;
                        }
                        $baseParts['RAM'] = $compatRams[0];
                    } else {
                        $missingSlots[] = 'RAM (' . ($ramType ?: 'DDR5') . ')';
                    }

                    if (!empty($ssds)) {
                        if (empty($compatSsds)) {
                            continue;
                        }
                        $ssd = $compatSsds[0];
                        foreach ($compatSsds as $candSsd) {
                            if (in_array('NVME_M2', $candSsd['specs']['STORAGE_INTERFACE'] ?? [], true)) {
                                $ssd = $candSsd;
                                break;
                            }
                        }
                        $baseParts['Ổ cứng'] = $ssd;
                    } else {
                        $missingSlots[] = 'Ổ cứng SSD NVMe M.2';
                    }

                    if (empty($cases)) {
                        $missingSlots[] = 'Vỏ Case (' . ($mb['specs']['FORM_FACTOR'][0] ?? 'ATX') . ')';
                    } elseif (empty($compatCases)) {
                        continue;
                    }

                    if (empty($coolers)) {
                        $missingSlots[] = 'Tản nhiệt CPU (hỗ trợ ' . ($socket === 'LGA1851' ? 'LGA 1851' : $socket) . ')';
                    } elseif (empty($compatCoolers)) {
                        continue;
                    }

                    $vgaCandidates = !empty($vgas) ? $vgas : [null];
                    if (empty($vgas)) {
                        $missingSlots[] = $hasIgpu ? 'VGA rời (tùy chọn nâng cấp Gaming)' : 'VGA rời (BẮT BUỘC vì CPU không có iGPU)';
                    }
                    if (empty($psus)) {
                        $missingSlots[] = "Nguồn PSU (tối thiểu ≥ {$cpuRecPsu}W)";
                    }

                    $isPartial = !empty($missingSlots);
                    if ($isPartial && ($cpuPrice + $mbPrice) > (int)round($budgetVnd * $platformBudgetCapRatio)) {
                        continue;
                    }

                    foreach ($vgaCandidates as $vga) {
                        $parts = $baseParts;
                        $minPsu = $cpuRecPsu;
                        if ($vga !== null) {
                            $parts['VGA'] = $vga;
                            $minPsu = max($minPsu, (int)($vga['specs']['MIN_PSU'][0] ?? 500));
                        }

                        // Chọn Vỏ Case vừa Mainboard & vừa chiều dài VGA
                        $vgaCompatCases = !empty($cases)
                            ? array_values(array_filter($compatCases, static fn($cs) => $vgaFitsCase($vga, $cs)))
                            : [];
                        if (!empty($cases) && empty($vgaCompatCases)) {
                            continue;
                        }

                        // Tìm cặp (Case, Cooler) rẻ nhất tương thích vật lý với nhau
                        if (!empty($cases) && !empty($coolers)) {
                            $pickedCase = null;
                            $pickedCooler = null;
                            $bestPairPrice = PHP_INT_MAX;
                            foreach ($vgaCompatCases as $cs) {
                                foreach ($compatCoolers as $cc) {
                                    if ($coolerFitsCase($cc, $cs)) {
                                        $pairCost = $cs['eff_price'] + $cc['eff_price'];
                                        if ($pairCost < $bestPairPrice) {
                                            $bestPairPrice = $pairCost;
                                            $pickedCase = $cs;
                                            $pickedCooler = $cc;
                                        }
                                        break;
                                    }
                                }
                            }
                            if (!$pickedCase || !$pickedCooler) {
                                continue;
                            }
                            $parts['Vỏ Case'] = $pickedCase;
                            $parts['Tản nhiệt'] = $pickedCooler;
                        } else {
                            if (!empty($cases)) {
                                $parts['Vỏ Case'] = $vgaCompatCases[0];
                            }
                            if (!empty($coolers)) {
                                $parts['Tản nhiệt'] = $compatCoolers[0];
                            }
                        }

                        if (!empty($psus)) {
                            $compatPsus = array_values(array_filter($psus, static fn($x) => (int)($x['specs']['WATTAGE'][0] ?? 0) >= $minPsu));
                            if (empty($compatPsus)) {
                                continue;
                            }
                            $parts['Nguồn (PSU)'] = $compatPsus[0];
                        }

                        $sum = array_sum(array_map(static fn($p) => $p['eff_price'], $parts));
                        if ($sum > $budgetVnd) {
                            continue;
                        }

                        // Nếu đủ 8 linh kiện, nâng cấp hợp lý RAM / SSD / Tản nhiệt / Case theo phần ngân sách còn dư
                        if (!$isPartial) {
                            foreach (array_reverse($compatRams) as $rr) {
                                if ($sum - $parts['RAM']['eff_price'] + $rr['eff_price'] <= $budgetVnd) {
                                    $sum = $sum - $parts['RAM']['eff_price'] + $rr['eff_price'];
                                    $parts['RAM'] = $rr;
                                    break;
                                }
                            }
                            foreach (array_reverse($compatSsds) as $ss) {
                                if (in_array('NVME_M2', $ss['specs']['STORAGE_INTERFACE'] ?? [], true)
                                    && $ss['eff_price'] <= (int)round($budgetVnd * 0.14)
                                    && $sum - $parts['Ổ cứng']['eff_price'] + $ss['eff_price'] <= $budgetVnd) {
                                    $sum = $sum - $parts['Ổ cứng']['eff_price'] + $ss['eff_price'];
                                    $parts['Ổ cứng'] = $ss;
                                    break;
                                }
                            }
                            foreach (array_reverse($compatCoolers) as $cc) {
                                if ($coolerFitsCase($cc, $parts['Vỏ Case'])
                                    && $cc['eff_price'] <= (int)round($budgetVnd * 0.12)
                                    && $sum - $parts['Tản nhiệt']['eff_price'] + $cc['eff_price'] <= $budgetVnd) {
                                    $sum = $sum - $parts['Tản nhiệt']['eff_price'] + $cc['eff_price'];
                                    $parts['Tản nhiệt'] = $cc;
                                    break;
                                }
                            }
                            foreach (array_reverse($vgaCompatCases) as $cs) {
                                if ($coolerFitsCase($parts['Tản nhiệt'], $cs)
                                    && $cs['eff_price'] <= (int)round($budgetVnd * 0.10)
                                    && $sum - $parts['Vỏ Case']['eff_price'] + $cs['eff_price'] <= $budgetVnd) {
                                    $sum = $sum - $parts['Vỏ Case']['eff_price'] + $cs['eff_price'];
                                    $parts['Vỏ Case'] = $cs;
                                    break;
                                }
                            }
                        }

                        // Chấm điểm hiệu năng & độ cân đối CPU <-> Mainboard <-> VGA
                        $ratioPenalty = abs($cpuPrice - $mbPrice) * 0.35;
                        $vgaScore = $vga ? ($vga['eff_price'] * 1.45) : 0;
                        $iGpuBonus = ($vga === null && $hasIgpu) ? 1500000 : 0;
                        $score = $vgaScore + ($cpuPrice * 1.2) + ($mbPrice * 0.65) + ($sum * 0.4) + $iGpuBonus - $ratioPenalty;

                        if ($score > $bestScore) {
                            $bestScore = $score;
                            $bestBuild = [
                                'total'          => $sum,
                                'parts'          => $parts,
                                'socket'         => $socket,
                                'chipset'        => $mbChipset,
                                'ram_type'       => $ramType ?: 'DDR5',
                                'form_factor'    => $mb['specs']['FORM_FACTOR'][0] ?? 'ATX',
                                'min_psu'        => $minPsu,
                                'psu_wattage'    => isset($parts['Nguồn (PSU)']) ? (int)($parts['Nguồn (PSU)']['specs']['WATTAGE'][0] ?? $minPsu) : 0,
                                'cpu_tdp'        => $cpuTdp,
                                'cooler_max_tdp' => isset($parts['Tản nhiệt']) ? (int)($parts['Tản nhiệt']['specs']['MAX_TDP'][0] ?? 0) : 0,
                                'vga_length_mm'  => $vga ? (int)($vga['specs']['LENGTH_MM'][0] ?? 0) : 0,
                                'case_max_gpu'   => isset($parts['Vỏ Case']) ? (int)($parts['Vỏ Case']['specs']['MAX_GPU_LENGTH_MM'][0] ?? 0) : 0,
                                'has_igpu'       => $hasIgpu,
                                'has_vga'        => $vga !== null,
                                'partial_stock'  => $isPartial,
                                'missing_slots'  => $missingSlots,
                            ];
                        }
                    }
                }
            }

            return $bestBuild;
        };

        // Thử ưu tiên: (1) Cân bằng giá chặt + giữ ngân sách cho linh kiện phụ (tối đa 60% ngân sách cho CPU+MB khi thiếu linh kiện phụ),
        // (2) Nới lên 100% nếu ngân sách hẹp hoặc danh mục thiếu linh kiện phụ,
        // (3) Nới balance nếu kho chỉ có ít mã để tránh báo rỗng oan.
        $bestBuild = $evaluateBuilds(true, $hasAllSupportCats ? 1.0 : ($budgetVnd >= 16000000 ? 0.60 : 1.0));
        if (!$bestBuild && !$hasAllSupportCats) {
            $bestBuild = $evaluateBuilds(true, 1.0);
        }
        if (!$bestBuild) {
            $bestBuild = $evaluateBuilds(false, 1.0);
        }

        if (!$bestBuild) {
            return [
                'found'   => false,
                'budget'  => $budgetVnd,
                'message' => 'Ngân sách hiện tại chưa đủ cho cấu hình tương thích còn hàng ở nền tảng đã chọn. Gợi ý nâng ngân sách (VD: 20.000.000₫ – 60.000.000₫) hoặc chọn "Tự động chọn tốt nhất".',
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

        $displaySocket = $bestBuild['socket'] === 'LGA1851' ? 'LGA 1851' : $bestBuild['socket'];
        $checks = [
            "Socket CPU & Mainboard khớp chuẩn {$displaySocket}" . ($bestBuild['chipset'] ? " (Chipset {$bestBuild['chipset']})" : ''),
            "Chuẩn bộ nhớ RAM hỗ trợ: {$bestBuild['ram_type']}",
        ];
        if ($bestBuild['psu_wattage'] > 0) {
            $checks[] = "Nguồn {$bestBuild['psu_wattage']}W ≥ mức khuyến nghị {$bestBuild['min_psu']}W";
        } else {
            $checks[] = "Công suất nguồn (PSU) khuyến nghị tối thiểu: {$bestBuild['min_psu']}W";
        }
        if (!$bestBuild['partial_stock']) {
            $gpuNote = ($bestBuild['vga_length_mm'] > 0 && $bestBuild['case_max_gpu'] > 0)
                ? " & VGA {$bestBuild['vga_length_mm']}mm ≤ {$bestBuild['case_max_gpu']}mm"
                : '';
            $tdpNote = ($bestBuild['cooler_max_tdp'] > 0)
                ? " (tải TDP {$bestBuild['cooler_max_tdp']}W ≥ CPU {$bestBuild['cpu_tdp']}W)"
                : '';
            $checks[] = "Vỏ Case vừa chuẩn {$bestBuild['form_factor']}{$gpuNote}";
            $checks[] = "Tản nhiệt khớp socket {$displaySocket}{$tdpNote}";
        }

        $warnings = [];
        if (!$bestBuild['has_igpu'] && !$bestBuild['has_vga']) {
            $warnings[] = 'CPU đã chọn không có GPU tích hợp (dòng F/KF) — bắt buộc lắp kèm VGA rời để xuất hình.';
        } elseif (!$bestBuild['has_igpu'] && $bestBuild['has_vga']) {
            $checks[] = 'Đã ghép kèm VGA rời bắt buộc cho CPU không có iGPU';
        }

        return [
            'found'         => true,
            'budget'        => $budgetVnd,
            'total'         => $bestBuild['total'],
            'remaining'     => $budgetVnd - $bestBuild['total'],
            'partial_stock' => $bestBuild['partial_stock'],
            'missing_slots' => $bestBuild['missing_slots'],
            'warnings'      => $warnings,
            'checks'        => $checks,
            'items'         => $items,
        ];
    }
}
