-- =====================================================================
-- SEED BỔ SUNG SẢN PHẨM CHO 8 DANH MỤC CÒN LẠI (CẬP NHẬT 2026)
-- Tham khảo giá thị trường Việt Nam & thông số kỹ thuật chuẩn NSX (12/2026)
-- Tương thích MySQL 8.0+ / MariaDB 10.6+ / TiDB Cloud
-- Bao gồm 80 sản phẩm (10 sản phẩm/danh mục) cho:
--   1. RAM (DDR5 & DDR4)
--   2. VGA (RTX 40/50 Series & RX 7000/9000 Series)
--   3. SSD/HDD (NVMe PCIe Gen4/Gen5 & SATA III)
--   4. PSU (650W - 1000W ATX 3.0 / ATX 3.1)
--   5. Case (ITX, mATX, ATX, E-ATX với thông số dài VGA & chiều cao tản)
--   6. Tản nhiệt (Air & AIO Liquid 240/360 hỗ trợ AM5, LGA 1851, LGA 1700, AM4)
--   7. Màn hình (Loại trừ khỏi thuật toán bắt buộc của /build-pc)
--   8. Bàn phím/Chuột & Phụ kiện (Loại trừ khỏi thuật toán bắt buộc của /build-pc)
-- An toàn chạy lại nhiều lần nhờ ON DUPLICATE KEY UPDATE & kiểm tra NOT EXISTS.
-- =====================================================================
SET NAMES utf8mb4;
SET time_zone = '+07:00';
SET FOREIGN_KEY_CHECKS = 0;

-- 1. Đảm bảo đủ 8 danh mục tồn tại (giữ nguyên category_id nếu đã có)
INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'RAM (Bộ nhớ trong)', 'ram', 'RAM', 'RAM DDR4, DDR5 XMP/EXPO dung lượng từ 16GB đến 64GB', 'ram', 'assets/images/products/ram-ddr5.jpg', 3, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'RAM' OR slug = 'ram');

INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'VGA (Card màn hình)', 'vga', 'VGA', 'Card đồ họa NVIDIA GeForce RTX 40/50 & AMD Radeon RX', 'gpu', 'assets/images/products/vga-triple.jpg', 4, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'VGA' OR slug = 'vga');

INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'SSD/HDD (Ổ cứng)', 'ssd-hdd', 'STORAGE', 'Ổ cứng SSD NVMe PCIe Gen4/Gen5 & SATA III, HDD lưu trữ', 'storage', 'assets/images/products/ssd-nvme.jpg', 5, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'STORAGE' OR slug = 'ssd-hdd');

INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'PSU (Nguồn máy tính)', 'psu', 'PSU', 'Nguồn máy tính công suất thực chuẩn 80 Plus ATX 3.0 / 3.1', 'psu', 'assets/images/products/psu-modular.jpg', 6, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'PSU' OR slug = 'psu');

INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'Case (Vỏ máy tính)', 'case', 'CASE', 'Vỏ case Mini-ITX, mATX, ATX, E-ATX tản khí tốt & thoáng mát', 'case', 'assets/images/products/case-atx.jpg', 7, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'CASE' OR slug = 'case');

INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'Tản nhiệt', 'tan-nhiet', 'COOLER', 'Tản nhiệt khí tháp đôi & Tản nhiệt nước AIO 240/360mm', 'cooler', 'assets/images/products/cooler-aio-rgb.jpg', 8, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'COOLER' OR slug = 'tan-nhiet');

INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'Màn hình', 'man-hinh', 'MONITOR', 'Màn hình Gaming 180Hz-200Hz & đồ họa IPS chuẩn màu', 'monitor', 'assets/images/products/monitor-gaming.jpg', 9, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'MONITOR' OR slug = 'man-hinh');

INSERT INTO categories (name, slug, code, description, icon_key, image_url, sort_order, is_active)
SELECT 'Bàn phím/Chuột & Phụ kiện', 'ban-phim-chuot-phu-kien', 'ACCESSORY', 'Bàn phím cơ, chuột gaming, tai nghe & phụ kiện chính hãng', 'keyboard', 'assets/images/products/keyboard-mech.jpg', 10, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM categories WHERE code = 'ACCESSORY' OR slug = 'ban-phim-chuot-phu-kien');

SET @cat_ram     := (SELECT category_id FROM categories WHERE code = 'RAM' ORDER BY category_id ASC LIMIT 1);
SET @cat_vga     := (SELECT category_id FROM categories WHERE code = 'VGA' ORDER BY category_id ASC LIMIT 1);
SET @cat_storage := (SELECT category_id FROM categories WHERE code = 'STORAGE' ORDER BY category_id ASC LIMIT 1);
SET @cat_psu     := (SELECT category_id FROM categories WHERE code = 'PSU' ORDER BY category_id ASC LIMIT 1);
SET @cat_case    := (SELECT category_id FROM categories WHERE code = 'CASE' ORDER BY category_id ASC LIMIT 1);
SET @cat_cooler  := (SELECT category_id FROM categories WHERE code = 'COOLER' ORDER BY category_id ASC LIMIT 1);
SET @cat_monitor := (SELECT category_id FROM categories WHERE code = 'MONITOR' ORDER BY category_id ASC LIMIT 1);
SET @cat_acc     := (SELECT category_id FROM categories WHERE code = 'ACCESSORY' ORDER BY category_id ASC LIMIT 1);

-- =====================================================================
-- 2. NHÓM 1: RAM (10 SẢN PHẨM — DDR5 & DDR4)
-- =====================================================================
INSERT INTO products (category_id, sku, name, slug, brand, origin, warranty_months, price, sale_price, stock, sold_count, short_description, description, is_featured, is_new, status) VALUES
(@cat_ram, 'RAM-KIN-FB5-16G56', 'Kingston Fury Beast DDR5 16GB (1x16GB) 5600MT/s', 'kingston-fury-beast-ddr5-16gb-5600', 'Kingston', 'Đài Loan', 36, 1590000, NULL, 25, 18,
 'DDR5 16GB (1x16GB), Bus 5600MT/s, hỗ trợ Intel XMP 3.0 & AMD EXPO',
 'Thanh RAM Kingston Fury Beast DDR5 16GB bus 5600MT/s thiết kế tản nhiệt nhôm gọn gàng, tương thích tối ưu cho các hệ thống AM5 và LGA 1851 phổ thông.', 0, 1, 'active'),
(@cat_ram, 'RAM-PAT-VE5-16G60', 'Patriot Viper Venom DDR5 16GB (1x16GB) 6000MT/s', 'patriot-viper-venom-ddr5-16gb-6000', 'Patriot', 'Đài Loan', 36, 1690000, NULL, 20, 14,
 'DDR5 16GB (1x16GB), Bus 6000MT/s, hỗ trợ XMP 3.0 & AMD EXPO',
 'RAM Patriot Viper Venom DDR5 tốc độ cao 6000MT/s với tản nhiệt nhôm dày giúp giữ hiệu năng ổn định khi chơi game và làm việc.', 0, 1, 'active'),
(@cat_ram, 'RAM-ADA-LAN-32G60', 'ADATA XPG Lancer Blade DDR5 32GB (2x16GB) 6000MT/s', 'adata-xpg-lancer-blade-ddr5-32gb-6000', 'ADATA', 'Đài Loan', 36, 2990000, 2790000, 22, 26,
 'DDR5 32GB (2x16GB), Bus 6000MT/s CL30, tản thấp gọn gàng, XMP 3.0 / EXPO',
 'Kit RAM ADATA XPG Lancer Blade DDR5 32GB (2x16GB) xung 6000MT/s độ trễ thấp CL30, chiều cao thấp dễ lắp cùng tản nhiệt khí tháp đôi.', 1, 1, 'active'),
(@cat_ram, 'RAM-KIN-FB5-32G60', 'Kingston Fury Beast RGB DDR5 32GB (2x16GB) 6000MT/s', 'kingston-fury-beast-rgb-ddr5-32gb-6000', 'Kingston', 'Đài Loan', 36, 3390000, NULL, 20, 24,
 'DDR5 32GB (2x16GB), Bus 6000MT/s CL30, LED RGB đồng bộ, XMP 3.0 / EXPO',
 'Kit RAM Kingston Fury Beast RGB DDR5 32GB dung lượng chuẩn mực cho gaming và đồ họa, hỗ trợ ép xung tự động Intel XMP 3.0 & AMD EXPO.', 1, 0, 'active'),
(@cat_ram, 'RAM-COR-VRGB5-32G60', 'Corsair Vengeance RGB DDR5 32GB (2x16GB) 6000MT/s', 'corsair-vengeance-rgb-ddr5-32gb-6000', 'Corsair', 'Đài Loan', 36, 3590000, 3390000, 18, 29,
 'DDR5 32GB (2x16GB), Bus 6000MT/s, LED iCUE RGB 10 vùng, XMP 3.0 / EXPO',
 'Corsair Vengeance RGB DDR5 32GB 6000MT/s mang lại băng thông vượt trội cùng hệ thống đèn RGB 10 vùng đồng bộ qua phần mềm Corsair iCUE.', 1, 1, 'active'),
(@cat_ram, 'RAM-GSK-TZ5N-32G60', 'G.Skill Trident Z5 Neo RGB DDR5 32GB (2x16GB) 6000MT/s CL30', 'gskill-trident-z5-neo-rgb-ddr5-32gb-6000', 'G.Skill', 'Đài Loan', 36, 3890000, NULL, 16, 21,
 'DDR5 32GB (2x16GB), Bus 6000MT/s CL30, tối ưu AMD EXPO & Intel XMP 3.0',
 'G.Skill Trident Z5 Neo RGB 32GB 6000MT/s CL30 được tinh chỉnh riêng cho nền tảng AMD Ryzen AM5 và Intel Core Ultra LGA 1851 hiệu năng cao.', 1, 1, 'active'),
(@cat_ram, 'RAM-COR-V5-64G60', 'Corsair Vengeance DDR5 64GB (2x32GB) 6000MT/s', 'corsair-vengeance-ddr5-64gb-6000', 'Corsair', 'Đài Loan', 36, 6490000, NULL, 10, 8,
 'DDR5 64GB (2x32GB), Bus 6000MT/s, tối ưu dựng phim, AI & máy trạm',
 'Kit RAM Corsair Vengeance DDR5 64GB (2x32GB) đáp ứng tác vụ render 4K, chạy máy ảo và mô hình AI nội bộ ổn định lâu dài.', 0, 1, 'active'),
(@cat_ram, 'RAM-GSK-TZ5R-64G64', 'G.Skill Trident Z5 RGB DDR5 64GB (2x32GB) 6400MT/s CL32', 'gskill-trident-z5-rgb-ddr5-64gb-6400', 'G.Skill', 'Đài Loan', 36, 7290000, NULL, 8, 6,
 'DDR5 64GB (2x32GB), Bus 6400MT/s CL32, XMP 3.0 cao cấp',
 'Bộ nhớ flagship G.Skill Trident Z5 RGB 64GB 6400MT/s kết hợp thiết kế hai tông màu nhôm phay xước sang trọng và độ ổn định cao.', 1, 1, 'active'),
(@cat_ram, 'RAM-KIN-FB4-16G32', 'Kingston Fury Beast DDR4 16GB (2x8GB) 3200MT/s', 'kingston-fury-beast-ddr4-16gb-3200', 'Kingston', 'Đài Loan', 36, 1090000, NULL, 30, 32,
 'DDR4 16GB (2x8GB), Bus 3200MT/s CL16, hỗ trợ Intel XMP 2.0',
 'Kit RAM DDR4 phổ biến dành cho hệ thống nâng cấp hoặc build PC tiết kiệm sử dụng mainboard hỗ trợ DDR4.', 0, 0, 'active'),
(@cat_ram, 'RAM-COR-LPX4-32G32', 'Corsair Vengeance LPX DDR4 32GB (2x16GB) 3200MT/s', 'corsair-vengeance-lpx-ddr4-32gb-3200', 'Corsair', 'Đài Loan', 36, 1950000, NULL, 20, 15,
 'DDR4 32GB (2x16GB), Bus 3200MT/s, tản nhiệt nhôm Low-Profile',
 'RAM Corsair Vengeance LPX DDR4 32GB nổi tiếng với chiều cao thấp dễ lắp đặt mọi loại tản nhiệt khí trên cấu hình DDR4.', 0, 0, 'active'),

-- =====================================================================
-- 3. NHÓM 2: VGA (10 SẢN PHẨM — RTX 4060 ĐẾN RTX 5080 & RX 7800 XT / 9070 XT)
-- =====================================================================
(@cat_vga, 'VGA-MSI-V2X-4060', 'MSI GeForce RTX 4060 Ventus 2X Black OC 8GB', 'msi-rtx-4060-ventus-2x-black-oc-8gb', 'MSI', 'Trung Quốc', 36, 7690000, 7490000, 20, 31,
 '8GB GDDR6, dài 199mm, nguồn khuyến nghị 550W, 1x 8-pin PCIe',
 'Card màn hình MSI RTX 4060 Ventus 2X nhỏ gọn dài chỉ 199mm, kiến trúc Ada Lovelace hỗ trợ DLSS 3 tiết kiệm điện cho PC gaming Full HD.', 1, 0, 'active'),
(@cat_vga, 'VGA-ASU-DUAL-4060', 'ASUS Dual GeForce RTX 4060 OC 8GB GDDR6', 'asus-dual-rtx-4060-oc-8gb', 'ASUS', 'Trung Quốc', 36, 7990000, NULL, 18, 28,
 '8GB GDDR6, dài 227mm, nguồn khuyến nghị 550W, 2 quạt Axial-tech',
 'ASUS Dual RTX 4060 OC sử dụng thiết kế 2 quạt Axial-tech tản nhiệt êm ái, chiều dài 227mm lắp gọn gàng vào cả vỏ case Mini-ITX và mATX.', 1, 0, 'active'),
