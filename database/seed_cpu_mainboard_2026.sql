-- =====================================================================
-- SEED BỔ SUNG CPU & MAINBOARD MỚI 2026 (AN TOÀN, KHÔNG TRÙNG LẶP)
-- Tương thích MySQL 8.0+ / MariaDB 10.6+ / TiDB Cloud
-- Bao gồm:
--   - 10 CPU Desktop (5 AMD AM5, 5 Intel LGA 1851)
--   - 10 Chip ARM/SoC tham khảo (5 Apple Silicon, 5 Qualcomm — BUILD_ELIGIBLE=NO)
--   - 20 Mainboard (ASUS, Gigabyte, MSI, ASRock — AM5 / LGA 1851 / LGA 1700)
-- =====================================================================
SET NAMES utf8mb4;
SET time_zone = '+07:00';
SET FOREIGN_KEY_CHECKS = 0;

-- 1. Đảm bảo danh mục CPU & MAINBOARD tồn tại (giữ nguyên ID nếu đã có)
INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'CPU (Bộ vi xử lý)', 'cpu', 'CPU', 'Vi xử lý Intel Core & AMD Ryzen chính hãng', 'cpu', 'assets/images/products/cpu-intel.jpg', 1, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'CPU' OR slug = 'cpu');

INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'Mainboard (Bo mạch chủ)', 'mainboard', 'MAINBOARD', 'Bo mạch chủ AM5, LGA1851, LGA1700 DDR4/DDR5', 'motherboard', 'assets/images/products/mb-atx.jpg', 2, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'MAINBOARD' OR slug = 'mainboard');

SET @cat_cpu := (SELECT category_id FROM categories WHERE code = 'CPU' ORDER BY category_id ASC LIMIT 1);
SET @cat_mb  := (SELECT category_id FROM categories WHERE code = 'MAINBOARD' ORDER BY category_id ASC LIMIT 1);

-- Cập nhật mô tả danh mục Mainboard để phản ánh socket mới
UPDATE categories
SET description = 'Bo mạch chủ AM5, LGA1851, LGA1700 DDR4/DDR5 chính hãng'
WHERE category_id = @cat_mb;

-- =====================================================================
-- 2. CPU DESKTOP (AMD AM5 & INTEL LGA 1851) — ĐỦ THÔNG SỐ BUILD PC
-- =====================================================================