(@cat_vga, 'VGA-GB-WF3-5060', 'Gigabyte GeForce RTX 5060 Windforce OC 8GB GDDR7', 'gigabyte-rtx-5060-windforce-oc-8gb', 'Gigabyte', 'Trung Quốc', 36, 9290000, NULL, 16, 19,
 '8GB GDDR7, PCIe 5.0, dài 199mm, nguồn khuyến nghị 550W, DLSS 4',
 'Card đồ họa thế hệ mới Gigabyte RTX 5060 Windforce OC sử dụng bộ nhớ GDDR7 tốc độ cao, kiến trúc Blackwell hỗ trợ DLSS 4 Multi Frame Generation.', 1, 1, 'active'),
(@cat_vga, 'VGA-ASU-DUAL-4060TI', 'ASUS Dual GeForce RTX 4060 Ti OC 8GB GDDR6', 'asus-dual-rtx-4060-ti-oc-8gb', 'ASUS', 'Trung Quốc', 36, 11290000, NULL, 14, 16,
 '8GB GDDR6, dài 227mm, nguồn khuyến nghị 650W, 1x 8-pin PCIe',
 'ASUS Dual RTX 4060 Ti OC đáp ứng mượt mà game eSports FPS cao và các tựa game AAA ở độ phân giải 1080p - 1440p.', 0, 0, 'active'),
(@cat_vga, 'VGA-SAP-PULSE-7800XT', 'Sapphire Pulse AMD Radeon RX 7800 XT 16GB GDDR6', 'sapphire-pulse-rx-7800-xt-16gb', 'Sapphire', 'Trung Quốc', 36, 13490000, 12990000, 10, 12,
 '16GB GDDR6 256-bit, dài 280mm, nguồn khuyến nghị 700W, 2x 8-pin',
 'Sapphire Pulse RX 7800 XT sở hữu 16GB VRAM rộng rãi cho game 2K thiết lập Ultra và xử lý đồ họa 3D nặng.', 0, 0, 'active'),
(@cat_vga, 'VGA-GB-WF3-4070S', 'Gigabyte GeForce RTX 4070 SUPER Windforce OC 12GB', 'gigabyte-rtx-4070-super-windforce-oc-12gb', 'Gigabyte', 'Trung Quốc', 36, 16490000, NULL, 12, 22,
 '12GB GDDR6X, dài 261mm, nguồn khuyến nghị 700W, đầu nguồn 12V-2x6',
 'Gigabyte RTX 4070 SUPER Windforce OC trang bị hệ thống 3 quạt làm mát mạnh mẽ trong chiều dài gọn 261mm, chiến mượt game 2K & dựng phim.', 1, 0, 'active'),
(@cat_vga, 'VGA-ASU-PRIME-5070', 'ASUS Prime GeForce RTX 5070 OC 12GB GDDR7', 'asus-prime-rtx-5070-oc-12gb', 'ASUS', 'Trung Quốc', 36, 17990000, NULL, 12, 17,
 '12GB GDDR7, PCIe 5.0, dài 304mm, nguồn khuyến nghị 750W, 12V-2x6',
 'ASUS Prime RTX 5070 OC chuẩn thiết kế SFF-Ready dài 304mm, 3 quạt Axial-tech, sức mạnh DLSS 4 vượt trội ở độ phân giải 1440p.', 1, 1, 'active'),
(@cat_vga, 'VGA-ASR-SL-9070XT', 'ASRock Steel Legend AMD Radeon RX 9070 XT 16GB', 'asrock-steel-legend-rx-9070-xt-16gb', 'ASRock', 'Trung Quốc', 36, 19490000, NULL, 10, 11,
 '16GB GDDR6, PCIe 5.0, dài 298mm, nguồn khuyến nghị 800W, 2x 8-pin',
 'ASRock Steel Legend RX 9070 XT kiến trúc RDNA 4 đột phá hiệu năng Ray Tracing và FSR 4, trang bị 16GB VRAM cùng 3 quạt trắng bạc bắt mắt.', 1, 1, 'active'),
(@cat_vga, 'VGA-MSI-GAM-5070TI', 'MSI GeForce RTX 5070 Ti Gaming Trio OC 16GB GDDR7', 'msi-rtx-5070-ti-gaming-trio-oc-16gb', 'MSI', 'Trung Quốc', 36, 24990000, NULL, 8, 9,
 '16GB GDDR7, PCIe 5.0, dài 338mm, nguồn khuyến nghị 750W, 12V-2x6',
 'MSI RTX 5070 Ti Gaming Trio OC tản nhiệt TRI FROZR 4 siêu mát, bộ nhớ 16GB GDDR7 lý tưởng cho gaming 4K, AI & sáng tạo nội dung chuyên sâu.', 1, 1, 'active'),
(@cat_vga, 'VGA-GB-GAM-5080', 'Gigabyte GeForce RTX 5080 Gaming OC 16GB GDDR7', 'gigabyte-rtx-5080-gaming-oc-16gb', 'Gigabyte', 'Trung Quốc', 36, 34990000, NULL, 6, 5,
 '16GB GDDR7, PCIe 5.0, dài 340mm, nguồn khuyến nghị 850W, 12V-2x6',
 'Siêu phẩm Gigabyte RTX 5080 Gaming OC 16GB GDDR7 với buồng hơi tản nhiệt lớn, chuyên trị 4K Max Setting và tăng tốc AI Tensor thế hệ mới.', 1, 1, 'active'),

-- =====================================================================
-- 4. NHÓM 3: SSD/HDD (10 SẢN PHẨM — NVME PCIe GEN4/GEN5 & SATA III)
-- =====================================================================
(@cat_storage, 'SSD-KIN-NV3-1TB', 'Kingston NV3 1TB M.2 2280 NVMe PCIe Gen4', 'kingston-nv3-1tb-nvme-gen4', 'Kingston', 'Đài Loan', 36, 1690000, 1590000, 35, 42,
 '1TB, M.2 2280, NVMe PCIe Gen 4x4, đọc tối đa 6000 MB/s',
 'Ổ cứng SSD Kingston NV3 1TB chuẩn PCIe 4.0 tốc độ cao lên tới 6000 MB/s, giải pháp lưu trữ tối ưu chi phí cho PC hiện đại.', 1, 1, 'active'),
(@cat_storage, 'SSD-WD-SN580-1TB', 'WD Blue SN580 1TB M.2 2280 NVMe PCIe Gen4', 'wd-blue-sn580-1tb-nvme-gen4', 'Western Digital', 'Malaysia', 60, 1790000, NULL, 30, 27,
 '1TB, M.2 2280, NVMe PCIe Gen 4x4, đọc 4150 MB/s, bảo hành 5 năm',
 'WD Blue SN580 1TB bền bỉ với công nghệ nCache 4.0 giúp khởi động Windows, mở ứng dụng và chép dữ liệu lớn cực nhanh.', 0, 0, 'active'),
(@cat_storage, 'SSD-KIN-KC3000-1TB', 'Kingston KC3000 1TB M.2 2280 NVMe PCIe Gen4', 'kingston-kc3000-1tb-nvme-gen4', 'Kingston', 'Đài Loan', 60, 2390000, NULL, 25, 34,
 '1TB, M.2 2280, NVMe PCIe Gen 4x4 DRAM Cache, đọc/ghi 7000/6000 MB/s',
 'Kingston KC3000 1TB trang bị DRAM Cache độc lập và bộ điều khiển Phison E18 đạt tốc độ 7000 MB/s ổn định cho game thủ & designer.', 1, 0, 'active'),
(@cat_storage, 'SSD-SAM-990PRO-1TB', 'Samsung 990 PRO 1TB M.2 2280 NVMe PCIe Gen4', 'samsung-990-pro-1tb-nvme-gen4', 'Samsung', 'Hàn Quốc', 60, 2890000, NULL, 22, 30,
 '1TB, M.2 2280, NVMe PCIe Gen 4x4, đọc 7450 MB/s, ghi 6900 MB/s',
 'Samsung 990 PRO 1TB là chuẩn mực SSD NVMe Gen4 cao cấp với IOPS cực cao, tối ưu tốc độ tải game DirectStorage và dựng video 4K.', 1, 0, 'active'),
(@cat_storage, 'SSD-WD-SN850X-2TB', 'WD Black SN850X 2TB M.2 2280 NVMe PCIe Gen4', 'wd-black-sn850x-2tb-nvme-gen4', 'Western Digital', 'Malaysia', 60, 4690000, 4490000, 15, 14,
 '2TB, M.2 2280, NVMe PCIe Gen 4x4, đọc 7300 MB/s, Game Mode 2.0',
 'WD Black SN850X 2TB mang lại không gian lưu trữ rộng lớn cùng hiệu suất cao nhất phân khúc PCIe Gen4.', 1, 1, 'active'),
(@cat_storage, 'SSD-SAM-990PRO-2TB', 'Samsung 990 PRO 2TB M.2 2280 NVMe PCIe Gen4', 'samsung-990-pro-2tb-nvme-gen4', 'Samsung', 'Hàn Quốc', 60, 5190000, NULL, 14, 16,
 '2TB, M.2 2280, NVMe PCIe Gen 4x4, đọc 7450 MB/s, độ bền 1200 TBW',
 'Samsung 990 PRO 2TB đáp ứng các hệ thống workstation và PC gaming cao cấp đòi hỏi dung lượng lớn và hiệu năng bền vững.', 1, 0, 'active'),
(@cat_storage, 'SSD-CRU-T705-2TB', 'Crucial T705 2TB M.2 2280 NVMe PCIe Gen5', 'crucial-t705-2tb-nvme-gen5', 'Crucial', 'Mexico', 60, 7890000, NULL, 8, 5,
 '2TB, M.2 2280, NVMe PCIe Gen 5x4 siêu tốc, đọc tới 14500 MB/s',
 'Crucial T705 2TB khai thác băng thông PCIe Gen 5 trên bo mạch chủ X870E / Z890 với tốc độ đọc lên đến 14.500 MB/s.', 0, 1, 'active'),
(@cat_storage, 'SSD-SAM-870EVO-1TB', 'Samsung 870 EVO 1TB 2.5 inch SATA III', 'samsung-870-evo-1tb-sata-iii', 'Samsung', 'Hàn Quốc', 60, 2190000, NULL, 18, 12,
 '1TB, 2.5 inch SATA III 6Gb/s, đọc 560 MB/s, bền bỉ hàng đầu',
 'SSD SATA 2.5 inch Samsung 870 EVO 1TB dùng để mở rộng lưu trữ tốc độ ổn định qua cổng SATA trên mọi bo mạch chủ.', 0, 0, 'active'),
(@cat_storage, 'HDD-SEA-BARR-2TB', 'Seagate BarraCuda 2TB 3.5 inch SATA III 7200rpm', 'seagate-barracuda-2tb-35-sata', 'Seagate', 'Thái Lan', 24, 1650000, NULL, 20, 15,
 'HDD 2TB, 3.5 inch SATA III, 7200rpm, bộ nhớ đệm 256MB Cache',
 'Ổ cứng cơ Seagate BarraCuda 2TB tốc độ quay 7200rpm thích hợp lưu trữ dữ liệu dự án, phim ảnh và thư viện game.', 0, 0, 'active'),
(@cat_storage, 'HDD-WD-BLUE-4TB', 'WD Blue 4TB 3.5 inch SATA III 5400rpm', 'wd-blue-4tb-35-sata', 'Western Digital', 'Thái Lan', 24, 2690000, NULL, 12, 7,
 'HDD 4TB, 3.5 inch SATA III, lưu trữ dung lượng lớn tiết kiệm điện',
 'WD Blue 4TB chuẩn 3.5 inch SATA III cung cấp kho lưu trữ an toàn dung lượng lớn cho máy tính để bàn và làm việc.', 0, 0, 'active'),

-- =====================================================================
-- 5. NHÓM 4: PSU (10 SẢN PHẨM — 650W ĐẾN 1000W ATX 3.0 / ATX 3.1)
-- =====================================================================
(@cat_psu, 'PSU-CM-MWE650-V3', 'Cooler Master MWE Bronze 650 V3 650W ATX 3.1', 'cooler-master-mwe-bronze-650-v3-atx31', 'Cooler Master', 'Trung Quốc', 60, 1450000, NULL, 25, 29,
 '650W thực, chuẩn 80 Plus Bronze, hỗ trợ ATX 3.1, bảo hành 5 năm',
 'Nguồn Cooler Master MWE Bronze 650 V3 đạt chuẩn ATX 3.1 chịu xung tải cao tốt, phù hợp cấu hình tầm trung dùng RTX 4060 / 5060.', 1, 1, 'active'),
(@cat_psu, 'PSU-COR-CX650', 'Corsair CX650 650W 80 Plus Bronze', 'corsair-cx650-650w-bronze', 'Corsair', 'Trung Quốc', 60, 1490000, NULL, 25, 24,
 '650W thực, chuẩn 80 Plus Bronze, quạt 120mm êm ái, dây đen gọn',
 'Corsair CX650 650W nổi tiếng với điện áp single rail +12V ổn định và độ ồn thấp, thích hợp cho PC văn phòng và gaming phổ thông.', 0, 0, 'active'),
(@cat_psu, 'PSU-DC-PL650D', 'DeepCool PL650D 650W 80 Plus Bronze ATX 3.0', 'deepcool-pl650d-650w-atx30', 'DeepCool', 'Trung Quốc', 60, 1590000, NULL, 20, 18,
 '650W thực, 80 Plus Bronze, ATX 3.0 tích hợp sẵn cáp 12V-2x6 PCIe 5.0',
 'DeepCool PL650D nâng tầm phân khúc 650W với chứng nhận ATX 3.0 cùng dây nguồn 16-pin hỗ trợ card đồ họa thế hệ mới.', 0, 1, 'active'),
(@cat_psu, 'PSU-MSI-A750GL', 'MSI MAG A750GL PCIE5 750W 80 Plus Gold Full Modular ATX 3.0', 'msi-mag-a750gl-pcie5-750w-gold', 'MSI', 'Trung Quốc', 84, 2590000, 2450000, 22, 33,
 '750W thực, 80 Plus Gold, Full Modular, ATX 3.0 đầu cắm 12V-2x6 hai màu',
 'MSI MAG A750GL PCIE5 750W chuẩn 80 Plus Gold dây rời toàn bộ, đầu cắm PCIe 5.0 màu vàng giúp kiểm tra cắm chặt an toàn tuyệt đối.', 1, 1, 'active'),
(@cat_psu, 'PSU-SEA-CGX750', 'Seasonic CORE GX-750 750W 80 Plus Gold ATX 3.1', 'seasonic-core-gx-750-atx31', 'Seasonic', 'Đài Loan', 84, 2990000, NULL, 16, 14,
 '750W thực, 80 Plus Gold, Full Modular, chuẩn ATX 3.1 / PCIe 5.1',
 'Seasonic CORE GX-750 ATX 3.1 sử dụng tụ Nhật bền bỉ cùng thiết kế OptiSink tản nhiệt tối ưu cho hệ thống gaming 2K.', 0, 1, 'active'),
(@cat_psu, 'PSU-MSI-A850GL', 'MSI MAG A850GL PCIE5 850W 80 Plus Gold Full Modular ATX 3.0', 'msi-mag-a850gl-pcie5-850w-gold', 'MSI', 'Trung Quốc', 84, 3190000, NULL, 20, 25,
 '850W thực, 80 Plus Gold, Full Modular, ATX 3.0 cáp 12V-2x6 600W',
 'MSI MAG A850GL PCIE5 850W dư sức gánh cấu hình CPU Core Ultra 7/9 hoặc Ryzen 9 kết hợp VGA RTX 5070 Ti / RTX 5080.', 1, 1, 'active'),
(@cat_psu, 'PSU-COR-RM850E-31', 'Corsair RM850e 850W 80 Plus Gold ATX 3.1 (PCIe 5.1)', 'corsair-rm850e-850w-gold-atx31', 'Corsair', 'Đài Loan', 84, 3490000, NULL, 18, 22,
 '850W thực, 80 Plus Gold, Full Modular, ATX 3.1 chuẩn PCIe 5.1 12V-2x6',
 'Corsair RM850e phiên bản ATX 3.1 kích thước gọn 140mm, quạt Zero RPM yên tĩnh và tương thích hoàn hảo với RTX 50 Series.', 1, 1, 'active'),
(@cat_psu, 'PSU-CM-GX850-31', 'Cooler Master GX III Gold 850W ATX 3.1 Full Modular', 'cooler-master-gx-iii-850w-gold-atx31', 'Cooler Master', 'Trung Quốc', 120, 3390000, NULL, 14, 10,
 '850W thực, 80 Plus Gold, Full Modular, ATX 3.1 cáp gập góc 90 độ',
 'Cooler Master GX III Gold 850W trang bị đầu cắm 12V-2x6 gập góc 90 độ giúp đi dây đẹp và tránh gập gãy cáp VGA.', 0, 1, 'active'),
(@cat_psu, 'PSU-COR-RM1000E-31', 'Corsair RM1000e 1000W 80 Plus Gold ATX 3.1', 'corsair-rm1000e-1000w-gold-atx31', 'Corsair', 'Đài Loan', 84, 4590000, NULL, 12, 9,
 '1000W thực, 80 Plus Gold, Full Modular, ATX 3.1 đầu 12V-2x6 600W',
 'Corsair RM1000e 1000W dành cho cấu hình hi-end RTX 5080, Ryzen 9 9950X3D hoặc Core Ultra 9 285K chạy tải nặng liên tục.', 1, 1, 'active'),
(@cat_psu, 'PSU-SEA-VGX1000', 'Seasonic VERTEX GX-1000 1000W 80 Plus Gold ATX 3.1', 'seasonic-vertex-gx-1000-atx31', 'Seasonic', 'Đài Loan', 120, 5490000, NULL, 8, 6,
 '1000W thực, 80 Plus Gold, Full Modular, ATX 3.1, bảo hành 10 năm',
 'Bộ nguồn cao cấp Seasonic VERTEX GX-1000 với linh kiện chuẩn công nghiệp Nhật Bản, bảo hành chính hãng lên tới 10 năm.', 0, 1, 'active'),

-- =====================================================================
-- 6. NHÓM 5: CASE (10 SẢN PHẨM — MINI-ITX, MATX, ATX, E-ATX)
-- =====================================================================
(@cat_case, 'CASE-MON-AIR100L', 'Montech Air 100 Lite Black (mATX)', 'montech-air-100-lite-black-matx', 'Montech', 'Trung Quốc', 12, 1090000, NULL, 22, 24,
 'Hỗ trợ mATX / Mini-ITX, GPU tối đa 330mm, tản khí 161mm, két nước 240mm',
 'Vỏ case Montech Air 100 Lite mặt trước lưới thoáng khí, cửa kính cường lực mở bản lề tiện lợi cho mainboard mATX gọn gàng.', 0, 0, 'active'),
(@cat_case, 'CASE-ASU-AP201-TG', 'ASUS Prime AP201 Tempered Glass Black (mATX)', 'asus-prime-ap201-tg-black-matx', 'ASUS', 'Trung Quốc', 24, 2090000, NULL, 15, 19,
 'Hỗ trợ mATX / Mini-ITX, GPU dài 338mm, tản khí 170mm, hỗ trợ AIO 360mm',
 'ASUS Prime AP201 nhỏ gọn 33 lít nhưng vẫn lắp vừa tản nhiệt nước AIO 360mm và card đồ họa dài tới 338mm.', 1, 1, 'active'),
(@cat_case, 'CASE-CM-NR200P', 'Cooler Master MasterBox NR200P Black (Mini-ITX)', 'cooler-master-nr200p-black-itx', 'Cooler Master', 'Trung Quốc', 24, 2290000, NULL, 10, 11,
 'Chuyên Mini-ITX, hỗ trợ VGA dài 330mm, tản khí 155mm, radiator 280mm',
 'Cooler Master NR200P là vỏ case SFF Mini-ITX huyền thoại hỗ trợ mainboard Mini-ITX như ASRock B850I Lightning WiFi và card 3 slot.', 0, 0, 'active'),
(@cat_case, 'CASE-MON-AIR903MAX', 'Montech Air 903 Max Black ARGB (E-ATX/ATX)', 'montech-air-903-max-black-atx', 'Montech', 'Trung Quốc', 12, 1690000, NULL, 20, 31,
 'Hỗ trợ E-ATX / ATX / mATX / ITX, sẵn 4 quạt 140mm, VGA 400mm, AIO 360mm',
 'Montech Air 903 Max nổi bật trong tầm giá với 4 quạt 140mm đi kèm (3 ARGB), không gian cực rộng chứa vừa RTX 5080 và tản khí 180mm.', 1, 1, 'active'),
(@cat_case, 'CASE-COR-4000D-AIR', 'Corsair 4000D Airflow Tempered Glass Black', 'corsair-4000d-airflow-black', 'Corsair', 'Đài Loan', 24, 2290000, NULL, 18, 28,
 'Hỗ trợ ATX / mATX / ITX, GPU tối đa 360mm, tản khí 170mm, radiator 360mm',
 'Corsair 4000D Airflow thiết kế tối giản sang trọng, mặt trước đột lỗ tối ưu luồng gió và khoang đi dây rộng 25mm.', 1, 0, 'active'),
(@cat_case, 'CASE-NZXT-H5-FLOW', 'NZXT H5 Flow Matte Black (ATX)', 'nzxt-h5-flow-matte-black', 'NZXT', 'Trung Quốc', 24, 2390000, NULL, 16, 20,
 'Hỗ trợ ATX / mATX / ITX, GPU tối đa 365mm, tản khí 165mm, quạt thổi VGA riêng',
 'NZXT H5 Flow thiết kế hiện đại kèm quạt đặt nghiêng dưới đáy thổi trực tiếp luồng gió mát vào card đồ họa.', 1, 0, 'active'),
(@cat_case, 'CASE-LL-LC216-BK', 'Lian Li Lancool 216 RX Black ARGB (E-ATX/ATX)', 'lian-li-lancool-216-rx-black', 'Lian Li', 'Đài Loan', 24, 2690000, NULL, 15, 22,
 'Hỗ trợ E-ATX / ATX / mATX / ITX, GPU 392mm, tản khí 180mm, AIO 360mm',
 'Lian Li Lancool 216 tích hợp sẵn 2 quạt trước 160mm ARGB và 1 quạt sau 140mm, hiệu năng làm mát thuộc top đầu phân khúc.', 1, 1, 'active'),
(@cat_case, 'CASE-NZXT-H7-FLOW', 'NZXT H7 Flow Matte Black (E-ATX/ATX)', 'nzxt-h7-flow-matte-black', 'NZXT', 'Trung Quốc', 24, 3290000, NULL, 12, 13,
 'Hỗ trợ E-ATX / ATX / mATX / ITX, GPU 400mm, tản khí 185mm, AIO 360mm nóc & trước',
 'NZXT H7 Flow Mid-Tower cao cấp rộng rãi cho mainboard kích thước lớn và hệ thống tản nhiệt nước AIO 360mm kép.', 0, 1, 'active'),
(@cat_case, 'CASE-COR-5000D-AIR', 'Corsair 5000D Airflow Black (ATX/E-ATX)', 'corsair-5000d-airflow-black', 'Corsair', 'Đài Loan', 24, 3690000, NULL, 10, 9,
 'Hỗ trợ E-ATX / ATX / mATX / ITX, GPU 400mm, tản khí 170mm, hỗ trợ 10 quạt',
 'Corsair 5000D Airflow đáp ứng lắp đặt phần cứng cao cấp, gắn tản nhiệt 360mm cả mặt trước, mặt trên và mặt hông.', 0, 0, 'active'),
(@cat_case, 'CASE-NZXT-H9-FLOW', 'NZXT H9 Flow Dual-Chamber Black (ATX)', 'nzxt-h9-flow-black', 'NZXT', 'Trung Quốc', 24, 4190000, NULL, 8, 12,
 'Vỏ case bể cá 2 khoang, kính cường lực không viền, GPU 435mm, AIO 360mm',
 'NZXT H9 Flow thiết kế hai khoang rộng rãi trưng bày toàn bộ hệ thống linh kiện RGB cùng khả năng lắp tản 360mm mượt mà.', 1, 1, 'active'),

-- =====================================================================
-- 7. NHÓM 6: TẢN NHIỆT (10 SẢN PHẨM — TẢN KHÍ & TẢN NƯỚC AIO 240/360)
-- =====================================================================
(@cat_cooler, 'CLR-TR-AX120RSE', 'Thermalright Assassin X 120 Refined SE', 'thermalright-assassin-x-120-refined-se', 'Thermalright', 'Trung Quốc', 12, 490000, NULL, 35, 40,
 'Tản khí 4 ống đồng, cao 148mm, tải TDP 225W, hỗ trợ AM5 / LGA 1851 / LGA 1700',
 'Tản nhiệt khí Thermalright Assassin X 120 Refined SE chiều cao 148mm vừa hầu hết vỏ case, tản mát cho Ryzen 7 7700 / 9700X và Core Ultra 5.', 1, 0, 'active'),
(@cat_cooler, 'CLR-DC-AK400', 'DeepCool AK400 Zero Dark', 'deepcool-ak400-zero-dark', 'DeepCool', 'Trung Quốc', 36, 690000, NULL, 30, 27,
 'Tản khí 4 ống đồng đen nhám, cao 155mm, TDP 220W, AM5 / LGA 1851 / LGA 1700',
 'DeepCool AK400 Zero Dark phủ đen toàn bộ tinh tế, quạt 120mm FDB êm ái với khả năng lắp đặt không cấn RAM.', 0, 0, 'active'),
(@cat_cooler, 'CLR-TR-PA120SE', 'Thermalright Peerless Assassin 120 SE', 'thermalright-peerless-assassin-120-se', 'Thermalright', 'Trung Quốc', 12, 950000, NULL, 25, 38,
 'Tản khí tháp đôi 6 ống đồng, cao 155mm, tải TDP 260W, AM5 / LGA 1851 / LGA 1700',
 'Thermalright Peerless Assassin 120 SE tản nhiệt khí tháp đôi 2 quạt cực kỳ hiệu quả, gánh tốt Ryzen 9 và Core Ultra 7.', 1, 0, 'active'),
(@cat_cooler, 'CLR-DC-AK620', 'DeepCool AK620 Dual Tower', 'deepcool-ak620-dual-tower', 'DeepCool', 'Trung Quốc', 36, 1490000, NULL, 20, 19,
 'Tản khí tháp đôi 6 ống đồng, cao 160mm, tải TDP 260W, AM5 / LGA 1851 / LGA 1700',
 'DeepCool AK620 kết hợp hiệu suất làm mát tháp đôi mạnh mẽ với độ ồn thấp và mặt top nắp che ma trận cao cấp.', 1, 0, 'active'),
(@cat_cooler, 'CLR-NOC-NHD15-BK', 'Noctua NH-D15 chromax.black', 'noctua-nh-d15-chromax-black', 'Noctua', 'Áo / Đài Loan', 72, 2890000, NULL, 10, 8,
 'Tản khí đầu bảng 2 quạt 140mm, cao 165mm, TDP 280W, bảo hành 6 năm',
 'Noctua NH-D15 chromax.black là tiêu chuẩn vàng về độ bền và độ yên tĩnh tuyệt đối cho hệ thống workstation dùng CPU công suất cao.', 0, 0, 'active'),