-- 2.1 AMD Ryzen 9 9950X3D
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-AMD-9950X3D', 'AMD Ryzen 9 9950X3D', 'amd-ryzen-9-9950x3d', 'AMD', 'Malaysia', 36, 15950000, NULL, 10,
        '16C/32T, 3D V-Cache 144MB, Boost 5.7GHz, Socket AM5, TDP 170W',
        'Vi xử lý flagship AMD Ryzen 9 9950X3D kiến trúc Zen 5 tích hợp 3D V-Cache thế hệ mới (144MB Cache), 16 nhân 32 luồng, xung Boost tối đa 5.7GHz, hỗ trợ RAM DDR5 trên socket AM5.', 1, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.2 AMD Ryzen 9 9950X
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-AMD-9950X', 'AMD Ryzen 9 9950X', 'amd-ryzen-9-9950x', 'AMD', 'Malaysia', 36, 13990000, NULL, 12,
        '16C/32T, kiến trúc Zen 5, Boost 5.7GHz, 80MB Cache, Socket AM5, TDP 170W',
        'AMD Ryzen 9 9950X sở hữu 16 nhân 32 luồng Zen 5, tổng bộ nhớ đệm 80MB, xung nhịp tối đa 5.7GHz, tương thích bo mạch chủ AM5 DDR5.', 1, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.3 AMD Ryzen 9 9900X
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-AMD-9900X', 'AMD Ryzen 9 9900X', 'amd-ryzen-9-9900x', 'AMD', 'Malaysia', 36, 10535000, NULL, 14,
        '12C/24T, kiến trúc Zen 5, Boost 5.6GHz, Socket AM5, TDP 120W',
        'AMD Ryzen 9 9900X 12 nhân 24 luồng, xung Boost 5.6GHz với mức TDP tối ưu 120W, lựa chọn cân bằng cho render & gaming cao cấp trên AM5.', 1, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.4 AMD Ryzen 7 9700X
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-AMD-9700X', 'AMD Ryzen 7 9700X', 'amd-ryzen-7-9700x', 'AMD', 'Malaysia', 36, 5999000, NULL, 18,
        '8C/16T, Boost 5.5GHz, 32MB L3 Cache, Socket AM5, TDP 65W mát mẻ',
        'AMD Ryzen 7 9700X 8 nhân 16 luồng Zen 5, xung Boost 5.5GHz, 32MB Cache, TDP chỉ 65W siêu tiết kiệm điện cho dàn PC gaming tầm trung - cao.', 1, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.5 AMD Ryzen 7 7700
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-AMD-7700', 'AMD Ryzen 7 7700', 'amd-ryzen-7-7700', 'AMD', 'Malaysia', 36, 4990000, NULL, 20,
        '8C/16T, Boost 5.3GHz, 32MB Cache, Socket AM5, TDP 65W',
        'AMD Ryzen 7 7700 8 nhân 16 luồng chuẩn AM5 DDR5 giá cực tốt, hiệu năng ổn định cho gaming 1080p/2K và đồ họa cơ bản.', 1, 0, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.6 Intel Core Ultra 9 285K
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-INT-U9-285K', 'Intel Core Ultra 9 285K', 'intel-core-ultra-9-285k', 'Intel', 'Việt Nam', 36, 14990000, NULL, 10,
        '24C/24T, tích hợp NPU AI, Socket LGA 1851, hỗ trợ RAM DDR5',
        'Intel Core Ultra 9 285K (Arrow Lake-S) 24 nhân 24 luồng, tích hợp NPU xử lý AI chuyên dụng, chạy trên bo mạch chủ Socket LGA 1851 (Z890) DDR5.', 1, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.7 Intel Core Ultra 7 270K Plus
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-INT-U7-270KP', 'Intel Core Ultra 7 270K Plus', 'intel-core-ultra-7-270k-plus', 'Intel', 'Việt Nam', 36, 7990000, NULL, 14,
        '24C/24T, Boost 5.5GHz, 36MB Cache, Socket LGA 1851, DDR5',
        'Intel Core Ultra 7 270K Plus với 24 nhân 24 luồng, xung Boost 5.5GHz và bộ nhớ đệm 36MB Cache trên nền tảng Socket LGA 1851.', 1, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.8 Intel Core Ultra 7 265K
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-INT-U7-265K', 'Intel Core Ultra 7 265K', 'intel-core-ultra-7-265k', 'Intel', 'Việt Nam', 36, 7950000, NULL, 16,
        '20C/20T, Boost 5.5GHz, 30MB Cache, Socket LGA 1851, DDR5',
        'Intel Core Ultra 7 265K 20 nhân 20 luồng, xung nhịp tối đa 5.5GHz, 30MB Cache, tích hợp NPU AI và đồ họa tích hợp cho dàn PC LGA 1851.', 1, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.9 Intel Core Ultra 5 250K Plus
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-INT-U5-250KP', 'Intel Core Ultra 5 250K Plus', 'intel-core-ultra-5-250k-plus', 'Intel', 'Việt Nam', 36, 5500000, NULL, 18,
        '18C/18T (6P+12E), Boost 5.3GHz, 30MB Cache, Socket LGA 1851',
        'Intel Core Ultra 5 250K Plus sở hữu 18 nhân 18 luồng (6 P-Core + 12 E-Core), xung Boost 5.3GHz, 30MB Cache, hiệu năng/giá xuất sắc trên Socket LGA 1851.', 1, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- 2.10 Intel Core Ultra 5 245KF (không iGPU — bắt buộc VGA rời)
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES (@cat_cpu, 'CPU-INT-U5-245KF', 'Intel Core Ultra 5 245KF', 'intel-core-ultra-5-245kf', 'Intel', 'Việt Nam', 36, 4590000, NULL, 20,
        '14C/14T, Boost 5.2GHz, Socket LGA 1851 (Không GPU tích hợp - bắt buộc dùng VGA rời)',
        'Intel Core Ultra 5 245KF 14 nhân 14 luồng, xung Boost 5.2GHz. Lưu ý: phiên bản KF không có GPU tích hợp, bắt buộc phải lắp kèm card màn hình (VGA rời) khi build PC.', 0, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- =====================================================================
-- 3. CHIP ARM / TÍCH HỢP (THAM KHẢO — LOẠI TRỪ KHỎI /build-pc DESKTOP)
-- =====================================================================
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES
(@cat_cpu, 'SOC-APL-M5-ULTRA', 'Apple M5 Ultra', 'apple-m5-ultra', 'Apple', 'Mỹ', 12, 45000000, NULL, 5,
 'Chip ARM SoC tích hợp hiệu năng siêu cao (chỉ tham khảo, không dùng cho Build PC Desktop)',
 'Apple M5 Ultra kiến trúc ARM SoC tích hợp GPU & Unified Memory. Sản phẩm trưng bày/tham khảo, không tương thích mainboard PC desktop tự lắp.', 0, 1, 'active'),
(@cat_cpu, 'SOC-APL-M6', 'Apple M6', 'apple-m6', 'Apple', 'Mỹ', 12, 28000000, NULL, 5,
 'Chip ARM SoC Apple Silicon thế hệ mới (tham khảo, không ghép Build PC Desktop)',
 'Apple M6 kiến trúc ARM SoC tối ưu AI và tiết kiệm năng lượng. Không dùng để lắp ráp với bo mạch chủ desktop.', 0, 1, 'active'),
(@cat_cpu, 'SOC-APL-M5-PRO', 'Apple M5 Pro', 'apple-m5-pro', 'Apple', 'Mỹ', 12, 25000000, NULL, 5,
 'Chip ARM SoC Apple Silicon dòng Pro (tham khảo, không ghép Build PC Desktop)',
 'Apple M5 Pro tích hợp CPU/GPU/Unified Memory trên một đế SoC. Chỉ trưng bày tham khảo.', 0, 1, 'active'),
(@cat_cpu, 'SOC-APL-M5', 'Apple M5', 'apple-m5', 'Apple', 'Mỹ', 12, 18000000, NULL, 5,
 'Chip ARM SoC Apple Silicon tiêu chuẩn (tham khảo, không ghép Build PC Desktop)',
 'Apple M5 kiến trúc ARM hiệu suất cao. Không tương thích bo mạch chủ desktop x86.', 0, 1, 'active'),
(@cat_cpu, 'SOC-APL-M4', 'Apple M4', 'apple-m4', 'Apple', 'Mỹ', 12, 15000000, NULL, 5,
 'Chip ARM SoC Apple Silicon M4 (tham khảo, không ghép Build PC Desktop)',
 'Apple M4 tích hợp Neural Engine mạnh mẽ. Chỉ phục vụ trưng bày/tham khảo.', 0, 0, 'active'),
(@cat_cpu, 'SOC-QC-8ELITE-G5', 'Qualcomm Snapdragon 8 Elite Gen 5', 'qualcomm-snapdragon-8-elite-gen-5', 'Qualcomm', 'Mỹ', 12, 12000000, NULL, 5,
 'Chip ARM SoC Qualcomm hiệu năng cao (tham khảo, không ghép Build PC Desktop)',
 'Qualcomm Snapdragon 8 Elite Gen 5 kiến trúc ARM64 Oryon thế hệ mới. Chỉ trưng bày tham khảo, không dùng cho PC desktop tự lắp.', 0, 1, 'active'),
(@cat_cpu, 'SOC-QC-8ELITE', 'Qualcomm Snapdragon 8 Elite', 'qualcomm-snapdragon-8-elite', 'Qualcomm', 'Mỹ', 12, 10000000, NULL, 5,
 'Chip ARM SoC Qualcomm Snapdragon 8 Elite (tham khảo, không ghép Build PC Desktop)',
 'Qualcomm Snapdragon 8 Elite tích hợp CPU Oryon, GPU Adreno & NPU Hexagon. Không dùng trong cấu hình PC Desktop.', 0, 0, 'active'),
(@cat_cpu, 'SOC-QC-XELITE-80', 'Qualcomm Snapdragon X Elite (X1E-80-100)', 'qualcomm-snapdragon-x-elite-x1e-80-100', 'Qualcomm', 'Mỹ', 12, 14500000, NULL, 5,
 'Chip ARM SoC Copilot+ PC X1E-80-100 (tham khảo, không ghép Build PC Desktop)',
 'Qualcomm Snapdragon X Elite (X1E-80-100) dành cho thiết bị ARM tích hợp. Không ghép vào mainboard desktop.', 0, 0, 'active'),
(@cat_cpu, 'SOC-QC-X-26', 'Qualcomm Snapdragon X (X1-26-100)', 'qualcomm-snapdragon-x-x1-26-100', 'Qualcomm', 'Mỹ', 12, 8500000, NULL, 5,
 'Chip ARM SoC Qualcomm Snapdragon X X1-26-100 (tham khảo, không ghép Build PC Desktop)',
 'Qualcomm Snapdragon X (X1-26-100) kiến trúc ARM tích hợp. Không sử dụng trong bộ lọc Build PC desktop.', 0, 0, 'active'),
(@cat_cpu, 'SOC-QC-X35', 'Qualcomm Snapdragon X35', 'qualcomm-snapdragon-x35', 'Qualcomm', 'Mỹ', 12, 6500000, NULL, 5,
 'Chip tích hợp Qualcomm Snapdragon X35 (tham khảo, không ghép Build PC Desktop)',
 'Qualcomm Snapdragon X35 dành cho nền tảng ARM tích hợp. Không tương thích mainboard desktop.', 0, 0, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), status='active';

-- =====================================================================
-- 4. MAINBOARD (ASUS, GIGABYTE, MSI, ASROCK) — 20 MÃ
-- =====================================================================
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, short_description, description, is_featured, is_new, status)
VALUES
-- ASUS (5)
(@cat_mb, 'MB-ASUS-X870E-HERO', 'ASUS ROG Crosshair X870E Hero', 'asus-rog-crosshair-x870e-hero', 'ASUS', 'Đài Loan', 36, 16990000, NULL, 8,
 'Socket AM5 | Chipset X870E | RAM DDR5 | Chuẩn ATX cao cấp',
 'Bo mạch chủ flagship ASUS ROG Crosshair X870E Hero hỗ trợ CPU AMD Ryzen Socket AM5, RAM DDR5, chuẩn ATX với dàn VRM khủng và PCIe 5.0.', 1, 1, 'active'),
(@cat_mb, 'MB-ASUS-Z890-HERO', 'ASUS ROG Maximus Z890 Hero', 'asus-rog-maximus-z890-hero', 'ASUS', 'Đài Loan', 36, 16500000, NULL, 8,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn ATX cao cấp',
 'Bo mạch chủ đầu bảng ASUS ROG Maximus Z890 Hero dành cho Intel Core Ultra Socket LGA 1851, hỗ trợ DDR5 và kết nối Thunderbolt/WiFi 7.', 1, 1, 'active'),
(@cat_mb, 'MB-ASUS-Z890-TUF', 'ASUS TUF Gaming Z890-Plus WiFi DDR5', 'asus-tuf-gaming-z890-plus-wifi-ddr5', 'ASUS', 'Đài Loan', 36, 6890000, NULL, 15,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn ATX',
 'ASUS TUF Gaming Z890-Plus WiFi DDR5 chuẩn ATX bền bỉ chuẩn quân đội cho Intel Core Ultra LGA 1851.', 1, 1, 'active'),
(@cat_mb, 'MB-ASUS-B850-TUF', 'ASUS TUF Gaming B850-Plus WiFi', 'asus-tuf-gaming-b850-plus-wifi', 'ASUS', 'Đài Loan', 36, 5490000, NULL, 16,
 'Socket AM5 | Chipset B850 | RAM DDR5 | Chuẩn ATX',
 'ASUS TUF Gaming B850-Plus WiFi tối ưu P/P cho AMD Ryzen Socket AM5 DDR5 chuẩn ATX.', 1, 1, 'active'),