(@cat_cooler, 'CLR-TR-AE240-V3', 'Thermalright Aqua Elite 240 V3 ARGB Black', 'thermalright-aqua-elite-240-v3-black', 'Thermalright', 'Trung Quốc', 36, 1290000, NULL, 22, 25,
 'Tản nhiệt nước AIO 240mm ARGB, tải TDP 260W, AM5 / LGA 1851 / LGA 1700',
 'Thermalright Aqua Elite 240 V3 làm mát chất lỏng nhỏ gọn chuẩn 240mm vừa cả các thùng máy mATX & Mini-ITX.', 1, 1, 'active'),
(@cat_cooler, 'CLR-COR-NAUT240', 'Corsair Nautilus 240 RS ARGB', 'corsair-nautilus-240-rs-argb', 'Corsair', 'Đài Loan', 60, 2490000, NULL, 16, 12,
 'Tản nước AIO 240mm, quạt RS120 ARGB daisy-chain, TDP 280W, AM5 / LGA 1851',
 'Corsair Nautilus 240 RS ARGB sử dụng mặt lạnh đồng lồi tối ưu tiếp xúc IHS của AMD AM5 và Intel LGA 1851.', 0, 1, 'active'),
(@cat_cooler, 'CLR-TR-FN360-BK', 'Thermalright Frozen Notte 360 Black ARGB', 'thermalright-frozen-notte-360-black-argb', 'Thermalright', 'Trung Quốc', 36, 1890000, NULL, 18, 21,
 'Tản nước AIO 360mm, bơm rời tốc độ cao 5300rpm, TDP 300W, AM5 / LGA 1851',
 'Thermalright Frozen Notte 360 cho hiệu năng giải nhiệt xuất sắc trên Ryzen 9 9950X3D và Core Ultra 9 285K với chi phí hợp lý.', 1, 1, 'active'),
(@cat_cooler, 'CLR-ARC-LF3-360', 'Arctic Liquid Freezer III 360 Black', 'arctic-liquid-freezer-iii-360-black', 'Arctic', 'Đức', 72, 2690000, NULL, 15, 24,
 'Tản nước AIO 360mm két dày 38mm kèm quạt VRM, TDP 320W, bảo hành 6 năm',
 'Arctic Liquid Freezer III 360 tích hợp ngàm offset tối ưu cho AM5 và khung tiếp xúc cho LGA 1851/1700 cùng quạt làm mát khu vực VRM.', 1, 1, 'active'),
(@cat_cooler, 'CLR-NZXT-KR360-RGB', 'NZXT Kraken 360 RGB Matte Black', 'nzxt-kraken-360-rgb-black', 'NZXT', 'Trung Quốc', 72, 5290000, NULL, 10, 10,
 'Tản nước AIO 360mm tích hợp màn hình LCD 1.54", TDP 320W, AM5 / LGA 1851',
 'NZXT Kraken 360 RGB trang bị màn hình LCD hiển thị nhiệt độ CPU/GPU hoặc ảnh động GIF sắc nét, bơm Asetek êm ái.', 1, 1, 'active'),

-- =====================================================================
-- 8. NHÓM 7: MÀN HÌNH (10 SẢN PHẨM — KHÔNG BẮT BUỘC TRONG /build-pc)
-- =====================================================================
(@cat_monitor, 'MON-MSI-G244FE2', 'MSI G244F E2 23.8 inch FHD Rapid IPS 180Hz', 'msi-g244f-e2-24-fhd-180hz', 'MSI', 'Trung Quốc', 24, 3290000, NULL, 20, 22,
 '23.8" Full HD (1920x1080), tấm nền Rapid IPS 180Hz 1ms GTG',
 'Màn hình gaming MSI G244F E2 tần số quét 180Hz phản hồi 1ms mang lại trải nghiệm mượt mà trong các tựa game FPS.', 0, 1, 'active'),
(@cat_monitor, 'MON-ASU-VG249Q3A', 'ASUS TUF Gaming VG249Q3A 24 inch FHD Fast IPS 180Hz', 'asus-tuf-vg249q3a-24-180hz', 'ASUS', 'Trung Quốc', 36, 3490000, NULL, 18, 25,
 '23.8" Full HD, Fast IPS 180Hz, 99% sRGB, tích hợp loa kép & ELMB',
 'ASUS TUF Gaming VG249Q3A cân bằng tốt giữa tốc độ 180Hz cho game thủ và độ chuẩn màu 99% sRGB cho học tập, làm việc.', 1, 0, 'active'),
(@cat_monitor, 'MON-LG-24GS65F', 'LG UltraGear 24GS65F-B 24 inch FHD IPS 180Hz', 'lg-ultragear-24gs65f-24-180hz', 'LG', 'Việt Nam', 24, 3690000, NULL, 18, 17,
 '23.8" Full HD, IPS 180Hz 1ms, chân đế nâng hạ xoay dọc linh hoạt',
 'LG UltraGear 24GS65F trang bị chân đế công thái học nâng hạ xoay 90 độ tiện lợi cùng tấm nền IPS 180Hz chuẩn HDR10.', 0, 1, 'active'),
(@cat_monitor, 'MON-DEL-U2424H', 'Dell UltraSharp U2424H 24 inch FHD IPS 120Hz', 'dell-ultrasharp-u2424h-24-120hz', 'Dell', 'Trung Quốc', 36, 5990000, NULL, 12, 11,
 '23.8" FHD IPS 120Hz, 100% sRGB, cảm biến ánh sáng môi trường, chuẩn màu cao',
 'Dell UltraSharp U2424H nâng cấp tần số quét 120Hz siêu mượt, bảo vệ mắt đạt chuẩn TÜV Eye Comfort 4 sao cho văn phòng & lập trình.', 0, 1, 'active'),
(@cat_monitor, 'MON-MSI-G274QPFE2', 'MSI G274QPF E2 27 inch QHD Rapid IPS 180Hz', 'msi-g274qpf-e2-27-2k-180hz', 'MSI', 'Trung Quốc', 24, 6290000, NULL, 14, 16,
 '27" 2K QHD (2560x1440), Rapid IPS 180Hz 1ms, chân xoay đa hướng, Type-C 15W',
 'MSI G274QPF E2 mang lại độ sắc nét 2K QHD cùng tốc độ 180Hz lý tưởng để ghép cùng VGA RTX 4070 SUPER / RTX 5070.', 1, 1, 'active'),
(@cat_monitor, 'MON-ASU-VG27AQ3A', 'ASUS TUF Gaming VG27AQ3A 27 inch QHD Fast IPS 180Hz', 'asus-tuf-vg27aq3a-27-2k-180hz', 'ASUS', 'Trung Quốc', 36, 6490000, NULL, 15, 20,
 '27" 2K QHD (2560x1440), Fast IPS 180Hz 1ms, 130% sRGB, G-Sync Compatible',
 'ASUS TUF VG27AQ3A tái hiện màu sắc sống động 130% sRGB với chuyển động mượt 180Hz ở độ phân giải 2K.', 1, 0, 'active'),
(@cat_monitor, 'MON-GB-M27Q', 'Gigabyte M27Q 27 inch QHD SS IPS 170Hz KVM', 'gigabyte-m27q-27-2k-170hz', 'Gigabyte', 'Trung Quốc', 36, 6790000, NULL, 12, 13,
 '27" 2K QHD, SS IPS 170Hz 0.5ms, tích hợp KVM Switch điều khiển 2 máy',
 'Gigabyte M27Q tích hợp tính năng KVM cực kỳ hữu ích khi sử dụng chung một bộ phím chuột cho cả PC và laptop.', 0, 0, 'active'),
(@cat_monitor, 'MON-LG-27GS75QB', 'LG UltraGear 27GS75Q-B 27 inch QHD IPS 200Hz', 'lg-ultragear-27gs75q-27-2k-200hz', 'LG', 'Việt Nam', 24, 6990000, 6690000, 14, 19,
 '27" 2K QHD, IPS 200Hz (OC), 1ms GTG, NVIDIA G-Sync Compatible',
 'LG UltraGear 27GS75Q-B thế hệ mới đạt tần số quét tới 200Hz ở độ phân giải 2K QHD, chân đế gọn đẹp dễ điều chỉnh.', 1, 1, 'active'),
(@cat_monitor, 'MON-LG-32GS75Q', 'LG UltraGear 32GS75Q-B 31.5 inch QHD IPS 180Hz', 'lg-ultragear-32gs75q-32-2k-180hz', 'LG', 'Việt Nam', 24, 8490000, NULL, 8, 7,
 '31.5" 2K QHD, IPS 180Hz 1ms GTG, không gian hiển thị rộng rãi',
 'Màn hình kích thước lớn 31.5 inch cho trải nghiệm gaming đắm chìm và đa nhiệm chia nhiều cửa sổ cùng lúc.', 0, 1, 'active'),
(@cat_monitor, 'MON-DEL-U2724D', 'Dell UltraSharp U2724D 27 inch QHD IPS Black 120Hz', 'dell-ultrasharp-u2724d-27-2k-120hz', 'Dell', 'Trung Quốc', 36, 9490000, NULL, 10, 9,
 '27" 2K QHD, IPS Black độ tương phản 2000:1, 120Hz, 98% DCI-P3',
 'Dell UltraSharp U2724D sở hữu tấm nền IPS Black độ tương phản gấp đôi IPS thường, phục vụ xuất sắc cho thiết kế đồ họa và chỉnh sửa ảnh.', 1, 1, 'active'),

-- =====================================================================
-- 9. NHÓM 8: BÀN PHÍM/CHUỘT & PHỤ KIỆN (10 SẢN PHẨM — KHÔNG BẮT BUỘC TRONG /build-pc)
-- =====================================================================
(@cat_acc, 'ACC-AULA-F75-BK', 'Bàn phím cơ Aula F75 Wireless 3 Mode Reaper Switch', 'ban-phim-co-aula-f75-wireless', 'Aula', 'Trung Quốc', 12, 1190000, NULL, 30, 45,
 'Layout 75%, Gasket Mount, kết nối 3 Mode (USB-C / 2.4GHz / Bluetooth), Hotswap',
 'Aula F75 là mẫu bàn phím cơ quốc dân với kết cấu Gasket Mount tiêu âm dày, gõ đầm tay và núm xoay chỉnh âm lượng tiện lợi.', 1, 1, 'active'),
(@cat_acc, 'ACC-KEY-K2PRO', 'Bàn phím cơ Keychron K2 Pro QMK/VIA Wireless RGB', 'ban-phim-co-keychron-k2-pro-qmk', 'Keychron', 'Trung Quốc', 12, 2290000, NULL, 18, 16,
 'Layout 75% gọn gàng, hỗ trợ QMK/VIA, Keycap PBT Double-shot, Windows/macOS',
 'Keychron K2 Pro hỗ trợ tùy biến phím QMK/VIA chuyên sâu, chuyển đổi nhanh giữa Windows và macOS.', 0, 0, 'active'),
(@cat_acc, 'ACC-KEY-K8PRO', 'Bàn phím cơ Keychron K8 Pro QMK/VIA TKL Wireless', 'ban-phim-co-keychron-k8-pro-tkl', 'Keychron', 'Trung Quốc', 12, 2490000, NULL, 15, 14,
 'Layout TKL 80%, khung nhôm, QMK/VIA, Bluetooth 5.1 & USB-C',
 'Keychron K8 Pro layout Tenkeyless truyền thống kết hợp foam tiêu âm và switch pre-lubed gõ mượt ngay từ lúc mở hộp.', 0, 0, 'active'),
(@cat_acc, 'ACC-LOG-GPROXTKL', 'Bàn phím cơ Logitech G Pro X TKL Lightspeed', 'ban-phim-co-logitech-g-pro-x-tkl-lightspeed', 'Logitech', 'Trung Quốc', 24, 4190000, NULL, 10, 8,
 'TKL không dây Lightspeed độ trễ siêu thấp, keycap PBT, túi chống sốc',
 'Logitech G Pro X TKL Lightspeed được đồng thiết kế cùng tuyển thủ eSports chuyên nghiệp với kết nối không dây siêu ổn định.', 1, 1, 'active'),
(@cat_acc, 'ACC-LOG-G102-BK', 'Chuột Gaming Logitech G102 Lightsync Black', 'chuot-logitech-g102-lightsync-black', 'Logitech', 'Trung Quốc', 24, 420000, NULL, 45, 58,
 'Cảm biến 8000 DPI, 85g, LED Lightsync RGB, dây cáp bền bỉ',
 'Chuột gaming Logitech G102 Lightsync nhỏ gọn dễ cầm, hiệu năng ổn định vượt trội trong phân khúc phổ thông.', 1, 0, 'active'),
(@cat_acc, 'ACC-LOG-G304-BK', 'Chuột Gaming không dây Logitech G304 Lightspeed', 'chuot-logitech-g304-lightspeed-black', 'Logitech', 'Trung Quốc', 24, 790000, NULL, 35, 49,
 'Không dây Lightspeed 1ms, cảm biến HERO 12000 DPI, 1 pin AA dùng 250 giờ',
 'Logitech G304 Lightspeed mang công nghệ không dây độ trễ 1ms và cảm biến HERO tiết kiệm năng lượng tới mọi game thủ.', 1, 0, 'active'),
(@cat_acc, 'ACC-RAZ-DAV3', 'Chuột Gaming Razer DeathAdder V3 Wired 8KHz', 'chuot-razer-deathadder-v3-wired', 'Razer', 'Trung Quốc', 24, 1590000, NULL, 15, 11,
 'Siêu nhẹ 59g, cảm biến Focus Pro 30K, Polling Rate 8000Hz HyperPolling',
 'Razer DeathAdder V3 công thái học siêu nhẹ 59g với tốc độ phản hồi 8000Hz thực dành cho game thủ FPS cạnh tranh.', 0, 0, 'active'),