(@cat_mb, 'MB-ASUS-Z890-PRIME', 'ASUS Prime Z890-P DDR5', 'asus-prime-z890-p-ddr5', 'ASUS', 'Đài Loan', 36, 5585000, NULL, 18,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn ATX',
 'ASUS Prime Z890-P DDR5 là lựa chọn tối ưu chi phí cho cấu hình Intel Core Ultra Socket LGA 1851.', 0, 1, 'active'),

-- Gigabyte (5)
(@cat_mb, 'MB-GB-X870E-MASTER', 'Gigabyte X870E AORUS Master', 'gigabyte-x870e-aorus-master', 'Gigabyte', 'Đài Loan', 36, 13990000, NULL, 10,
 'Socket AM5 | Chipset X870E | RAM DDR5 | Chuẩn ATX',
 'Gigabyte X870E AORUS Master hiệu năng cao cấp cho AMD Ryzen 9000 Socket AM5, tản nhiệt VRM tối ưu và nhiều khe M.2 NVMe.', 1, 1, 'active'),
(@cat_mb, 'MB-GB-X870E-AERO-X3D', 'Gigabyte X870E Aero X3D Wood', 'gigabyte-x870e-aero-x3d-wood', 'Gigabyte', 'Đài Loan', 36, 11500000, NULL, 9,
 'Socket AM5 | Chipset X870E | RAM DDR5 | Chuẩn ATX thiết kế sáng tạo',
 'Gigabyte X870E Aero X3D Wood thiết kế độc đáo cho Creator & chip Ryzen X3D Socket AM5 DDR5.', 0, 1, 'active'),
(@cat_mb, 'MB-GB-Z890-EAGLE', 'Gigabyte Z890 Eagle WiFi 7', 'gigabyte-z890-eagle-wifi-7', 'Gigabyte', 'Đài Loan', 36, 6990000, NULL, 14,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn ATX | WiFi 7',
 'Gigabyte Z890 Eagle WiFi 7 trang bị mạng WiFi 7, PCIe 5.0 cho Intel Core Ultra Socket LGA 1851.', 1, 1, 'active'),
(@cat_mb, 'MB-GB-Z890-UD', 'Gigabyte Z890 UD', 'gigabyte-z890-ud', 'Gigabyte', 'Đài Loan', 36, 5340000, NULL, 18,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn ATX',
 'Gigabyte Z890 UD dòng Ultra Durable ổn định, giá tốt nhất phân khúc Z890 LGA 1851 DDR5.', 0, 1, 'active'),
(@cat_mb, 'MB-GB-B650M-ELITE', 'Gigabyte B650M AORUS Elite AX', 'gigabyte-b650m-aorus-elite-ax', 'Gigabyte', 'Đài Loan', 36, 4690000, NULL, 20,
 'Socket AM5 | Chipset B650 | RAM DDR5 | Chuẩn mATX',
 'Gigabyte B650M AORUS Elite AX chuẩn mATX nhỏ gọn, dàn VRM khỏe chạy mượt Ryzen 7 / Ryzen 9 AM5.', 1, 0, 'active'),

-- MSI (5)
(@cat_mb, 'MB-MSI-Z890-ACE', 'MSI MEG Z890 ACE', 'msi-meg-z890-ace', 'MSI', 'Đài Loan', 36, 17590000, NULL, 6,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn E-ATX/ATX cao cấp',
 'MSI MEG Z890 ACE siêu phẩm dành cho ép xung và workstation Intel Core Ultra Socket LGA 1851 DDR5.', 1, 1, 'active'),
(@cat_mb, 'MB-MSI-X870-TOMAHAWK', 'MSI MAG X870 Tomahawk WiFi', 'msi-mag-x870-tomahawk-wifi', 'MSI', 'Đài Loan', 36, 7990000, NULL, 14,
 'Socket AM5 | Chipset X870 | RAM DDR5 | Chuẩn ATX',
 'MSI MAG X870 Tomahawk WiFi trang bị USB4 40Gbps, WiFi 7 và khe M.2 PCIe 5.0 cho AMD AM5.', 1, 1, 'active'),
(@cat_mb, 'MB-MSI-B850-TOMAHAWK', 'MSI MAG B850 Tomahawk MAX WiFi II', 'msi-mag-b850-tomahawk-max-wifi-ii', 'MSI', 'Đài Loan', 36, 5990000, NULL, 16,
 'Socket AM5 | Chipset B850 | RAM DDR5 | Chuẩn ATX',
 'MSI MAG B850 Tomahawk MAX WiFi II thế hệ mới cân bằng hiệu năng và kết nối cho dàn máy AM5 DDR5.', 1, 1, 'active'),
(@cat_mb, 'MB-MSI-Z890-GAMING', 'MSI Z890 Gaming Plus WiFi', 'msi-z890-gaming-plus-wifi', 'MSI', 'Đài Loan', 36, 7210000, NULL, 14,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn ATX',
 'MSI Z890 Gaming Plus WiFi tối ưu cho game thủ sử dụng CPU Intel Core Ultra LGA 1851 DDR5.', 0, 1, 'active'),