(@cat_acc, 'ACC-LOG-GPXSL2', 'Chuột Gaming không dây Logitech G Pro X Superlight 2', 'chuot-logitech-g-pro-x-superlight-2', 'Logitech', 'Trung Quốc', 24, 3590000, NULL, 12, 15,
 'Siêu nhẹ 60g, cảm biến HERO 2 44000 DPI, Switch Lightforce quang học lai',
 'Logitech G Pro X Superlight 2 nâng cấp cổng USB-C, pin tới 95 giờ và switch quang học Lightforce tốc độ cao.', 1, 1, 'active'),
(@cat_acc, 'ACC-LOG-GPROX2-HS', 'Tai nghe không dây Logitech G Pro X 2 Lightspeed', 'tai-nghe-logitech-g-pro-x-2-lightspeed', 'Logitech', 'Trung Quốc', 24, 5490000, NULL, 10, 7,
 'Driver Graphene 50mm, 3 kết nối Lightspeed / Bluetooth / 3.5mm, pin 50 giờ',
 'Tai nghe eSports Logitech G Pro X 2 Lightspeed tái tạo âm thanh bước chân chính xác nhờ màng loa Graphene 50mm siêu nhẹ.', 0, 1, 'active'),
(@cat_acc, 'ACC-COR-MM300P', 'Lót chuột Corsair MM300 Pro Extended Cloth Gaming', 'lot-chuot-corsair-mm300-pro-extended', 'Corsair', 'Đài Loan', 12, 690000, NULL, 25, 20,
 'Kích thước 930x300x3mm, bề mặt vải chống tràn nước, bo viền chống sờn',
 'Bàn di chuột cỡ lớn Corsair MM300 Pro phủ lớp chống thấm chất lỏng giúp di chuột mượt mà và bền bỉ lâu dài.', 0, 0, 'active')
ON DUPLICATE KEY UPDATE
    category_id = VALUES(category_id),
    name = VALUES(name),
    brand = VALUES(brand),
    price = VALUES(price),
    sale_price = VALUES(sale_price),
    stock = GREATEST(stock, VALUES(stock)),
    short_description = VALUES(short_description),
    description = VALUES(description),
    is_featured = VALUES(is_featured),
    is_new = VALUES(is_new),
    status = 'active';

-- =====================================================================
-- 10. ĐẢM BẢO MỖI SẢN PHẨM ĐỀU CÓ ẢNH CHÍNH TRONG PRODUCT_IMAGES
-- =====================================================================
INSERT INTO product_images (product_id, image_url, alt_text, is_primary, sort_order)
SELECT p.product_id,
       CASE
         -- RAM
         WHEN p.sku LIKE 'RAM-%4-%' THEN 'assets/images/products/ram-ddr4.jpg'
         WHEN p.sku LIKE 'RAM-%' THEN 'assets/images/products/ram-ddr5.jpg'
         -- VGA
         WHEN p.sku IN ('VGA-MSI-V2X-4060','VGA-ASU-DUAL-4060','VGA-GB-WF3-5060','VGA-ASU-DUAL-4060TI') THEN 'assets/images/products/vga-dual.jpg'
         WHEN p.sku LIKE 'VGA-%' THEN 'assets/images/products/vga-triple.jpg'
         -- Storage
         WHEN p.sku LIKE 'HDD-%' THEN 'assets/images/products/hdd-sata.jpg'
         WHEN p.sku LIKE 'SSD-%' THEN 'assets/images/products/ssd-nvme.jpg'
         -- PSU
         WHEN p.sku LIKE 'PSU-%' THEN 'assets/images/products/psu-modular.jpg'
         -- Case
         WHEN p.sku IN ('CASE-MON-AIR100L','CASE-ASU-AP201-TG','CASE-CM-NR200P') THEN 'assets/images/products/case-compact.jpg'
         WHEN p.sku IN ('CASE-NZXT-H5-FLOW','CASE-NZXT-H9-FLOW','CASE-LL-LC216-BK') THEN 'assets/images/products/pc-case-alt.jpg'
         WHEN p.sku LIKE 'CASE-%' THEN 'assets/images/products/case-atx.jpg'
         -- Cooler
         WHEN p.sku IN ('CLR-TR-AX120RSE','CLR-DC-AK400','CLR-TR-PA120SE','CLR-DC-AK620','CLR-NOC-NHD15-BK') THEN 'assets/images/products/cooler-tower.jpg'
         WHEN p.sku LIKE 'CLR-%' THEN 'assets/images/products/cooler-aio-rgb.jpg'
         -- Monitor
         WHEN p.sku IN ('MON-DEL-U2424H','MON-DEL-U2724D') THEN 'assets/images/products/monitor-pro.jpg'
         WHEN p.sku LIKE 'MON-%' THEN 'assets/images/products/monitor-gaming.jpg'
         -- Accessories
         WHEN p.sku IN ('ACC-LOG-G102-BK','ACC-LOG-G304-BK','ACC-RAZ-DAV3','ACC-LOG-GPXSL2') THEN 'assets/images/products/mouse-gaming.jpg'
         WHEN p.sku IN ('ACC-AULA-F75-BK','ACC-KEY-K2PRO','ACC-KEY-K8PRO','ACC-LOG-GPROXTKL') THEN 'assets/images/products/keyboard-mech.jpg'
         ELSE 'assets/images/products/keyboard.jpg'
       END AS image_url,
       p.name AS alt_text,
       1 AS is_primary,
       0 AS sort_order
FROM products p
WHERE p.sku IN (
  'RAM-KIN-FB5-16G56','RAM-PAT-VE5-16G60','RAM-ADA-LAN-32G60','RAM-KIN-FB5-32G60','RAM-COR-VRGB5-32G60',
  'RAM-GSK-TZ5N-32G60','RAM-COR-V5-64G60','RAM-GSK-TZ5R-64G64','RAM-KIN-FB4-16G32','RAM-COR-LPX4-32G32',
  'VGA-MSI-V2X-4060','VGA-ASU-DUAL-4060','VGA-GB-WF3-5060','VGA-ASU-DUAL-4060TI','VGA-SAP-PULSE-7800XT',
  'VGA-GB-WF3-4070S','VGA-ASU-PRIME-5070','VGA-ASR-SL-9070XT','VGA-MSI-GAM-5070TI','VGA-GB-GAM-5080',
  'SSD-KIN-NV3-1TB','SSD-WD-SN580-1TB','SSD-KIN-KC3000-1TB','SSD-SAM-990PRO-1TB','SSD-WD-SN850X-2TB',
  'SSD-SAM-990PRO-2TB','SSD-CRU-T705-2TB','SSD-SAM-870EVO-1TB','HDD-SEA-BARR-2TB','HDD-WD-BLUE-4TB',
  'PSU-CM-MWE650-V3','PSU-COR-CX650','PSU-DC-PL650D','PSU-MSI-A750GL','PSU-SEA-CGX750',
  'PSU-MSI-A850GL','PSU-COR-RM850E-31','PSU-CM-GX850-31','PSU-COR-RM1000E-31','PSU-SEA-VGX1000',
  'CASE-MON-AIR100L','CASE-ASU-AP201-TG','CASE-CM-NR200P','CASE-MON-AIR903MAX','CASE-COR-4000D-AIR',
  'CASE-NZXT-H5-FLOW','CASE-LL-LC216-BK','CASE-NZXT-H7-FLOW','CASE-COR-5000D-AIR','CASE-NZXT-H9-FLOW',
  'CLR-TR-AX120RSE','CLR-DC-AK400','CLR-TR-PA120SE','CLR-DC-AK620','CLR-NOC-NHD15-BK',
  'CLR-TR-AE240-V3','CLR-COR-NAUT240','CLR-TR-FN360-BK','CLR-ARC-LF3-360','CLR-NZXT-KR360-RGB',
  'MON-MSI-G244FE2','MON-ASU-VG249Q3A','MON-LG-24GS65F','MON-DEL-U2424H','MON-MSI-G274QPFE2',
  'MON-ASU-VG27AQ3A','MON-GB-M27Q','MON-LG-27GS75QB','MON-LG-32GS75Q','MON-DEL-U2724D',
  'ACC-AULA-F75-BK','ACC-KEY-K2PRO','ACC-KEY-K8PRO','ACC-LOG-GPROXTKL','ACC-LOG-G102-BK',
  'ACC-LOG-G304-BK','ACC-RAZ-DAV3','ACC-LOG-GPXSL2','ACC-LOG-GPROX2-HS','ACC-COR-MM300P'
)
AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id = p.product_id);