(@cat_mb, 'MB-MSI-B760M-PZ', 'MSI B760M Project Zero', 'msi-b760m-project-zero', 'MSI', 'Đài Loan', 36, 4590000, NULL, 15,
 'Socket LGA 1700 | Chipset B760 | RAM DDR5 | Chuẩn mATX giấu dây',
 'MSI B760M Project Zero thiết kế đầu cắm mặt sau độc đáo, hỗ trợ Intel Gen 12/13/14 Socket LGA 1700 và RAM DDR5.', 0, 0, 'active'),

-- ASRock (5)
(@cat_mb, 'MB-ASR-X870E-TAICHI', 'ASRock X870E Taichi', 'asrock-x870e-taichi', 'ASRock', 'Đài Loan', 36, 11990000, NULL, 9,
 'Socket AM5 | Chipset X870E | RAM DDR5 | Chuẩn E-ATX/ATX',
 'ASRock X870E Taichi sở hữu VRM 24+2+1 phase cao cấp, chuẩn E-ATX/ATX cho AMD Ryzen 9 AM5.', 1, 1, 'active'),
(@cat_mb, 'MB-ASR-Z890-TAICHI', 'ASRock Z890 Taichi', 'asrock-z890-taichi', 'ASRock', 'Đài Loan', 36, 11490000, NULL, 9,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn E-ATX/ATX',
 'ASRock Z890 Taichi bo mạch chủ cao cấp chuẩn E-ATX/ATX dành cho Intel Core Ultra LGA 1851.', 0, 1, 'active'),
(@cat_mb, 'MB-ASR-Z890-PRORS', 'ASRock Z890 Pro RS WiFi White', 'asrock-z890-pro-rs-wifi-white', 'ASRock', 'Đài Loan', 36, 6290000, NULL, 14,
 'Socket LGA 1851 | Chipset Z890 | RAM DDR5 | Chuẩn ATX tông Trắng',
 'ASRock Z890 Pro RS WiFi White thiết kế trắng tinh tế, hỗ trợ trọn vẹn CPU Intel Core Ultra LGA 1851 DDR5.', 0, 1, 'active'),
(@cat_mb, 'MB-ASR-B850-STEEL', 'ASRock B850 Steel Legend WiFi', 'asrock-b850-steel-legend-wifi', 'ASRock', 'Đài Loan', 36, 5290000, NULL, 16,
 'Socket AM5 | Chipset B850 | RAM DDR5 | Chuẩn ATX',
 'ASRock B850 Steel Legend WiFi bền bỉ, đẹp mắt, tối ưu cho cấu hình AMD AM5 DDR5.', 0, 1, 'active'),
(@cat_mb, 'MB-ASR-B850I-LIGHT', 'ASRock B850I Lightning WiFi', 'asrock-b850i-lightning-wifi', 'ASRock', 'Đài Loan', 36, 5190000, NULL, 12,
 'Socket AM5 | Chipset B850 | RAM DDR5 | Chuẩn Mini-ITX siêu gọn',
 'ASRock B850I Lightning WiFi chuẩn Mini-ITX nhỏ gọn cho các bộ PC SFF dùng CPU AMD AM5 DDR5.', 0, 1, 'active')
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), brand=VALUES(brand), price=VALUES(price), stock=GREATEST(stock, VALUES(stock)), short_description=VALUES(short_description), description=VALUES(description), is_featured=VALUES(is_featured), is_new=VALUES(is_new), status='active';

-- =====================================================================
-- 5. ĐỒNG BỘ ẢNH ĐẠI DIỆN BỀN VỮNG (CHỈ THÊM NẾU SẢN PHẨM CHƯA CÓ ẢNH)
-- =====================================================================
INSERT INTO product_images (product_id, image_url, alt_text, is_primary, sort_order)
SELECT p.product_id,
       CASE
         WHEN p.brand = 'AMD' THEN 'assets/images/products/cpu-amd.jpg'
         WHEN p.brand IN ('Intel', 'Apple', 'Qualcomm') THEN 'assets/images/products/cpu-intel.jpg'
         WHEN p.sku IN ('MB-GB-B650M-ELITE', 'MB-MSI-B760M-PZ', 'MB-ASR-B850I-LIGHT') THEN 'assets/images/products/mb-matx.jpg'
         ELSE 'assets/images/products/mb-atx.jpg'
       END,
       p.name, 1, 0
FROM products p
WHERE p.sku IN (
  'CPU-AMD-9950X3D','CPU-AMD-9950X','CPU-AMD-9900X','CPU-AMD-9700X','CPU-AMD-7700',
  'CPU-INT-U9-285K','CPU-INT-U7-270KP','CPU-INT-U7-265K','CPU-INT-U5-250KP','CPU-INT-U5-245KF',
  'SOC-APL-M5-ULTRA','SOC-APL-M6','SOC-APL-M5-PRO','SOC-APL-M5','SOC-APL-M4',
  'SOC-QC-8ELITE-G5','SOC-QC-8ELITE','SOC-QC-XELITE-80','SOC-QC-X-26','SOC-QC-X35',
  'MB-ASUS-X870E-HERO','MB-ASUS-Z890-HERO','MB-ASUS-Z890-TUF','MB-ASUS-B850-TUF','MB-ASUS-Z890-PRIME',
  'MB-GB-X870E-MASTER','MB-GB-X870E-AERO-X3D','MB-GB-Z890-EAGLE','MB-GB-Z890-UD','MB-GB-B650M-ELITE',
  'MB-MSI-Z890-ACE','MB-MSI-X870-TOMAHAWK','MB-MSI-B850-TOMAHAWK','MB-MSI-Z890-GAMING','MB-MSI-B760M-PZ',
  'MB-ASR-X870E-TAICHI','MB-ASR-Z890-TAICHI','MB-ASR-Z890-PRORS','MB-ASR-B850-STEEL','MB-ASR-B850I-LIGHT'
)
AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id = p.product_id);

-- =====================================================================
-- 6. ĐỒNG BỘ THÔNG SỐ KỸ THUẬT CHUẨN HÓA (PRODUCT_SPECS) KHÔNG TRÙNG LẶP
-- =====================================================================
INSERT INTO product_specs (product_id, spec_key, spec_value)
SELECT p.product_id, s.spec_key, s.spec_value
FROM products p
INNER JOIN (
  -- AMD Desktop CPUs (AM5 / DDR5)
  SELECT 'CPU-AMD-9950X3D' AS sku, 'SOCKET' AS spec_key, 'AM5' AS spec_value UNION ALL
  SELECT 'CPU-AMD-9950X3D', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-AMD-9950X3D', 'TDP', '170' UNION ALL
  SELECT 'CPU-AMD-9950X3D', 'RECOMMENDED_PSU', '750' UNION ALL
  SELECT 'CPU-AMD-9950X3D', 'CORES_THREADS', '16C/32T' UNION ALL
  SELECT 'CPU-AMD-9950X3D', 'BOOST_CLOCK', '5.7GHZ' UNION ALL
  SELECT 'CPU-AMD-9950X3D', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-AMD-9950X3D', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CPU-AMD-9950X', 'SOCKET', 'AM5' UNION ALL
  SELECT 'CPU-AMD-9950X', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-AMD-9950X', 'TDP', '170' UNION ALL
  SELECT 'CPU-AMD-9950X', 'RECOMMENDED_PSU', '750' UNION ALL
  SELECT 'CPU-AMD-9950X', 'CORES_THREADS', '16C/32T' UNION ALL
  SELECT 'CPU-AMD-9950X', 'BOOST_CLOCK', '5.7GHZ' UNION ALL
  SELECT 'CPU-AMD-9950X', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-AMD-9950X', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CPU-AMD-9900X', 'SOCKET', 'AM5' UNION ALL
  SELECT 'CPU-AMD-9900X', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-AMD-9900X', 'TDP', '120' UNION ALL
  SELECT 'CPU-AMD-9900X', 'RECOMMENDED_PSU', '650' UNION ALL
  SELECT 'CPU-AMD-9900X', 'CORES_THREADS', '12C/24T' UNION ALL
  SELECT 'CPU-AMD-9900X', 'BOOST_CLOCK', '5.6GHZ' UNION ALL
  SELECT 'CPU-AMD-9900X', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-AMD-9900X', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CPU-AMD-9700X', 'SOCKET', 'AM5' UNION ALL
  SELECT 'CPU-AMD-9700X', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-AMD-9700X', 'TDP', '65' UNION ALL
  SELECT 'CPU-AMD-9700X', 'RECOMMENDED_PSU', '550' UNION ALL
  SELECT 'CPU-AMD-9700X', 'CORES_THREADS', '8C/16T' UNION ALL
  SELECT 'CPU-AMD-9700X', 'BOOST_CLOCK', '5.5GHZ' UNION ALL
  SELECT 'CPU-AMD-9700X', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-AMD-9700X', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CPU-AMD-7700', 'SOCKET', 'AM5' UNION ALL
  SELECT 'CPU-AMD-7700', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-AMD-7700', 'TDP', '65' UNION ALL
  SELECT 'CPU-AMD-7700', 'RECOMMENDED_PSU', '550' UNION ALL
  SELECT 'CPU-AMD-7700', 'CORES_THREADS', '8C/16T' UNION ALL
  SELECT 'CPU-AMD-7700', 'BOOST_CLOCK', '5.3GHZ' UNION ALL
  SELECT 'CPU-AMD-7700', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-AMD-7700', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  -- Intel Desktop CPUs (LGA1851 / DDR5)
  SELECT 'CPU-INT-U9-285K', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'CPU-INT-U9-285K', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-INT-U9-285K', 'TDP', '125' UNION ALL
  SELECT 'CPU-INT-U9-285K', 'RECOMMENDED_PSU', '750' UNION ALL
  SELECT 'CPU-INT-U9-285K', 'CORES_THREADS', '24C/24T' UNION ALL
  SELECT 'CPU-INT-U9-285K', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-INT-U9-285K', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CPU-INT-U7-270KP', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'CPU-INT-U7-270KP', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-INT-U7-270KP', 'TDP', '125' UNION ALL
  SELECT 'CPU-INT-U7-270KP', 'RECOMMENDED_PSU', '650' UNION ALL
  SELECT 'CPU-INT-U7-270KP', 'CORES_THREADS', '24C/24T' UNION ALL
  SELECT 'CPU-INT-U7-270KP', 'BOOST_CLOCK', '5.5GHZ' UNION ALL
  SELECT 'CPU-INT-U7-270KP', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-INT-U7-270KP', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CPU-INT-U7-265K', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'CPU-INT-U7-265K', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-INT-U7-265K', 'TDP', '125' UNION ALL
  SELECT 'CPU-INT-U7-265K', 'RECOMMENDED_PSU', '650' UNION ALL
  SELECT 'CPU-INT-U7-265K', 'CORES_THREADS', '20C/20T' UNION ALL
  SELECT 'CPU-INT-U7-265K', 'BOOST_CLOCK', '5.5GHZ' UNION ALL
  SELECT 'CPU-INT-U7-265K', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-INT-U7-265K', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CPU-INT-U5-250KP', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'CPU-INT-U5-250KP', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-INT-U5-250KP', 'TDP', '125' UNION ALL
  SELECT 'CPU-INT-U5-250KP', 'RECOMMENDED_PSU', '550' UNION ALL
  SELECT 'CPU-INT-U5-250KP', 'CORES_THREADS', '18C/18T' UNION ALL
  SELECT 'CPU-INT-U5-250KP', 'BOOST_CLOCK', '5.3GHZ' UNION ALL
  SELECT 'CPU-INT-U5-250KP', 'IGPU', 'YES' UNION ALL
  SELECT 'CPU-INT-U5-250KP', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CPU-INT-U5-245KF', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'CPU-INT-U5-245KF', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'CPU-INT-U5-245KF', 'TDP', '125' UNION ALL
  SELECT 'CPU-INT-U5-245KF', 'RECOMMENDED_PSU', '550' UNION ALL
  SELECT 'CPU-INT-U5-245KF', 'CORES_THREADS', '14C/14T' UNION ALL
  SELECT 'CPU-INT-U5-245KF', 'BOOST_CLOCK', '5.2GHZ' UNION ALL
  SELECT 'CPU-INT-U5-245KF', 'IGPU', 'NO' UNION ALL
  SELECT 'CPU-INT-U5-245KF', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  -- Apple & Qualcomm Reference SoCs (Excluded from Desktop /build-pc)
  SELECT 'SOC-APL-M5-ULTRA', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-APL-M5-ULTRA', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-APL-M5-ULTRA', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-APL-M6', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-APL-M6', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-APL-M6', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-APL-M5-PRO', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-APL-M5-PRO', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-APL-M5-PRO', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-APL-M5', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-APL-M5', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-APL-M5', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-APL-M4', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-APL-M4', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-APL-M4', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-QC-8ELITE-G5', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-QC-8ELITE-G5', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-QC-8ELITE-G5', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-QC-8ELITE', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-QC-8ELITE', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-QC-8ELITE', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-QC-XELITE-80', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-QC-XELITE-80', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-QC-XELITE-80', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-QC-X-26', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-QC-X-26', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-QC-X-26', 'BUILD_ELIGIBLE', 'NO' UNION ALL
  SELECT 'SOC-QC-X35', 'SOCKET', 'ARM_SOC' UNION ALL
  SELECT 'SOC-QC-X35', 'PLATFORM_TYPE', 'SOC_INTEGRATED' UNION ALL
  SELECT 'SOC-QC-X35', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  -- ASUS Mainboards
  SELECT 'MB-ASUS-X870E-HERO', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-ASUS-X870E-HERO', 'CHIPSET', 'X870E' UNION ALL
  SELECT 'MB-ASUS-X870E-HERO', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASUS-X870E-HERO', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASUS-X870E-HERO', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASUS-X870E-HERO', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASUS-X870E-HERO', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-ASUS-Z890-HERO', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-ASUS-Z890-HERO', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-ASUS-Z890-HERO', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASUS-Z890-HERO', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASUS-Z890-HERO', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASUS-Z890-HERO', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASUS-Z890-HERO', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-ASUS-Z890-TUF', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-ASUS-Z890-TUF', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-ASUS-Z890-TUF', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASUS-Z890-TUF', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASUS-Z890-TUF', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASUS-Z890-TUF', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASUS-Z890-TUF', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-ASUS-B850-TUF', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-ASUS-B850-TUF', 'CHIPSET', 'B850' UNION ALL
  SELECT 'MB-ASUS-B850-TUF', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASUS-B850-TUF', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASUS-B850-TUF', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASUS-B850-TUF', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASUS-B850-TUF', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-ASUS-Z890-PRIME', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-ASUS-Z890-PRIME', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-ASUS-Z890-PRIME', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASUS-Z890-PRIME', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASUS-Z890-PRIME', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASUS-Z890-PRIME', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASUS-Z890-PRIME', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  -- Gigabyte Mainboards
  SELECT 'MB-GB-X870E-MASTER', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-GB-X870E-MASTER', 'CHIPSET', 'X870E' UNION ALL
  SELECT 'MB-GB-X870E-MASTER', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-GB-X870E-MASTER', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-GB-X870E-MASTER', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-GB-X870E-MASTER', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-GB-X870E-MASTER', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-GB-X870E-AERO-X3D', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-GB-X870E-AERO-X3D', 'CHIPSET', 'X870E' UNION ALL
  SELECT 'MB-GB-X870E-AERO-X3D', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-GB-X870E-AERO-X3D', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-GB-X870E-AERO-X3D', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-GB-X870E-AERO-X3D', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-GB-X870E-AERO-X3D', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-GB-Z890-EAGLE', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-GB-Z890-EAGLE', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-GB-Z890-EAGLE', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-GB-Z890-EAGLE', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-GB-Z890-EAGLE', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-GB-Z890-EAGLE', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-GB-Z890-EAGLE', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-GB-Z890-UD', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-GB-Z890-UD', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-GB-Z890-UD', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-GB-Z890-UD', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-GB-Z890-UD', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-GB-Z890-UD', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-GB-Z890-UD', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-GB-B650M-ELITE', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-GB-B650M-ELITE', 'CHIPSET', 'B650' UNION ALL
  SELECT 'MB-GB-B650M-ELITE', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-GB-B650M-ELITE', 'FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'MB-GB-B650M-ELITE', 'FORM_FACTOR_TIER', '2' UNION ALL
  SELECT 'MB-GB-B650M-ELITE', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-GB-B650M-ELITE', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  -- MSI Mainboards
  SELECT 'MB-MSI-Z890-ACE', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-MSI-Z890-ACE', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-MSI-Z890-ACE', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-MSI-Z890-ACE', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-MSI-Z890-ACE', 'FORM_FACTOR_NOTE', 'E-ATX/ATX' UNION ALL
  SELECT 'MB-MSI-Z890-ACE', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-MSI-Z890-ACE', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-MSI-Z890-ACE', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-MSI-X870-TOMAHAWK', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-MSI-X870-TOMAHAWK', 'CHIPSET', 'X870' UNION ALL
  SELECT 'MB-MSI-X870-TOMAHAWK', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-MSI-X870-TOMAHAWK', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-MSI-X870-TOMAHAWK', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-MSI-X870-TOMAHAWK', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-MSI-X870-TOMAHAWK', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-MSI-B850-TOMAHAWK', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-MSI-B850-TOMAHAWK', 'CHIPSET', 'B850' UNION ALL
  SELECT 'MB-MSI-B850-TOMAHAWK', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-MSI-B850-TOMAHAWK', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-MSI-B850-TOMAHAWK', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-MSI-B850-TOMAHAWK', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-MSI-B850-TOMAHAWK', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-MSI-Z890-GAMING', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-MSI-Z890-GAMING', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-MSI-Z890-GAMING', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-MSI-Z890-GAMING', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-MSI-Z890-GAMING', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-MSI-Z890-GAMING', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-MSI-Z890-GAMING', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-MSI-B760M-PZ', 'SOCKET', 'LGA1700' UNION ALL
  SELECT 'MB-MSI-B760M-PZ', 'CHIPSET', 'B760' UNION ALL
  SELECT 'MB-MSI-B760M-PZ', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-MSI-B760M-PZ', 'FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'MB-MSI-B760M-PZ', 'FORM_FACTOR_TIER', '2' UNION ALL
  SELECT 'MB-MSI-B760M-PZ', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-MSI-B760M-PZ', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  -- ASRock Mainboards
  SELECT 'MB-ASR-X870E-TAICHI', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-ASR-X870E-TAICHI', 'CHIPSET', 'X870E' UNION ALL
  SELECT 'MB-ASR-X870E-TAICHI', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASR-X870E-TAICHI', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASR-X870E-TAICHI', 'FORM_FACTOR_NOTE', 'E-ATX/ATX' UNION ALL
  SELECT 'MB-ASR-X870E-TAICHI', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASR-X870E-TAICHI', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASR-X870E-TAICHI', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-ASR-Z890-TAICHI', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-ASR-Z890-TAICHI', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-ASR-Z890-TAICHI', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASR-Z890-TAICHI', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASR-Z890-TAICHI', 'FORM_FACTOR_NOTE', 'E-ATX/ATX' UNION ALL
  SELECT 'MB-ASR-Z890-TAICHI', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASR-Z890-TAICHI', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASR-Z890-TAICHI', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-ASR-Z890-PRORS', 'SOCKET', 'LGA1851' UNION ALL
  SELECT 'MB-ASR-Z890-PRORS', 'CHIPSET', 'Z890' UNION ALL
  SELECT 'MB-ASR-Z890-PRORS', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASR-Z890-PRORS', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASR-Z890-PRORS', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASR-Z890-PRORS', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASR-Z890-PRORS', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-ASR-B850-STEEL', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-ASR-B850-STEEL', 'CHIPSET', 'B850' UNION ALL
  SELECT 'MB-ASR-B850-STEEL', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASR-B850-STEEL', 'FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'MB-ASR-B850-STEEL', 'FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'MB-ASR-B850-STEEL', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASR-B850-STEEL', 'STORAGE_INTERFACE', 'SATA' UNION ALL

  SELECT 'MB-ASR-B850I-LIGHT', 'SOCKET', 'AM5' UNION ALL
  SELECT 'MB-ASR-B850I-LIGHT', 'CHIPSET', 'B850' UNION ALL
  SELECT 'MB-ASR-B850I-LIGHT', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'MB-ASR-B850I-LIGHT', 'FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'MB-ASR-B850I-LIGHT', 'FORM_FACTOR_TIER', '1' UNION ALL
  SELECT 'MB-ASR-B850I-LIGHT', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'MB-ASR-B850I-LIGHT', 'STORAGE_INTERFACE', 'SATA'
) s ON p.sku = s.sku
ON DUPLICATE KEY UPDATE spec_value = VALUES(spec_value);

SET FOREIGN_KEY_CHECKS = 1;