-- =====================================================================
-- 11. ĐỒNG BỘ THÔNG SỐ KỸ THUẬT CHUẨN HÓA (PRODUCT_SPECS) KHÔNG TRÙNG LẶP
-- =====================================================================
INSERT INTO product_specs (product_id, spec_key, spec_value)
SELECT p.product_id, s.spec_key, s.spec_value
FROM products p
INNER JOIN (
  -- ------------------------- RAM (10) -------------------------
  SELECT 'RAM-KIN-FB5-16G56' AS sku, 'RAM_TYPE' AS spec_key, 'DDR5' AS spec_value UNION ALL
  SELECT 'RAM-KIN-FB5-16G56', 'CAPACITY_GB', '16' UNION ALL
  SELECT 'RAM-KIN-FB5-16G56', 'SPEED_MHZ', '5600' UNION ALL
  SELECT 'RAM-KIN-FB5-16G56', 'KIT', '1X16GB' UNION ALL
  SELECT 'RAM-KIN-FB5-16G56', 'XMP_EXPO', 'XMP3.0_EXPO' UNION ALL
  SELECT 'RAM-KIN-FB5-16G56', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-PAT-VE5-16G60', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'RAM-PAT-VE5-16G60', 'CAPACITY_GB', '16' UNION ALL
  SELECT 'RAM-PAT-VE5-16G60', 'SPEED_MHZ', '6000' UNION ALL
  SELECT 'RAM-PAT-VE5-16G60', 'KIT', '1X16GB' UNION ALL
  SELECT 'RAM-PAT-VE5-16G60', 'XMP_EXPO', 'XMP3.0_EXPO' UNION ALL
  SELECT 'RAM-PAT-VE5-16G60', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-ADA-LAN-32G60', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'RAM-ADA-LAN-32G60', 'CAPACITY_GB', '32' UNION ALL
  SELECT 'RAM-ADA-LAN-32G60', 'SPEED_MHZ', '6000' UNION ALL
  SELECT 'RAM-ADA-LAN-32G60', 'KIT', '2X16GB' UNION ALL
  SELECT 'RAM-ADA-LAN-32G60', 'XMP_EXPO', 'XMP3.0_EXPO' UNION ALL
  SELECT 'RAM-ADA-LAN-32G60', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-KIN-FB5-32G60', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'RAM-KIN-FB5-32G60', 'CAPACITY_GB', '32' UNION ALL
  SELECT 'RAM-KIN-FB5-32G60', 'SPEED_MHZ', '6000' UNION ALL
  SELECT 'RAM-KIN-FB5-32G60', 'KIT', '2X16GB' UNION ALL
  SELECT 'RAM-KIN-FB5-32G60', 'XMP_EXPO', 'XMP3.0_EXPO' UNION ALL
  SELECT 'RAM-KIN-FB5-32G60', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-COR-VRGB5-32G60', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'RAM-COR-VRGB5-32G60', 'CAPACITY_GB', '32' UNION ALL
  SELECT 'RAM-COR-VRGB5-32G60', 'SPEED_MHZ', '6000' UNION ALL
  SELECT 'RAM-COR-VRGB5-32G60', 'KIT', '2X16GB' UNION ALL
  SELECT 'RAM-COR-VRGB5-32G60', 'XMP_EXPO', 'XMP3.0_EXPO' UNION ALL
  SELECT 'RAM-COR-VRGB5-32G60', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-GSK-TZ5N-32G60', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'RAM-GSK-TZ5N-32G60', 'CAPACITY_GB', '32' UNION ALL
  SELECT 'RAM-GSK-TZ5N-32G60', 'SPEED_MHZ', '6000' UNION ALL
  SELECT 'RAM-GSK-TZ5N-32G60', 'KIT', '2X16GB' UNION ALL
  SELECT 'RAM-GSK-TZ5N-32G60', 'XMP_EXPO', 'EXPO_XMP3.0' UNION ALL
  SELECT 'RAM-GSK-TZ5N-32G60', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-COR-V5-64G60', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'RAM-COR-V5-64G60', 'CAPACITY_GB', '64' UNION ALL
  SELECT 'RAM-COR-V5-64G60', 'SPEED_MHZ', '6000' UNION ALL
  SELECT 'RAM-COR-V5-64G60', 'KIT', '2X32GB' UNION ALL
  SELECT 'RAM-COR-V5-64G60', 'XMP_EXPO', 'XMP3.0_EXPO' UNION ALL
  SELECT 'RAM-COR-V5-64G60', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-GSK-TZ5R-64G64', 'RAM_TYPE', 'DDR5' UNION ALL
  SELECT 'RAM-GSK-TZ5R-64G64', 'CAPACITY_GB', '64' UNION ALL
  SELECT 'RAM-GSK-TZ5R-64G64', 'SPEED_MHZ', '6400' UNION ALL
  SELECT 'RAM-GSK-TZ5R-64G64', 'KIT', '2X32GB' UNION ALL
  SELECT 'RAM-GSK-TZ5R-64G64', 'XMP_EXPO', 'XMP3.0' UNION ALL
  SELECT 'RAM-GSK-TZ5R-64G64', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-KIN-FB4-16G32', 'RAM_TYPE', 'DDR4' UNION ALL
  SELECT 'RAM-KIN-FB4-16G32', 'CAPACITY_GB', '16' UNION ALL
  SELECT 'RAM-KIN-FB4-16G32', 'SPEED_MHZ', '3200' UNION ALL
  SELECT 'RAM-KIN-FB4-16G32', 'KIT', '2X8GB' UNION ALL
  SELECT 'RAM-KIN-FB4-16G32', 'XMP_EXPO', 'XMP2.0' UNION ALL
  SELECT 'RAM-KIN-FB4-16G32', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'RAM-COR-LPX4-32G32', 'RAM_TYPE', 'DDR4' UNION ALL
  SELECT 'RAM-COR-LPX4-32G32', 'CAPACITY_GB', '32' UNION ALL
  SELECT 'RAM-COR-LPX4-32G32', 'SPEED_MHZ', '3200' UNION ALL
  SELECT 'RAM-COR-LPX4-32G32', 'KIT', '2X16GB' UNION ALL
  SELECT 'RAM-COR-LPX4-32G32', 'XMP_EXPO', 'XMP2.0' UNION ALL
  SELECT 'RAM-COR-LPX4-32G32', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  -- ------------------------- VGA (10) -------------------------
  SELECT 'VGA-MSI-V2X-4060', 'CHIP_SERIES', 'RTX 4060' UNION ALL
  SELECT 'VGA-MSI-V2X-4060', 'VRAM_GB', '8' UNION ALL
  SELECT 'VGA-MSI-V2X-4060', 'VRAM', '8GB GDDR6' UNION ALL
  SELECT 'VGA-MSI-V2X-4060', 'LENGTH_MM', '199' UNION ALL
  SELECT 'VGA-MSI-V2X-4060', 'MIN_PSU', '550' UNION ALL
  SELECT 'VGA-MSI-V2X-4060', 'POWER_CONNECTOR', '1X_8PIN' UNION ALL
  SELECT 'VGA-MSI-V2X-4060', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-ASU-DUAL-4060', 'CHIP_SERIES', 'RTX 4060' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060', 'VRAM_GB', '8' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060', 'VRAM', '8GB GDDR6' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060', 'LENGTH_MM', '227' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060', 'MIN_PSU', '550' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060', 'POWER_CONNECTOR', '1X_8PIN' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-GB-WF3-5060', 'CHIP_SERIES', 'RTX 5060' UNION ALL
  SELECT 'VGA-GB-WF3-5060', 'VRAM_GB', '8' UNION ALL
  SELECT 'VGA-GB-WF3-5060', 'VRAM', '8GB GDDR7' UNION ALL
  SELECT 'VGA-GB-WF3-5060', 'LENGTH_MM', '199' UNION ALL
  SELECT 'VGA-GB-WF3-5060', 'MIN_PSU', '550' UNION ALL
  SELECT 'VGA-GB-WF3-5060', 'POWER_CONNECTOR', '1X_8PIN' UNION ALL
  SELECT 'VGA-GB-WF3-5060', 'PCIE_GEN', 'PCIE5.0' UNION ALL
  SELECT 'VGA-GB-WF3-5060', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-ASU-DUAL-4060TI', 'CHIP_SERIES', 'RTX 4060 TI' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060TI', 'VRAM_GB', '8' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060TI', 'VRAM', '8GB GDDR6' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060TI', 'LENGTH_MM', '227' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060TI', 'MIN_PSU', '650' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060TI', 'POWER_CONNECTOR', '1X_8PIN' UNION ALL
  SELECT 'VGA-ASU-DUAL-4060TI', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-SAP-PULSE-7800XT', 'CHIP_SERIES', 'RX 7800 XT' UNION ALL
  SELECT 'VGA-SAP-PULSE-7800XT', 'VRAM_GB', '16' UNION ALL
  SELECT 'VGA-SAP-PULSE-7800XT', 'VRAM', '16GB GDDR6' UNION ALL
  SELECT 'VGA-SAP-PULSE-7800XT', 'LENGTH_MM', '280' UNION ALL
  SELECT 'VGA-SAP-PULSE-7800XT', 'MIN_PSU', '700' UNION ALL
  SELECT 'VGA-SAP-PULSE-7800XT', 'POWER_CONNECTOR', '2X_8PIN' UNION ALL
  SELECT 'VGA-SAP-PULSE-7800XT', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-GB-WF3-4070S', 'CHIP_SERIES', 'RTX 4070 SUPER' UNION ALL
  SELECT 'VGA-GB-WF3-4070S', 'VRAM_GB', '12' UNION ALL
  SELECT 'VGA-GB-WF3-4070S', 'VRAM', '12GB GDDR6X' UNION ALL
  SELECT 'VGA-GB-WF3-4070S', 'LENGTH_MM', '261' UNION ALL
  SELECT 'VGA-GB-WF3-4070S', 'MIN_PSU', '700' UNION ALL
  SELECT 'VGA-GB-WF3-4070S', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'VGA-GB-WF3-4070S', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-ASU-PRIME-5070', 'CHIP_SERIES', 'RTX 5070' UNION ALL
  SELECT 'VGA-ASU-PRIME-5070', 'VRAM_GB', '12' UNION ALL
  SELECT 'VGA-ASU-PRIME-5070', 'VRAM', '12GB GDDR7' UNION ALL
  SELECT 'VGA-ASU-PRIME-5070', 'LENGTH_MM', '304' UNION ALL
  SELECT 'VGA-ASU-PRIME-5070', 'MIN_PSU', '750' UNION ALL
  SELECT 'VGA-ASU-PRIME-5070', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'VGA-ASU-PRIME-5070', 'PCIE_GEN', 'PCIE5.0' UNION ALL
  SELECT 'VGA-ASU-PRIME-5070', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-ASR-SL-9070XT', 'CHIP_SERIES', 'RX 9070 XT' UNION ALL
  SELECT 'VGA-ASR-SL-9070XT', 'VRAM_GB', '16' UNION ALL
  SELECT 'VGA-ASR-SL-9070XT', 'VRAM', '16GB GDDR6' UNION ALL
  SELECT 'VGA-ASR-SL-9070XT', 'LENGTH_MM', '298' UNION ALL
  SELECT 'VGA-ASR-SL-9070XT', 'MIN_PSU', '800' UNION ALL
  SELECT 'VGA-ASR-SL-9070XT', 'POWER_CONNECTOR', '2X_8PIN' UNION ALL
  SELECT 'VGA-ASR-SL-9070XT', 'PCIE_GEN', 'PCIE5.0' UNION ALL
  SELECT 'VGA-ASR-SL-9070XT', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-MSI-GAM-5070TI', 'CHIP_SERIES', 'RTX 5070 TI' UNION ALL
  SELECT 'VGA-MSI-GAM-5070TI', 'VRAM_GB', '16' UNION ALL
  SELECT 'VGA-MSI-GAM-5070TI', 'VRAM', '16GB GDDR7' UNION ALL
  SELECT 'VGA-MSI-GAM-5070TI', 'LENGTH_MM', '338' UNION ALL
  SELECT 'VGA-MSI-GAM-5070TI', 'MIN_PSU', '750' UNION ALL
  SELECT 'VGA-MSI-GAM-5070TI', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'VGA-MSI-GAM-5070TI', 'PCIE_GEN', 'PCIE5.0' UNION ALL
  SELECT 'VGA-MSI-GAM-5070TI', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'VGA-GB-GAM-5080', 'CHIP_SERIES', 'RTX 5080' UNION ALL
  SELECT 'VGA-GB-GAM-5080', 'VRAM_GB', '16' UNION ALL
  SELECT 'VGA-GB-GAM-5080', 'VRAM', '16GB GDDR7' UNION ALL
  SELECT 'VGA-GB-GAM-5080', 'LENGTH_MM', '340' UNION ALL
  SELECT 'VGA-GB-GAM-5080', 'MIN_PSU', '850' UNION ALL
  SELECT 'VGA-GB-GAM-5080', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'VGA-GB-GAM-5080', 'PCIE_GEN', 'PCIE5.0' UNION ALL
  SELECT 'VGA-GB-GAM-5080', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  -- ------------------------- STORAGE (10) -------------------------
  SELECT 'SSD-KIN-NV3-1TB', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'SSD-KIN-NV3-1TB', 'PCIE_GEN', 'PCIE_GEN4' UNION ALL
  SELECT 'SSD-KIN-NV3-1TB', 'FORM_FACTOR', 'M2_2280' UNION ALL
  SELECT 'SSD-KIN-NV3-1TB', 'CAPACITY_GB', '1000' UNION ALL
  SELECT 'SSD-KIN-NV3-1TB', 'DRIVE_TYPE', 'SSD_NVME' UNION ALL
  SELECT 'SSD-KIN-NV3-1TB', 'READ_SPEED', '6000 MB/S' UNION ALL
  SELECT 'SSD-KIN-NV3-1TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'SSD-WD-SN580-1TB', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'SSD-WD-SN580-1TB', 'PCIE_GEN', 'PCIE_GEN4' UNION ALL
  SELECT 'SSD-WD-SN580-1TB', 'FORM_FACTOR', 'M2_2280' UNION ALL
  SELECT 'SSD-WD-SN580-1TB', 'CAPACITY_GB', '1000' UNION ALL
  SELECT 'SSD-WD-SN580-1TB', 'DRIVE_TYPE', 'SSD_NVME' UNION ALL
  SELECT 'SSD-WD-SN580-1TB', 'READ_SPEED', '4150 MB/S' UNION ALL
  SELECT 'SSD-WD-SN580-1TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'SSD-KIN-KC3000-1TB', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'SSD-KIN-KC3000-1TB', 'PCIE_GEN', 'PCIE_GEN4' UNION ALL
  SELECT 'SSD-KIN-KC3000-1TB', 'FORM_FACTOR', 'M2_2280' UNION ALL
  SELECT 'SSD-KIN-KC3000-1TB', 'CAPACITY_GB', '1000' UNION ALL
  SELECT 'SSD-KIN-KC3000-1TB', 'DRIVE_TYPE', 'SSD_NVME' UNION ALL
  SELECT 'SSD-KIN-KC3000-1TB', 'READ_SPEED', '7000 MB/S' UNION ALL
  SELECT 'SSD-KIN-KC3000-1TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'SSD-SAM-990PRO-1TB', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'SSD-SAM-990PRO-1TB', 'PCIE_GEN', 'PCIE_GEN4' UNION ALL
  SELECT 'SSD-SAM-990PRO-1TB', 'FORM_FACTOR', 'M2_2280' UNION ALL
  SELECT 'SSD-SAM-990PRO-1TB', 'CAPACITY_GB', '1000' UNION ALL
  SELECT 'SSD-SAM-990PRO-1TB', 'DRIVE_TYPE', 'SSD_NVME' UNION ALL
  SELECT 'SSD-SAM-990PRO-1TB', 'READ_SPEED', '7450 MB/S' UNION ALL
  SELECT 'SSD-SAM-990PRO-1TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'SSD-WD-SN850X-2TB', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'SSD-WD-SN850X-2TB', 'PCIE_GEN', 'PCIE_GEN4' UNION ALL
  SELECT 'SSD-WD-SN850X-2TB', 'FORM_FACTOR', 'M2_2280' UNION ALL
  SELECT 'SSD-WD-SN850X-2TB', 'CAPACITY_GB', '2000' UNION ALL
  SELECT 'SSD-WD-SN850X-2TB', 'DRIVE_TYPE', 'SSD_NVME' UNION ALL
  SELECT 'SSD-WD-SN850X-2TB', 'READ_SPEED', '7300 MB/S' UNION ALL
  SELECT 'SSD-WD-SN850X-2TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'SSD-SAM-990PRO-2TB', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'SSD-SAM-990PRO-2TB', 'PCIE_GEN', 'PCIE_GEN4' UNION ALL
  SELECT 'SSD-SAM-990PRO-2TB', 'FORM_FACTOR', 'M2_2280' UNION ALL
  SELECT 'SSD-SAM-990PRO-2TB', 'CAPACITY_GB', '2000' UNION ALL
  SELECT 'SSD-SAM-990PRO-2TB', 'DRIVE_TYPE', 'SSD_NVME' UNION ALL
  SELECT 'SSD-SAM-990PRO-2TB', 'READ_SPEED', '7450 MB/S' UNION ALL
  SELECT 'SSD-SAM-990PRO-2TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'SSD-CRU-T705-2TB', 'STORAGE_INTERFACE', 'NVME_M2' UNION ALL
  SELECT 'SSD-CRU-T705-2TB', 'PCIE_GEN', 'PCIE_GEN5' UNION ALL
  SELECT 'SSD-CRU-T705-2TB', 'FORM_FACTOR', 'M2_2280' UNION ALL
  SELECT 'SSD-CRU-T705-2TB', 'CAPACITY_GB', '2000' UNION ALL
  SELECT 'SSD-CRU-T705-2TB', 'DRIVE_TYPE', 'SSD_NVME' UNION ALL
  SELECT 'SSD-CRU-T705-2TB', 'READ_SPEED', '14500 MB/S' UNION ALL
  SELECT 'SSD-CRU-T705-2TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'SSD-SAM-870EVO-1TB', 'STORAGE_INTERFACE', 'SATA' UNION ALL
  SELECT 'SSD-SAM-870EVO-1TB', 'PCIE_GEN', 'SATA_III' UNION ALL
  SELECT 'SSD-SAM-870EVO-1TB', 'FORM_FACTOR', '2_5_INCH' UNION ALL
  SELECT 'SSD-SAM-870EVO-1TB', 'CAPACITY_GB', '1000' UNION ALL
  SELECT 'SSD-SAM-870EVO-1TB', 'DRIVE_TYPE', 'SSD_SATA' UNION ALL
  SELECT 'SSD-SAM-870EVO-1TB', 'READ_SPEED', '560 MB/S' UNION ALL
  SELECT 'SSD-SAM-870EVO-1TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'HDD-SEA-BARR-2TB', 'STORAGE_INTERFACE', 'SATA' UNION ALL
  SELECT 'HDD-SEA-BARR-2TB', 'PCIE_GEN', 'SATA_III' UNION ALL
  SELECT 'HDD-SEA-BARR-2TB', 'FORM_FACTOR', '3_5_INCH' UNION ALL
  SELECT 'HDD-SEA-BARR-2TB', 'CAPACITY_GB', '2000' UNION ALL
  SELECT 'HDD-SEA-BARR-2TB', 'DRIVE_TYPE', 'HDD' UNION ALL
  SELECT 'HDD-SEA-BARR-2TB', 'RPM', '7200' UNION ALL
  SELECT 'HDD-SEA-BARR-2TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'HDD-WD-BLUE-4TB', 'STORAGE_INTERFACE', 'SATA' UNION ALL
  SELECT 'HDD-WD-BLUE-4TB', 'PCIE_GEN', 'SATA_III' UNION ALL
  SELECT 'HDD-WD-BLUE-4TB', 'FORM_FACTOR', '3_5_INCH' UNION ALL
  SELECT 'HDD-WD-BLUE-4TB', 'CAPACITY_GB', '4000' UNION ALL
  SELECT 'HDD-WD-BLUE-4TB', 'DRIVE_TYPE', 'HDD' UNION ALL
  SELECT 'HDD-WD-BLUE-4TB', 'RPM', '5400' UNION ALL
  SELECT 'HDD-WD-BLUE-4TB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  -- ------------------------- PSU (10) -------------------------
  SELECT 'PSU-CM-MWE650-V3', 'WATTAGE', '650' UNION ALL
  SELECT 'PSU-CM-MWE650-V3', 'EFFICIENCY', '80_PLUS_BRONZE' UNION ALL
  SELECT 'PSU-CM-MWE650-V3', 'ATX_STANDARD', 'ATX3_1' UNION ALL
  SELECT 'PSU-CM-MWE650-V3', 'MODULAR', 'NON_MODULAR' UNION ALL
  SELECT 'PSU-CM-MWE650-V3', 'POWER_CONNECTOR', '2X_8PIN' UNION ALL
  SELECT 'PSU-CM-MWE650-V3', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-COR-CX650', 'WATTAGE', '650' UNION ALL
  SELECT 'PSU-COR-CX650', 'EFFICIENCY', '80_PLUS_BRONZE' UNION ALL
  SELECT 'PSU-COR-CX650', 'ATX_STANDARD', 'ATX2_4' UNION ALL
  SELECT 'PSU-COR-CX650', 'MODULAR', 'NON_MODULAR' UNION ALL
  SELECT 'PSU-COR-CX650', 'POWER_CONNECTOR', '2X_8PIN' UNION ALL
  SELECT 'PSU-COR-CX650', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-DC-PL650D', 'WATTAGE', '650' UNION ALL
  SELECT 'PSU-DC-PL650D', 'EFFICIENCY', '80_PLUS_BRONZE' UNION ALL
  SELECT 'PSU-DC-PL650D', 'ATX_STANDARD', 'ATX3_0' UNION ALL
  SELECT 'PSU-DC-PL650D', 'MODULAR', 'NON_MODULAR' UNION ALL
  SELECT 'PSU-DC-PL650D', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'PSU-DC-PL650D', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-MSI-A750GL', 'WATTAGE', '750' UNION ALL
  SELECT 'PSU-MSI-A750GL', 'EFFICIENCY', '80_PLUS_GOLD' UNION ALL
  SELECT 'PSU-MSI-A750GL', 'ATX_STANDARD', 'ATX3_0' UNION ALL
  SELECT 'PSU-MSI-A750GL', 'MODULAR', 'FULL_MODULAR' UNION ALL
  SELECT 'PSU-MSI-A750GL', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'PSU-MSI-A750GL', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-SEA-CGX750', 'WATTAGE', '750' UNION ALL
  SELECT 'PSU-SEA-CGX750', 'EFFICIENCY', '80_PLUS_GOLD' UNION ALL
  SELECT 'PSU-SEA-CGX750', 'ATX_STANDARD', 'ATX3_1' UNION ALL
  SELECT 'PSU-SEA-CGX750', 'MODULAR', 'FULL_MODULAR' UNION ALL
  SELECT 'PSU-SEA-CGX750', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'PSU-SEA-CGX750', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-MSI-A850GL', 'WATTAGE', '850' UNION ALL
  SELECT 'PSU-MSI-A850GL', 'EFFICIENCY', '80_PLUS_GOLD' UNION ALL
  SELECT 'PSU-MSI-A850GL', 'ATX_STANDARD', 'ATX3_0' UNION ALL
  SELECT 'PSU-MSI-A850GL', 'MODULAR', 'FULL_MODULAR' UNION ALL
  SELECT 'PSU-MSI-A850GL', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'PSU-MSI-A850GL', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-COR-RM850E-31', 'WATTAGE', '850' UNION ALL
  SELECT 'PSU-COR-RM850E-31', 'EFFICIENCY', '80_PLUS_GOLD' UNION ALL
  SELECT 'PSU-COR-RM850E-31', 'ATX_STANDARD', 'ATX3_1' UNION ALL
  SELECT 'PSU-COR-RM850E-31', 'MODULAR', 'FULL_MODULAR' UNION ALL
  SELECT 'PSU-COR-RM850E-31', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'PSU-COR-RM850E-31', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-CM-GX850-31', 'WATTAGE', '850' UNION ALL
  SELECT 'PSU-CM-GX850-31', 'EFFICIENCY', '80_PLUS_GOLD' UNION ALL
  SELECT 'PSU-CM-GX850-31', 'ATX_STANDARD', 'ATX3_1' UNION ALL
  SELECT 'PSU-CM-GX850-31', 'MODULAR', 'FULL_MODULAR' UNION ALL
  SELECT 'PSU-CM-GX850-31', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'PSU-CM-GX850-31', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-COR-RM1000E-31', 'WATTAGE', '1000' UNION ALL
  SELECT 'PSU-COR-RM1000E-31', 'EFFICIENCY', '80_PLUS_GOLD' UNION ALL
  SELECT 'PSU-COR-RM1000E-31', 'ATX_STANDARD', 'ATX3_1' UNION ALL
  SELECT 'PSU-COR-RM1000E-31', 'MODULAR', 'FULL_MODULAR' UNION ALL
  SELECT 'PSU-COR-RM1000E-31', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'PSU-COR-RM1000E-31', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'PSU-SEA-VGX1000', 'WATTAGE', '1000' UNION ALL
  SELECT 'PSU-SEA-VGX1000', 'EFFICIENCY', '80_PLUS_GOLD' UNION ALL
  SELECT 'PSU-SEA-VGX1000', 'ATX_STANDARD', 'ATX3_1' UNION ALL
  SELECT 'PSU-SEA-VGX1000', 'MODULAR', 'FULL_MODULAR' UNION ALL
  SELECT 'PSU-SEA-VGX1000', 'POWER_CONNECTOR', '12V-2X6' UNION ALL
  SELECT 'PSU-SEA-VGX1000', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  -- ------------------------- CASE (10) -------------------------
  SELECT 'CASE-MON-AIR100L', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-MON-AIR100L', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-MON-AIR100L', 'MAX_FORM_FACTOR_TIER', '2' UNION ALL
  SELECT 'CASE-MON-AIR100L', 'MAX_GPU_LENGTH_MM', '330' UNION ALL
  SELECT 'CASE-MON-AIR100L', 'MAX_COOLER_HEIGHT_MM', '161' UNION ALL
  SELECT 'CASE-MON-AIR100L', 'MAX_RADIATOR_MM', '240' UNION ALL
  SELECT 'CASE-MON-AIR100L', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-MON-AIR100L', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-ASU-AP201-TG', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-ASU-AP201-TG', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-ASU-AP201-TG', 'MAX_FORM_FACTOR_TIER', '2' UNION ALL
  SELECT 'CASE-ASU-AP201-TG', 'MAX_GPU_LENGTH_MM', '338' UNION ALL
  SELECT 'CASE-ASU-AP201-TG', 'MAX_COOLER_HEIGHT_MM', '170' UNION ALL
  SELECT 'CASE-ASU-AP201-TG', 'MAX_RADIATOR_MM', '360' UNION ALL
  SELECT 'CASE-ASU-AP201-TG', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-ASU-AP201-TG', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-CM-NR200P', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-CM-NR200P', 'MAX_FORM_FACTOR_TIER', '1' UNION ALL
  SELECT 'CASE-CM-NR200P', 'MAX_GPU_LENGTH_MM', '330' UNION ALL
  SELECT 'CASE-CM-NR200P', 'MAX_COOLER_HEIGHT_MM', '155' UNION ALL
  SELECT 'CASE-CM-NR200P', 'MAX_RADIATOR_MM', '280' UNION ALL
  SELECT 'CASE-CM-NR200P', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-CM-NR200P', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-MON-AIR903MAX', 'SUPPORTED_FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'CASE-MON-AIR903MAX', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-MON-AIR903MAX', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-MON-AIR903MAX', 'MAX_FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'CASE-MON-AIR903MAX', 'MAX_GPU_LENGTH_MM', '400' UNION ALL
  SELECT 'CASE-MON-AIR903MAX', 'MAX_COOLER_HEIGHT_MM', '180' UNION ALL
  SELECT 'CASE-MON-AIR903MAX', 'MAX_RADIATOR_MM', '360' UNION ALL
  SELECT 'CASE-MON-AIR903MAX', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-MON-AIR903MAX', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-COR-4000D-AIR', 'SUPPORTED_FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'CASE-COR-4000D-AIR', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-COR-4000D-AIR', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-COR-4000D-AIR', 'MAX_FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'CASE-COR-4000D-AIR', 'MAX_GPU_LENGTH_MM', '360' UNION ALL
  SELECT 'CASE-COR-4000D-AIR', 'MAX_COOLER_HEIGHT_MM', '170' UNION ALL
  SELECT 'CASE-COR-4000D-AIR', 'MAX_RADIATOR_MM', '360' UNION ALL
  SELECT 'CASE-COR-4000D-AIR', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-COR-4000D-AIR', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-NZXT-H5-FLOW', 'SUPPORTED_FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'CASE-NZXT-H5-FLOW', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-NZXT-H5-FLOW', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-NZXT-H5-FLOW', 'MAX_FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'CASE-NZXT-H5-FLOW', 'MAX_GPU_LENGTH_MM', '365' UNION ALL
  SELECT 'CASE-NZXT-H5-FLOW', 'MAX_COOLER_HEIGHT_MM', '165' UNION ALL
  SELECT 'CASE-NZXT-H5-FLOW', 'MAX_RADIATOR_MM', '280' UNION ALL
  SELECT 'CASE-NZXT-H5-FLOW', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-NZXT-H5-FLOW', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-LL-LC216-BK', 'SUPPORTED_FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'CASE-LL-LC216-BK', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-LL-LC216-BK', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-LL-LC216-BK', 'MAX_FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'CASE-LL-LC216-BK', 'MAX_GPU_LENGTH_MM', '392' UNION ALL
  SELECT 'CASE-LL-LC216-BK', 'MAX_COOLER_HEIGHT_MM', '180' UNION ALL
  SELECT 'CASE-LL-LC216-BK', 'MAX_RADIATOR_MM', '360' UNION ALL
  SELECT 'CASE-LL-LC216-BK', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-LL-LC216-BK', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-NZXT-H7-FLOW', 'SUPPORTED_FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'CASE-NZXT-H7-FLOW', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-NZXT-H7-FLOW', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-NZXT-H7-FLOW', 'MAX_FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'CASE-NZXT-H7-FLOW', 'MAX_GPU_LENGTH_MM', '400' UNION ALL
  SELECT 'CASE-NZXT-H7-FLOW', 'MAX_COOLER_HEIGHT_MM', '185' UNION ALL
  SELECT 'CASE-NZXT-H7-FLOW', 'MAX_RADIATOR_MM', '360' UNION ALL
  SELECT 'CASE-NZXT-H7-FLOW', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-NZXT-H7-FLOW', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-COR-5000D-AIR', 'SUPPORTED_FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'CASE-COR-5000D-AIR', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-COR-5000D-AIR', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-COR-5000D-AIR', 'MAX_FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'CASE-COR-5000D-AIR', 'MAX_GPU_LENGTH_MM', '400' UNION ALL
  SELECT 'CASE-COR-5000D-AIR', 'MAX_COOLER_HEIGHT_MM', '170' UNION ALL
  SELECT 'CASE-COR-5000D-AIR', 'MAX_RADIATOR_MM', '360' UNION ALL
  SELECT 'CASE-COR-5000D-AIR', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-COR-5000D-AIR', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CASE-NZXT-H9-FLOW', 'SUPPORTED_FORM_FACTOR', 'ATX' UNION ALL
  SELECT 'CASE-NZXT-H9-FLOW', 'SUPPORTED_FORM_FACTOR', 'MATX' UNION ALL
  SELECT 'CASE-NZXT-H9-FLOW', 'SUPPORTED_FORM_FACTOR', 'ITX' UNION ALL
  SELECT 'CASE-NZXT-H9-FLOW', 'MAX_FORM_FACTOR_TIER', '3' UNION ALL
  SELECT 'CASE-NZXT-H9-FLOW', 'MAX_GPU_LENGTH_MM', '435' UNION ALL
  SELECT 'CASE-NZXT-H9-FLOW', 'MAX_COOLER_HEIGHT_MM', '165' UNION ALL
  SELECT 'CASE-NZXT-H9-FLOW', 'MAX_RADIATOR_MM', '360' UNION ALL
  SELECT 'CASE-NZXT-H9-FLOW', 'COLOR', 'BLACK' UNION ALL
  SELECT 'CASE-NZXT-H9-FLOW', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  -- ------------------------- COOLER (10) -------------------------
  SELECT 'CLR-TR-AX120RSE', 'COOLER_TYPE', 'AIR' UNION ALL
  SELECT 'CLR-TR-AX120RSE', 'HEIGHT_MM', '148' UNION ALL
  SELECT 'CLR-TR-AX120RSE', 'MAX_TDP', '225' UNION ALL
  SELECT 'CLR-TR-AX120RSE', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-TR-AX120RSE', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-TR-AX120RSE', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-TR-AX120RSE', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-TR-AX120RSE', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-DC-AK400', 'COOLER_TYPE', 'AIR' UNION ALL
  SELECT 'CLR-DC-AK400', 'HEIGHT_MM', '155' UNION ALL
  SELECT 'CLR-DC-AK400', 'MAX_TDP', '220' UNION ALL
  SELECT 'CLR-DC-AK400', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-DC-AK400', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-DC-AK400', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-DC-AK400', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-DC-AK400', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-TR-PA120SE', 'COOLER_TYPE', 'AIR' UNION ALL
  SELECT 'CLR-TR-PA120SE', 'HEIGHT_MM', '155' UNION ALL
  SELECT 'CLR-TR-PA120SE', 'MAX_TDP', '260' UNION ALL
  SELECT 'CLR-TR-PA120SE', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-TR-PA120SE', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-TR-PA120SE', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-TR-PA120SE', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-TR-PA120SE', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-DC-AK620', 'COOLER_TYPE', 'AIR' UNION ALL
  SELECT 'CLR-DC-AK620', 'HEIGHT_MM', '160' UNION ALL
  SELECT 'CLR-DC-AK620', 'MAX_TDP', '260' UNION ALL
  SELECT 'CLR-DC-AK620', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-DC-AK620', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-DC-AK620', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-DC-AK620', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-DC-AK620', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-NOC-NHD15-BK', 'COOLER_TYPE', 'AIR' UNION ALL
  SELECT 'CLR-NOC-NHD15-BK', 'HEIGHT_MM', '165' UNION ALL
  SELECT 'CLR-NOC-NHD15-BK', 'MAX_TDP', '280' UNION ALL
  SELECT 'CLR-NOC-NHD15-BK', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-NOC-NHD15-BK', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-NOC-NHD15-BK', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-NOC-NHD15-BK', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-NOC-NHD15-BK', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-TR-AE240-V3', 'COOLER_TYPE', 'AIO_LIQUID' UNION ALL
  SELECT 'CLR-TR-AE240-V3', 'RADIATOR_MM', '240' UNION ALL
  SELECT 'CLR-TR-AE240-V3', 'MAX_TDP', '260' UNION ALL
  SELECT 'CLR-TR-AE240-V3', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-TR-AE240-V3', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-TR-AE240-V3', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-TR-AE240-V3', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-TR-AE240-V3', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-COR-NAUT240', 'COOLER_TYPE', 'AIO_LIQUID' UNION ALL
  SELECT 'CLR-COR-NAUT240', 'RADIATOR_MM', '240' UNION ALL
  SELECT 'CLR-COR-NAUT240', 'MAX_TDP', '280' UNION ALL
  SELECT 'CLR-COR-NAUT240', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-COR-NAUT240', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-COR-NAUT240', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-COR-NAUT240', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-COR-NAUT240', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-TR-FN360-BK', 'COOLER_TYPE', 'AIO_LIQUID' UNION ALL
  SELECT 'CLR-TR-FN360-BK', 'RADIATOR_MM', '360' UNION ALL
  SELECT 'CLR-TR-FN360-BK', 'MAX_TDP', '300' UNION ALL
  SELECT 'CLR-TR-FN360-BK', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-TR-FN360-BK', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-TR-FN360-BK', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-TR-FN360-BK', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-TR-FN360-BK', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-ARC-LF3-360', 'COOLER_TYPE', 'AIO_LIQUID' UNION ALL
  SELECT 'CLR-ARC-LF3-360', 'RADIATOR_MM', '360' UNION ALL
  SELECT 'CLR-ARC-LF3-360', 'MAX_TDP', '320' UNION ALL
  SELECT 'CLR-ARC-LF3-360', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-ARC-LF3-360', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-ARC-LF3-360', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-ARC-LF3-360', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-ARC-LF3-360', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  SELECT 'CLR-NZXT-KR360-RGB', 'COOLER_TYPE', 'AIO_LIQUID' UNION ALL
  SELECT 'CLR-NZXT-KR360-RGB', 'RADIATOR_MM', '360' UNION ALL
  SELECT 'CLR-NZXT-KR360-RGB', 'MAX_TDP', '320' UNION ALL
  SELECT 'CLR-NZXT-KR360-RGB', 'SUPPORTED_SOCKET', 'AM5' UNION ALL
  SELECT 'CLR-NZXT-KR360-RGB', 'SUPPORTED_SOCKET', 'LGA1851' UNION ALL
  SELECT 'CLR-NZXT-KR360-RGB', 'SUPPORTED_SOCKET', 'LGA1700' UNION ALL
  SELECT 'CLR-NZXT-KR360-RGB', 'SUPPORTED_SOCKET', 'AM4' UNION ALL
  SELECT 'CLR-NZXT-KR360-RGB', 'BUILD_ELIGIBLE', 'YES' UNION ALL

  -- ------------------------- MONITOR (10 — BUILD_ELIGIBLE=NO) -------------------------
  SELECT 'MON-MSI-G244FE2', 'SIZE_INCH', '24' UNION ALL
  SELECT 'MON-MSI-G244FE2', 'RESOLUTION', '1920X1080' UNION ALL
  SELECT 'MON-MSI-G244FE2', 'REFRESH_RATE', '180HZ' UNION ALL
  SELECT 'MON-MSI-G244FE2', 'PANEL', 'RAPID_IPS' UNION ALL
  SELECT 'MON-MSI-G244FE2', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-ASU-VG249Q3A', 'SIZE_INCH', '24' UNION ALL
  SELECT 'MON-ASU-VG249Q3A', 'RESOLUTION', '1920X1080' UNION ALL
  SELECT 'MON-ASU-VG249Q3A', 'REFRESH_RATE', '180HZ' UNION ALL
  SELECT 'MON-ASU-VG249Q3A', 'PANEL', 'FAST_IPS' UNION ALL
  SELECT 'MON-ASU-VG249Q3A', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-LG-24GS65F', 'SIZE_INCH', '24' UNION ALL
  SELECT 'MON-LG-24GS65F', 'RESOLUTION', '1920X1080' UNION ALL
  SELECT 'MON-LG-24GS65F', 'REFRESH_RATE', '180HZ' UNION ALL
  SELECT 'MON-LG-24GS65F', 'PANEL', 'IPS' UNION ALL
  SELECT 'MON-LG-24GS65F', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-DEL-U2424H', 'SIZE_INCH', '24' UNION ALL
  SELECT 'MON-DEL-U2424H', 'RESOLUTION', '1920X1080' UNION ALL
  SELECT 'MON-DEL-U2424H', 'REFRESH_RATE', '120HZ' UNION ALL
  SELECT 'MON-DEL-U2424H', 'PANEL', 'IPS' UNION ALL
  SELECT 'MON-DEL-U2424H', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-MSI-G274QPFE2', 'SIZE_INCH', '27' UNION ALL
  SELECT 'MON-MSI-G274QPFE2', 'RESOLUTION', '2560X1440' UNION ALL
  SELECT 'MON-MSI-G274QPFE2', 'REFRESH_RATE', '180HZ' UNION ALL
  SELECT 'MON-MSI-G274QPFE2', 'PANEL', 'RAPID_IPS' UNION ALL
  SELECT 'MON-MSI-G274QPFE2', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-ASU-VG27AQ3A', 'SIZE_INCH', '27' UNION ALL
  SELECT 'MON-ASU-VG27AQ3A', 'RESOLUTION', '2560X1440' UNION ALL
  SELECT 'MON-ASU-VG27AQ3A', 'REFRESH_RATE', '180HZ' UNION ALL
  SELECT 'MON-ASU-VG27AQ3A', 'PANEL', 'FAST_IPS' UNION ALL
  SELECT 'MON-ASU-VG27AQ3A', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-GB-M27Q', 'SIZE_INCH', '27' UNION ALL
  SELECT 'MON-GB-M27Q', 'RESOLUTION', '2560X1440' UNION ALL
  SELECT 'MON-GB-M27Q', 'REFRESH_RATE', '170HZ' UNION ALL
  SELECT 'MON-GB-M27Q', 'PANEL', 'SS_IPS' UNION ALL
  SELECT 'MON-GB-M27Q', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-LG-27GS75QB', 'SIZE_INCH', '27' UNION ALL
  SELECT 'MON-LG-27GS75QB', 'RESOLUTION', '2560X1440' UNION ALL
  SELECT 'MON-LG-27GS75QB', 'REFRESH_RATE', '200HZ' UNION ALL
  SELECT 'MON-LG-27GS75QB', 'PANEL', 'IPS' UNION ALL
  SELECT 'MON-LG-27GS75QB', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-LG-32GS75Q', 'SIZE_INCH', '31.5' UNION ALL
  SELECT 'MON-LG-32GS75Q', 'RESOLUTION', '2560X1440' UNION ALL
  SELECT 'MON-LG-32GS75Q', 'REFRESH_RATE', '180HZ' UNION ALL
  SELECT 'MON-LG-32GS75Q', 'PANEL', 'IPS' UNION ALL
  SELECT 'MON-LG-32GS75Q', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'MON-DEL-U2724D', 'SIZE_INCH', '27' UNION ALL
  SELECT 'MON-DEL-U2724D', 'RESOLUTION', '2560X1440' UNION ALL
  SELECT 'MON-DEL-U2724D', 'REFRESH_RATE', '120HZ' UNION ALL
  SELECT 'MON-DEL-U2724D', 'PANEL', 'IPS_BLACK' UNION ALL
  SELECT 'MON-DEL-U2724D', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  -- ------------------------- ACCESSORY (10 — BUILD_ELIGIBLE=NO) -------------------------
  SELECT 'ACC-AULA-F75-BK', 'LAYOUT', '75_PERCENT' UNION ALL
  SELECT 'ACC-AULA-F75-BK', 'CONNECTION', '3_MODE_WIRELESS' UNION ALL
  SELECT 'ACC-AULA-F75-BK', 'SWITCH', 'REAPER_LINEAR' UNION ALL
  SELECT 'ACC-AULA-F75-BK', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-KEY-K2PRO', 'LAYOUT', '75_PERCENT' UNION ALL
  SELECT 'ACC-KEY-K2PRO', 'CONNECTION', 'BLUETOOTH_USBC' UNION ALL
  SELECT 'ACC-KEY-K2PRO', 'SWITCH', 'KEYCHRON_K_PRO' UNION ALL
  SELECT 'ACC-KEY-K2PRO', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-KEY-K8PRO', 'LAYOUT', 'TKL_80' UNION ALL
  SELECT 'ACC-KEY-K8PRO', 'CONNECTION', 'BLUETOOTH_USBC' UNION ALL
  SELECT 'ACC-KEY-K8PRO', 'SWITCH', 'KEYCHRON_K_PRO' UNION ALL
  SELECT 'ACC-KEY-K8PRO', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-LOG-GPROXTKL', 'LAYOUT', 'TKL_80' UNION ALL
  SELECT 'ACC-LOG-GPROXTKL', 'CONNECTION', 'LIGHTSPEED_WIRELESS' UNION ALL
  SELECT 'ACC-LOG-GPROXTKL', 'SWITCH', 'GX_TACTILE' UNION ALL
  SELECT 'ACC-LOG-GPROXTKL', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-LOG-G102-BK', 'CONNECTION', 'USB_WIRED' UNION ALL
  SELECT 'ACC-LOG-G102-BK', 'WEIGHT_G', '85' UNION ALL
  SELECT 'ACC-LOG-G102-BK', 'SENSOR', '8000_DPI' UNION ALL
  SELECT 'ACC-LOG-G102-BK', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-LOG-G304-BK', 'CONNECTION', 'LIGHTSPEED_2_4GHZ' UNION ALL
  SELECT 'ACC-LOG-G304-BK', 'WEIGHT_G', '99' UNION ALL
  SELECT 'ACC-LOG-G304-BK', 'SENSOR', 'HERO_12K' UNION ALL
  SELECT 'ACC-LOG-G304-BK', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-RAZ-DAV3', 'CONNECTION', 'USB_WIRED_8KHZ' UNION ALL
  SELECT 'ACC-RAZ-DAV3', 'WEIGHT_G', '59' UNION ALL
  SELECT 'ACC-RAZ-DAV3', 'SENSOR', 'FOCUS_PRO_30K' UNION ALL
  SELECT 'ACC-RAZ-DAV3', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-LOG-GPXSL2', 'CONNECTION', 'LIGHTSPEED_WIRELESS' UNION ALL
  SELECT 'ACC-LOG-GPXSL2', 'WEIGHT_G', '60' UNION ALL
  SELECT 'ACC-LOG-GPXSL2', 'SENSOR', 'HERO_2_44K' UNION ALL
  SELECT 'ACC-LOG-GPXSL2', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-LOG-GPROX2-HS', 'CONNECTION', 'LIGHTSPEED_BT_3_5MM' UNION ALL
  SELECT 'ACC-LOG-GPROX2-HS', 'DRIVER', 'GRAPHENE_50MM' UNION ALL
  SELECT 'ACC-LOG-GPROX2-HS', 'BUILD_ELIGIBLE', 'NO' UNION ALL

  SELECT 'ACC-COR-MM300P', 'SIZE', '930X300X3MM' UNION ALL
  SELECT 'ACC-COR-MM300P', 'MATERIAL', 'WATER_RESISTANT_CLOTH' UNION ALL
  SELECT 'ACC-COR-MM300P', 'BUILD_ELIGIBLE', 'NO'
) s ON p.sku = s.sku
ON DUPLICATE KEY UPDATE spec_value = VALUES(spec_value);

SET FOREIGN_KEY_CHECKS = 1;
