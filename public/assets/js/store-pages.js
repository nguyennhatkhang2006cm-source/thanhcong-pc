/* Toàn bộ trang dành cho Khách hàng & Gợi ý tương thích tự động */
window.StorePages = (() => {
  const { esc, vnd, assetUrl, ORDER_STATUS, PAY_METHOD, PAY_STATUS, SHIP_METHOD, specLabel, specDisplayVal, formatDateTime, stars, icons, toast, openModal, buildVietQrInfo, renderBankQrBox, renderVatInfoBlock, openPrintableInvoice } = window.Utils;
  const { productCard, isAdmin } = window.Components;

  // -----------------------------------------------------------------
  // 2.1 TRANG CHỦ
  // -----------------------------------------------------------------
  async function home(main) {
    const [homeRes, coupRes] = await Promise.all([
      window.Api.get('api/home'),
      window.Api.get('api/coupons').catch(() => ({ data: [] })),
    ]);
    const { categories = [], featured = [], newest = [], bestsellers = [], recommended = [], banners = {} } = homeRes.data || {};
    const coupons = coupRes.data || [];

    const fallbackSlides = [
      {
        badge_text: 'Tin học Thành Công • Chính hãng 100%',
        title: 'Nâng cấp PC chuẩn xác với gợi ý tương thích tự động',
        subtitle: 'Hệ thống linh kiện CPU, Mainboard, RAM, VGA, SSD, Nguồn & Case chuẩn hóa thông số.',
        image_url: 'assets/images/banners/hero-pc.jpg',
        overlay_theme: 'dark',
        cta_primary_text: 'Mua sắm linh kiện',
        cta_primary_link: 'san-pham',
        cta_secondary_text: 'Build PC theo ngân sách',
        cta_secondary_link: 'build-pc',
      },
    ];
    const heroSlides = (banners.hero_slides && banners.hero_slides.length) ? banners.hero_slides : fallbackSlides;
    const heroSides = banners.hero_sides || [];
    const midBanner = (banners.mid_banners && banners.mid_banners.length) ? banners.mid_banners[0] : {
      title: 'Chưa biết phối linh kiện sao cho tương thích?',
      subtitle: 'Chỉ cần nhập ngân sách (VD: 25.000.000₫) và chọn nền tảng Intel LGA1700 / AMD AM4 / AM5. Hệ thống tự động đề xuất bộ 8 linh kiện khớp chuẩn 100% còn hàng trong kho.',
      cta_primary_text: 'Xây dựng cấu hình ngay',
      cta_primary_link: 'build-pc',
    };

    const emptyProductsCard = `
      <div class="empty-state" style="grid-column:1 / -1">
        <h3>Chưa có sản phẩm nào trong cửa hàng</h3>
        <p>Hệ thống đang ở trạng thái danh mục sạch. Quản trị viên có thể thêm linh kiện mới tại Trang quản trị để bán hàng ngay.</p>
        <a href="${isAdmin() ? 'admin/products' : 'san-pham'}" class="btn btn-primary" data-link>${isAdmin() ? 'Thêm sản phẩm ngay' : 'Xem danh mục linh kiện'}</a>
      </div>`;

    main.innerHTML = `
      <section class="hero-section">
        <div class="container hero-grid" ${heroSides.length ? '' : 'style="grid-template-columns:1fr"'}>
          <div class="hero-carousel" id="hero-carousel">
            ${heroSlides.map((b, i) => `
              <div class="hero-slide ${i === 0 ? 'active' : ''}">
                <img src="${esc(assetUrl(b.image_url || 'assets/images/banners/hero-pc.jpg'))}" alt="${esc(b.title)}">
                <div class="hero-overlay ${b.overlay_theme === 'light-side' ? 'light-side' : ''}"></div>
                <div class="hero-content">
                  ${b.badge_text ? `<span class="hero-kicker">${esc(b.badge_text)}</span>` : ''}
                  ${i === 0 ? `<h1>${esc(b.title)}</h1>` : `<h2>${esc(b.title)}</h2>`}
                  ${b.subtitle ? `<p>${esc(b.subtitle)}</p>` : ''}
                  <div class="hero-cta-row">
                    ${b.cta_primary_text ? `<a href="${esc(b.cta_primary_link || 'san-pham')}" class="btn btn-primary btn-lg" data-link>${esc(b.cta_primary_text)}</a>` : ''}
                    ${b.cta_secondary_text ? `<a href="${esc(b.cta_secondary_link || 'build-pc')}" class="btn btn-outline btn-lg" data-link style="background:rgba(255,255,255,0.08);color:#fff;border-color:rgba(255,255,255,0.28)">${esc(b.cta_secondary_text)}</a>` : ''}
                  </div>
                </div>
              </div>`).join('')}
            ${heroSlides.length > 1 ? `
              <div class="hero-dots">
                ${heroSlides.map((_, i) => `<button type="button" class="hero-dot ${i === 0 ? 'active' : ''}" data-slide="${i}" aria-label="Slide ${i + 1}"></button>`).join('')}
              </div>` : ''}
          </div>
          ${heroSides.length ? `
          <div class="hero-side-stack">
            ${heroSides.map((s) => {
              const isDark = s.overlay_theme === 'dark';
              const badgeCls = s.badge_variant === 'success' ? 'badge-success' : (s.badge_variant === 'warning' ? 'badge-warning' : 'badge-primary');
              return `
                <a href="${esc(s.cta_primary_link || 'san-pham')}" class="side-promo ${isDark ? 'dark' : ''}" data-link>
                  <div>
                    ${s.badge_text ? `<span class="badge ${badgeCls}">${esc(s.badge_text)}</span>` : ''}
                    <h3>${esc(s.title)}</h3>
                    ${s.subtitle ? `<p>${esc(s.subtitle)}</p>` : ''}
                  </div>
                  ${s.cta_primary_text ? `<span style="color:${isDark ? '#60A5FA' : 'var(--primary)'};font-weight:700;font-size:13.5px">${esc(s.cta_primary_text)}</span>` : ''}
                </a>`;
            }).join('')}
          </div>` : ''}
        </div>
        ${isAdmin() ? `
          <div class="container" style="margin-top:10px;display:flex;justify-content:flex-end">
            <a href="admin/banners" class="btn btn-soft btn-sm" data-link>${icons.spark}Quản lý Banner & Gợi ý sản phẩm</a>
          </div>` : ''}
      </section>

      <div class="container">
        <div class="trust-strip">
          <div class="trust-card"><div class="trust-icon">${icons.shield}</div><div><strong>Chính hãng 100%</strong><span>Bảo hành 12–120 tháng</span></div></div>
          <div class="trust-card"><div class="trust-icon">${icons.cpu}</div><div><strong>Khớp chuẩn kỹ thuật</strong><span>Tự động lọc socket & nguồn</span></div></div>
          <div class="trust-card"><div class="trust-icon">${icons.truck}</div><div><strong>Giao nhanh toàn quốc</strong><span>Miễn phí đơn từ 3 triệu</span></div></div>
          <div class="trust-card"><div class="trust-icon">${icons.refresh}</div><div><strong>Đổi mới 30 ngày</strong><span>Lỗi nhà sản xuất 1 đổi 1</span></div></div>
        </div>

        <section class="section">
          <div class="section-head">
            <div><h2>Danh mục linh kiện</h2><p>Chọn nhóm thiết bị để duyệt và lọc nhanh theo thương hiệu, khoảng giá</p></div>
            <a href="san-pham" class="btn btn-outline btn-sm" data-link>Xem tất cả →</a>
          </div>
          <div class="cat-grid">
            ${categories.map((c) => `
              <a href="san-pham?category=${encodeURIComponent(c.slug)}" class="cat-tile" data-link>
                <div class="cat-thumb"><img src="${esc(assetUrl(c.image_url))}" alt="${esc(c.name)}"></div>
                <div class="cat-meta">
                  <strong>${esc(c.name.split('(')[0].trim())}</strong>
                  <span>${c.product_count || 0} sản phẩm</span>
                </div>
              </a>`).join('')}
          </div>
        </section>

        ${coupons.length ? `
        <section class="section">
          <div class="section-head">
            <div><h2>Mã giảm giá đang áp dụng</h2><p>Sao chép và nhập tại trang Thanh toán để tiết kiệm thêm</p></div>
          </div>
          <div class="coupon-grid">
            ${coupons.slice(0, 3).map((cp) => `
              <div class="coupon-card">
                <div>
                  <div class="coupon-code">${esc(cp.code)}</div>
                  <p>${esc(cp.description)}</p>
                </div>
                <button type="button" class="btn btn-soft btn-sm" data-copy="${esc(cp.code)}">Sao chép</button>
              </div>`).join('')}
          </div>
        </section>` : ''}

        <section class="section">
          <div class="section-head">
            <div><h2>Linh kiện nổi bật & Gợi ý</h2><p>Các mã sản phẩm được tuyển chọn và gợi ý tại Thành Công PC</p></div>
            <div class="tabs" id="home-prod-tabs">
              <button type="button" class="tab-btn active" data-tab="featured">Gợi ý nổi bật</button>
              <button type="button" class="tab-btn" data-tab="newest">Mới về</button>
              <button type="button" class="tab-btn" data-tab="bestsellers">Bán chạy</button>
            </div>
          </div>
          <div class="product-grid" id="home-prod-grid">${featured.length ? featured.map(productCard).join('') : emptyProductsCard}</div>
        </section>

        ${recommended.length ? `
        <section class="section">
          <div class="section-head">
            <div><h2>Gợi ý sản phẩm dành cho bạn</h2><p>Cấu hình & linh kiện được Quản trị viên đề xuất nổi bật theo nhu cầu</p></div>
            <a href="san-pham" class="btn btn-outline btn-sm" data-link>Xem thêm linh kiện →</a>
          </div>
          <div class="product-grid">${recommended.slice(0, 8).map(productCard).join('')}</div>
        </section>` : ''}

        ${midBanner ? `
        <section class="builder-banner">
          <div>
            <h2>${esc(midBanner.title)}</h2>
            ${midBanner.subtitle ? `<p>${esc(midBanner.subtitle)}</p>` : ''}
          </div>
          ${midBanner.cta_primary_text ? `<a href="${esc(midBanner.cta_primary_link || 'build-pc')}" class="btn btn-primary btn-lg" data-link>${icons.spark}${esc(midBanner.cta_primary_text)}</a>` : ''}
        </section>` : ''}

        <section class="section">
          <div class="section-head">
            <div><h2>Sản phẩm bán chạy</h2><p>Hiệu năng tối ưu trên giá thành, sẵn kho giao ngay</p></div>
            <a href="san-pham?sort=bestseller" class="btn btn-outline btn-sm" data-link>Xem bảng xếp hạng →</a>
          </div>
          <div class="product-grid">${bestsellers.length ? bestsellers.slice(0, 4).map(productCard).join('') : emptyProductsCard}</div>
        </section>
      </div>
    `;

    // Carousel rotation
    const slides = main.querySelectorAll('.hero-slide');
    const dots = main.querySelectorAll('.hero-dot');
    let cur = 0;
    const setSlide = (idx) => {
      cur = idx;
      slides.forEach((s, i) => s.classList.toggle('active', i === idx));
      dots.forEach((d, i) => d.classList.toggle('active', i === idx));
    };
    dots.forEach((d) => { d.onclick = () => setSlide(Number(d.dataset.slide)); });
    if (slides.length > 1) {
      const timer = setInterval(() => {
        if (!document.getElementById('hero-carousel')) { clearInterval(timer); return; }
        setSlide((cur + 1) % slides.length);
      }, 6000);
    }

    // Home product tabs
    const mapData = { featured, newest, bestsellers };
    main.querySelectorAll('#home-prod-tabs .tab-btn').forEach((btn) => {
      btn.onclick = () => {
        main.querySelectorAll('#home-prod-tabs .tab-btn').forEach((b) => b.classList.remove('active'));
        btn.classList.add('active');
        const arr = mapData[btn.dataset.tab] || [];
        document.getElementById('home-prod-grid').innerHTML = arr.length ? arr.map(productCard).join('') : emptyProductsCard;
      };
    });

    // Copy coupon
    main.querySelectorAll('[data-copy]').forEach((btn) => {
      btn.onclick = async () => {
        try { await navigator.clipboard.writeText(btn.dataset.copy); toast(`Đã sao chép mã ${btn.dataset.copy}!`, 'success'); }
        catch (_) { toast(`Mã giảm giá: ${btn.dataset.copy}`, 'info'); }
      };
    });
  }

  // -----------------------------------------------------------------
  // 2.3 & 2.4 DANH MỤC, TÌM KIẾM, LỌC & SẮP XẾP
  // -----------------------------------------------------------------
  async function catalog(main) {
    const sp = new URLSearchParams(window.location.search);
    const params = {
      q: sp.get('q') || '',
      category: sp.get('category') || '',
      brand: sp.get('brand') || '',
      min_price: sp.get('min_price') || '',
      max_price: sp.get('max_price') || '',
      sort: sp.get('sort') || 'popular',
      in_stock: sp.get('in_stock') || '',
      sale_only: sp.get('sale_only') || '',
      page: sp.get('page') || '1',
      limit: '12',
    };
    const qs = new URLSearchParams(Object.entries(params).filter(([,v]) => v !== '')).toString();
    const res = await window.Api.get(`api/products?${qs}`);
    const { items = [], brands = [], pagination = { page: 1, total: 0, total_pages: 1 } } = res.data || {};
    const cats = window.AppState.categories || [];
    const activeCat = cats.find((c) => c.slug === params.category || String(c.category_id) === params.category);

    const pushFilters = (patch) => {
      const next = { ...params, ...patch };
      if (!('page' in patch)) next.page = '1';
      const nqs = new URLSearchParams(Object.entries(next).filter(([,v]) => v !== '')).toString();
      window.App.navigate(nqs ? `san-pham?${nqs}` : 'san-pham');
    };

    main.innerHTML = `
      <div class="container">
        <div class="page-header">
          <div class="breadcrumbs"><a href="./" data-link>Trang chủ</a><span>/</span><span>${esc(activeCat ? activeCat.name : 'Tất cả linh kiện')}</span></div>
          <h1 class="page-title">${esc(params.q ? `Kết quả tìm kiếm: "${params.q}"` : (activeCat ? activeCat.name : 'Danh mục linh kiện máy tính'))}</h1>
        </div>
        <div class="catalog-layout">
          <aside class="filter-panel">
            <h3>Bộ lọc sản phẩm <button type="button" class="btn btn-ghost btn-sm" id="btn-clear-filter">Đặt lại</button></h3>
            <form id="filter-form">
              <div class="field"><label>Tìm theo tên / mã SKU</label><input class="input" name="q" value="${esc(params.q)}" placeholder="VD: B760, RTX 4070..."></div>
              <div class="filter-group">
                <div class="filter-group-title">Danh mục</div>
                <select class="select" name="category">
                  <option value="">Tất cả danh mục</option>
                  ${cats.map((c) => `<option value="${esc(c.slug)}" ${params.category === c.slug ? 'selected' : ''}>${esc(c.name)}</option>`).join('')}
                </select>
              </div>
              <div class="filter-group">
                <div class="filter-group-title">Thương hiệu</div>
                <select class="select" name="brand">
                  <option value="">Tất cả thương hiệu</option>
                  ${brands.map((b) => `<option value="${esc(b)}" ${params.brand === b ? 'selected' : ''}>${esc(b)}</option>`).join('')}
                </select>
              </div>
              <div class="filter-group">
                <div class="filter-group-title">Khoảng giá (VNĐ)</div>
                <div class="form-grid-2">
                  <input class="input" type="number" name="min_price" min="0" step="100000" placeholder="Từ" value="${esc(params.min_price)}">
                  <input class="input" type="number" name="max_price" min="0" step="100000" placeholder="Đến" value="${esc(params.max_price)}">
                </div>
                <div style="display:flex;gap:5px;flex-wrap:wrap;margin-top:8px">
                  <button type="button" class="btn btn-ghost btn-sm" data-range="0-3000000">&lt; 3tr</button>
                  <button type="button" class="btn btn-ghost btn-sm" data-range="3000000-7000000">3–7tr</button>
                  <button type="button" class="btn btn-ghost btn-sm" data-range="7000000-15000000">7–15tr</button>
                  <button type="button" class="btn btn-ghost btn-sm" data-range="15000000-">&gt; 15tr</button>
                </div>
              </div>
              <div class="filter-group">
                <label style="display:flex;align-items:center;gap:8px;margin-bottom:8px;cursor:pointer"><input type="checkbox" name="in_stock" value="1" ${params.in_stock ? 'checked' : ''}> Chỉ hiện sản phẩm còn hàng</label>
                <label style="display:flex;align-items:center;gap:8px;cursor:pointer"><input type="checkbox" name="sale_only" value="1" ${params.sale_only ? 'checked' : ''}> Đang giảm giá khuyến mãi</label>
              </div>
              <button type="submit" class="btn btn-primary btn-block" style="margin-top:14px">Áp dụng bộ lọc</button>
            </form>
          </aside>

          <div>
            <div class="catalog-toolbar">
              <div class="product-grid-count">Hiển thị <strong>${items.length}</strong> / <strong>${pagination.total}</strong> sản phẩm</div>
              <div style="display:flex;align-items:center;gap:8px">
                <span style="font-size:13px;color:var(--muted)">Sắp xếp:</span>
                <select class="select" id="sort-select" style="width:auto;min-width:170px">
                  <option value="popular" ${params.sort === 'popular' ? 'selected' : ''}>Phổ biến nhất</option>
                  <option value="price_asc" ${params.sort === 'price_asc' ? 'selected' : ''}>Giá thấp → cao</option>
                  <option value="price_desc" ${params.sort === 'price_desc' ? 'selected' : ''}>Giá cao → thấp</option>
                  <option value="newest" ${params.sort === 'newest' ? 'selected' : ''}>Mới nhất</option>
                  <option value="bestseller" ${params.sort === 'bestseller' ? 'selected' : ''}>Bán chạy nhất</option>
                </select>
              </div>
            </div>
            ${items.length
              ? `<div class="product-grid" style="grid-template-columns:repeat(3,minmax(0,1fr))" id="catalog-grid">${items.map(productCard).join('')}</div>`
              : `<div class="empty-state"><h3>Không tìm thấy sản phẩm phù hợp</h3><p>Thử nới lỏng bộ lọc giá, đổi thương hiệu hoặc tìm từ khóa khác.</p><button type="button" class="btn btn-primary" id="btn-reset-empty">Xem tất cả linh kiện</button></div>`}

            ${pagination.total_pages > 1 ? `
              <div class="pagination">
                ${Array.from({ length: pagination.total_pages }, (_, i) => i + 1).map((pg) =>
                  `<button type="button" class="page-btn ${pg === pagination.page ? 'active' : ''}" data-page="${pg}">${pg}</button>`
                ).join('')}
              </div>` : ''}
          </div>
        </div>
      </div>`;

    const adjustCols = () => {
      const g = document.getElementById('catalog-grid');
      if (!g) return;
      g.style.gridTemplateColumns = window.innerWidth <= 600 ? 'repeat(2,minmax(0,1fr))' : 'repeat(3,minmax(0,1fr))';
    };
    adjustCols();

    main.querySelector('#filter-form').onsubmit = (e) => {
      e.preventDefault();
      const fd = new FormData(e.target);
      pushFilters({
        q: fd.get('q').trim(),
        category: fd.get('category'),
        brand: fd.get('brand'),
        min_price: fd.get('min_price'),
        max_price: fd.get('max_price'),
        in_stock: fd.get('in_stock') ? '1' : '',
        sale_only: fd.get('sale_only') ? '1' : '',
      });
    };
    main.querySelector('#sort-select').onchange = (e) => pushFilters({ sort: e.target.value });
    main.querySelector('#btn-clear-filter').onclick = () => window.App.navigate('san-pham');
    const re = main.querySelector('#btn-reset-empty');
    if (re) re.onclick = () => window.App.navigate('san-pham');
    main.querySelectorAll('[data-range]').forEach((b) => {
      b.onclick = () => { const [mn, mx] = b.dataset.range.split('-'); pushFilters({ min_price: mn || '', max_price: mx || '' }); };
    });
    main.querySelectorAll('[data-page]').forEach((b) => {
      b.onclick = () => pushFilters({ page: b.dataset.page });
    });
  }

  // -----------------------------------------------------------------
  // 2.5 CHI TIẾT SẢN PHẨM + MỤC 3: GỢI Ý LINH KIỆN TƯƠNG THÍCH TỰ ĐỘNG
  // -----------------------------------------------------------------
  async function productDetail(main, slugOrId) {
    const res = await window.Api.get(`api/products/${encodeURIComponent(slugOrId)}`);
    const p = res.data;
    const admin = isAdmin();
    const images = p.images && p.images.length ? p.images : [{ image_url: p.image_url, alt_text: p.name }];
    const compatGroups = p.compatible_groups || [];
    const compared = window.AppState.compareIds.includes(p.product_id);

    const renderCompatItems = (group) => `
      <div class="compat-grid">
        ${group.items.map((it) => `
          <div class="compat-card">
            <a href="san-pham/${encodeURIComponent(it.slug)}" class="compat-thumb" data-link>
              <img src="${esc(assetUrl(it.image_url))}" alt="${esc(it.name)}">
            </a>
            <div class="compat-body">
              <span class="compat-match-pill">${icons.check}${esc(it.match_label)}</span>
              <a href="san-pham/${encodeURIComponent(it.slug)}" class="compat-name" data-link>${esc(it.name)}</a>
              <div class="compat-foot">
                <div>
                  <strong class="tabular" style="font-size:15px;color:var(--obsidian)">${vnd(it.effective_price)}</strong>
                  <div style="font-size:11.5px;color:var(--success)">Còn ${it.stock} sp</div>
                </div>
                ${admin
                  ? `<a href="san-pham/${encodeURIComponent(it.slug)}" class="btn btn-soft btn-sm" data-link>Chi tiết</a>`
                  : `<button type="button" class="btn btn-primary btn-sm" data-action="add-cart" data-id="${it.product_id}">${icons.cart}Thêm nhanh</button>`}
              </div>
            </div>
          </div>`).join('')}
      </div>
      ${admin ? `<div style="margin-top:12px;font-size:12px;color:var(--muted)">Quy tắc DB đang áp dụng: <span class="mono">${esc(group.rule_summary)}</span> • <a href="admin/rules" style="color:var(--primary);font-weight:600" data-link>Chỉnh sửa quy tắc tương thích</a></div>` : ''}
    `;

    main.innerHTML = `
      <div class="container">
        <div class="page-header">
          <div class="breadcrumbs">
            <a href="./" data-link>Trang chủ</a><span>/</span>
            <a href="san-pham?category=${encodeURIComponent(p.category_slug)}" data-link>${esc(p.category_name)}</a><span>/</span>
            <span>${esc(p.sku)}</span>
          </div>
        </div>

        <section class="detail-card">
          <div>
            <div class="gallery-main"><img id="main-prod-img" src="${esc(assetUrl(images[0].image_url))}" alt="${esc(p.name)}"></div>
            <div class="gallery-thumbs">
              ${images.map((im, idx) => `
                <button type="button" class="thumb-btn ${idx === 0 ? 'active' : ''}" data-img="${esc(assetUrl(im.image_url))}">
                  <img src="${esc(assetUrl(im.image_url))}" alt="${esc(im.alt_text || p.name)}">
                </button>`).join('')}
            </div>
          </div>
          <div class="detail-info">
            <div style="display:flex;gap:8px;flex-wrap:wrap;align-items:center">
              <span class="badge badge-primary">${esc(p.brand)}</span>
              <span class="badge badge-neutral mono">${esc(p.sku)}</span>
              ${p.discount_percent > 0 ? `<span class="badge badge-danger">Giảm ${p.discount_percent}%</span>` : ''}
            </div>
            <h1>${esc(p.name)}</h1>
            <div class="detail-meta-bar">
              <span><span class="stars">${stars(p.rating_avg)}</span> <strong>${p.rating_avg.toFixed(1)}</strong> (${p.review_count} đánh giá)</span>
              <span>Đã bán: <strong>${p.sold_count}</strong></span>
              <span>Tình trạng: ${p.stock > 0 ? `<strong style="color:var(--success)">Còn ${p.stock} sản phẩm</strong>` : `<strong style="color:var(--danger)">Tạm hết hàng</strong>`}</span>
            </div>
            <div class="detail-price-box">
              <span class="detail-price">${vnd(p.effective_price)}</span>
              ${p.sale_price ? `<span class="detail-price-old">${vnd(p.price)}</span>` : ''}
            </div>
            <p style="margin:0 0 14px;color:var(--text-secondary)">${esc(p.short_description || p.description)}</p>

            ${!admin ? `
              <div class="detail-actions">
                <div class="qty-box">
                  <button type="button" id="qty-dec">−</button>
                  <input type="number" id="qty-val" value="1" min="1" max="${Math.max(1, p.stock)}">
                  <button type="button" id="qty-inc">+</button>
                </div>
                <button type="button" class="btn btn-primary btn-lg" id="btn-detail-add" ${p.stock <= 0 ? 'disabled' : ''}>${icons.cart}Thêm vào giỏ hàng</button>
                <button type="button" class="icon-btn ${p.is_favorite ? 'active' : ''}" data-action="fav" data-id="${p.product_id}" title="Lưu yêu thích">${p.is_favorite ? icons.heartFill : icons.heart}</button>
                <button type="button" class="icon-btn ${compared ? 'active' : ''}" data-action="compare" data-id="${p.product_id}" title="So sánh">${icons.compare}</button>
              </div>
            ` : `
              <div class="badge badge-dark" style="padding:10px 14px;margin:14px 0">Chế độ Quản trị viên: chỉ xem sản phẩm & quy tắc (không đặt hàng). <a href="admin/products" data-link style="color:#93C5FD;margin-left:8px;text-decoration:underline">Quản lý sản phẩm →</a></div>
            `}

            <div class="info-kv-grid">
              <div class="info-kv"><span>Thương hiệu</span><strong>${esc(p.brand)}</strong></div>
              <div class="info-kv"><span>Xuất xứ</span><strong>${esc(p.origin || 'Chính hãng')}</strong></div>
              <div class="info-kv"><span>Bảo hành</span><strong>${p.warranty_months} tháng chính hãng</strong></div>
              <div class="info-kv"><span>Danh mục</span><strong>${esc(p.category_name)}</strong></div>
            </div>
            ${p.requires_discrete_gpu ? `
              <div style="margin-top:14px;padding:12px 14px;border-radius:10px;background:#FFFBEB;border:1px solid #FDE68A;color:#92400E;font-size:13px;line-height:1.5">
                <strong>Lưu ý kỹ thuật (không có iGPU):</strong> Vi xử lý này không tích hợp đồ họa tích hợp — <strong>bắt buộc phải lắp kèm card màn hình (VGA rời)</strong> khi build PC để xuất hình.
              </div>` : ''}
            ${p.is_build_eligible === false ? `
              <div style="margin-top:14px;padding:12px 14px;border-radius:10px;background:var(--surface-alt);border:1px solid var(--border);color:var(--text-secondary);font-size:13px;line-height:1.5">
                <strong>Thông tin tham khảo:</strong> Đây là dòng chip ARM / SoC tích hợp (Apple Silicon / Qualcomm) để trưng bày tham khảo, không ghép lắp với mainboard PC Desktop trong công cụ <em>Build PC</em>.
              </div>` : ''}
          </div>
        </section>

        <!-- KHU VỰC BẮT BUỘC: LINH KIỆN TƯƠNG THÍCH TỰ ĐỘNG -->
        <section class="compat-section" id="compat-section">
          <div class="compat-head">
            <div>
              <h2><span class="compat-icon">${icons.spark}</span>Linh kiện tương thích gợi ý</h2>
              <p style="margin:6px 0 0;color:var(--muted);font-size:13.5px">Hệ thống tự động đối chiếu thông số kỹ thuật chuẩn hóa (chỉ hiển thị sản phẩm đang còn hàng trong kho).</p>
            </div>
            <a href="build-pc" class="btn btn-soft btn-sm" data-link>Phối trọn bộ theo ngân sách →</a>
          </div>
          ${p.is_build_eligible === false ? `
            <div style="padding:18px;border-radius:10px;background:var(--surface-alt);color:var(--muted)">
              Chip kiến trúc ARM / SoC tích hợp (<strong>${esc(p.name)}</strong>) không sử dụng chuẩn socket bo mạch chủ rời desktop nên được loại trừ khỏi gợi ý ghép linh kiện PC tự lắp.
            </div>
          ` : (compatGroups.length ? `
            <div class="tabs" id="compat-tabs">
              ${compatGroups.map((g, i) => `
                <button type="button" class="tab-btn ${i === 0 ? 'active' : ''}" data-idx="${i}">
                  ${esc(g.category_name.split('(')[0].trim())} (${g.count})
                </button>`).join('')}
            </div>
            <div id="compat-tab-body">${renderCompatItems(compatGroups[0])}</div>
          ` : `
            <div style="padding:18px;border-radius:10px;background:var(--surface-alt);color:var(--muted)">
              Chưa có linh kiện tương thích còn hàng khớp chuẩn kỹ thuật cho sản phẩm <strong>${esc(p.name)}</strong> (hoặc đây là thiết bị ngoại vi độc lập).
            </div>
          `)}
        </section>

        <div class="detail-split">
          <div class="panel">
            <h2>Mô tả chi tiết</h2>
            <p style="white-space:pre-line;color:var(--text-secondary);line-height:1.75;margin:0">${esc(p.description || p.short_description)}</p>
          </div>
          <div class="panel">
            <h2>Bảng thông số kỹ thuật chuẩn hóa</h2>
            <table class="spec-table">
              <tbody>
                <tr><th>Mã sản phẩm (SKU)</th><td class="mono">${esc(p.sku)}</td></tr>
                <tr><th>Thương hiệu</th><td>${esc(p.brand)}</td></tr>
                <tr><th>Xuất xứ</th><td>${esc(p.origin || 'Chính hãng')}</td></tr>
                <tr><th>Bảo hành</th><td>${p.warranty_months} tháng</td></tr>
                ${(p.specs || []).map((s) => `
                  <tr><th>${esc(specLabel(s.spec_key))}</th><td>${esc(specDisplayVal(s.spec_key, s.spec_value))}</td></tr>
                `).join('')}
              </tbody>
            </table>
          </div>
        </div>

        <section class="panel" id="reviews-section">
          <h2>Đánh giá & nhận xét khách hàng (${p.reviews.length})</h2>
          ${window.AppState.user && !admin ? `
            <form id="review-form" style="background:var(--surface-alt);padding:18px;border-radius:12px;margin-bottom:20px;border:1px solid var(--border)">
              <div class="form-grid-2">
                <div class="field">
                  <label>Chọn mức đánh giá</label>
                  <select class="select" name="rating">
                    <option value="5">★★★★★ — Tuyệt vời (5 sao)</option>
                    <option value="4">★★★★☆ — Hài lòng (4 sao)</option>
                    <option value="3">★★★☆☆ — Bình thường (3 sao)</option>
                    <option value="2">★★☆☆☆ — Chưa tốt (2 sao)</option>
                    <option value="1">★☆☆☆☆ — Rất tệ (1 sao)</option>
                  </select>
                </div>
              </div>
              <div class="field">
                <label>Nhận xét của bạn</label>
                <textarea class="textarea" name="comment" placeholder="Chia sẻ trải nghiệm thực tế về hiệu năng, độ ổn định, đóng gói..." required></textarea>
              </div>
              <button type="submit" class="btn btn-primary">Gửi đánh giá</button>
            </form>
          ` : admin
            ? `<p style="color:var(--muted);font-size:13px;margin-bottom:16px">Tài khoản Quản trị viên chỉ xem đánh giá, không gửi nhận xét như khách hàng.</p>`
            : `<p style="color:var(--muted);font-size:13.5px;margin-bottom:16px"><a href="dang-nhap" style="color:var(--primary);font-weight:600" data-link>Đăng nhập</a> bằng tài khoản khách hàng để gửi đánh giá sản phẩm.</p>`}

          <div id="reviews-list">
            ${p.reviews.length
              ? p.reviews.map((rv) => `
                <div class="review-item">
                  <div class="review-head">
                    <div><strong>${esc(rv.author_name)}</strong> <span class="stars" style="margin-left:8px">${stars(rv.rating)}</span></div>
                    <span style="font-size:12px;color:var(--muted)">${esc(formatDateTime(rv.created_at))}</span>
                  </div>
                  <p style="margin:0;color:var(--text-secondary)">${esc(rv.comment)}</p>
                </div>`).join('')
              : `<p style="color:var(--muted)">Chưa có đánh giá nào cho sản phẩm này.</p>`}
          </div>
        </section>
      </div>`;

    // Gallery switcher
    main.querySelectorAll('.thumb-btn').forEach((btn) => {
      btn.onclick = () => {
        main.querySelector('#main-prod-img').src = btn.dataset.img;
        main.querySelectorAll('.thumb-btn').forEach((b) => b.classList.remove('active'));
        btn.classList.add('active');
      };
    });

    // Qty & add cart
    const qtyInput = main.querySelector('#qty-val');
    if (qtyInput) {
      main.querySelector('#qty-dec').onclick = () => { qtyInput.value = Math.max(1, Number(qtyInput.value) - 1); };
      main.querySelector('#qty-inc').onclick = () => { qtyInput.value = Math.min(Math.max(1, p.stock), Number(qtyInput.value) + 1); };
      main.querySelector('#btn-detail-add').onclick = () => window.App.handleAddCart(p.product_id, Number(qtyInput.value));
    }

    // Compat tabs
    main.querySelectorAll('#compat-tabs .tab-btn').forEach((btn) => {
      btn.onclick = () => {
        main.querySelectorAll('#compat-tabs .tab-btn').forEach((b) => b.classList.remove('active'));
        btn.classList.add('active');
        main.querySelector('#compat-tab-body').innerHTML = renderCompatItems(compatGroups[Number(btn.dataset.idx)]);
      };
    });

    // Review form
    const rf = main.querySelector('#review-form');
    if (rf) {
      rf.onsubmit = async (e) => {
        e.preventDefault();
        const fd = new FormData(rf);
        try {
          await window.Api.post(`api/products/${p.product_id}/reviews`, { rating: Number(fd.get('rating')), comment: fd.get('comment') });
          toast('Đã gửi đánh giá thành công!', 'success');
          productDetail(main, slugOrId);
        } catch (err) { toast(err.message, 'error'); }
      };
    }
  }

  // -----------------------------------------------------------------
  // MỞ RỘNG: XÂY DỰNG CẤU HÌNH PC THEO NGÂN SÁCH
  // -----------------------------------------------------------------
  async function buildPc(main) {
    main.innerHTML = `
      <div class="container">
        <div class="page-header">
          <div class="breadcrumbs"><a href="./" data-link>Trang chủ</a><span>/</span><span>Build PC theo ngân sách</span></div>
          <h1 class="page-title">Xây dựng cấu hình PC tương thích tự động</h1>
        </div>
        <div class="panel">
          <form id="builder-form" class="form-grid-3" style="align-items:end">
            <div class="field" style="margin:0">
              <label>Ngân sách dự kiến (VNĐ)</label>
              <input type="number" class="input" name="budget" id="builder-budget" value="28000000" min="10000000" max="150000000" step="1000000">
            </div>
            <div class="field" style="margin:0">
              <label>Nền tảng CPU ưu tiên</label>
              <select class="select" name="platform" id="builder-platform">
                <option value="ANY">Tự động chọn tốt nhất</option>
                <option value="AM5">AMD Socket AM5 (Ryzen 7000 / 9000 — DDR5)</option>
                <option value="LGA1851">Intel Socket LGA 1851 (Core Ultra Series 2 — DDR5)</option>
                <option value="LGA1700">Intel Socket LGA 1700 (Thế hệ 12–14)</option>
                <option value="AM4">AMD Socket AM4 (Ryzen 5000 tiết kiệm)</option>
              </select>
            </div>
            <button type="submit" class="btn btn-primary btn-lg">${icons.spark}Đề xuất cấu hình</button>
          </form>
          <div style="display:flex;gap:8px;flex-wrap:wrap;margin-top:12px">
            ${[18000000, 28000000, 38000000, 55000000].map((v) => `<button type="button" class="btn btn-soft btn-sm" data-preset="${v}">${vnd(v)}</button>`).join('')}
          </div>
        </div>
        <div id="builder-result"></div>
      </div>`;

    const runBuild = async () => {
      const budget = Number(document.getElementById('builder-budget').value || 28000000);
      const platform = document.getElementById('builder-platform').value;
      const box = document.getElementById('builder-result');
      box.innerHTML = `<div class="panel" style="text-align:center;color:var(--muted)">Đang tính toán tổ hợp linh kiện tương thích tối ưu theo ngân sách...</div>`;
      const res = await window.Api.get(`api/build-pc?budget=${budget}&platform=${encodeURIComponent(platform)}`);
      const d = res.data;
      if (!d.found) {
        box.innerHTML = `<div class="empty-state"><h3>Chưa tìm được cấu hình phù hợp</h3><p>${esc(d.message)}</p></div>`;
        return;
      }
      const warnList = d.warnings || [];
      const missingList = d.missing_slots || [];
      box.innerHTML = `
        <div class="compat-section">
          <div class="compat-head">
            <div>
              <h2>${d.partial_stock ? 'Cấu hình nền tảng đề xuất (theo linh kiện đang có sẵn)' : 'Cấu hình đề xuất đạt chuẩn tương thích 100%'}</h2>
              <div style="display:flex;gap:8px;flex-wrap:wrap;margin-top:10px">
                ${(d.checks || []).map((ck) => `<span class="badge badge-success">${icons.check}${esc(ck)}</span>`).join('')}
              </div>
              ${warnList.length ? `
                <div style="margin-top:10px;padding:10px 12px;border-radius:9px;background:#FFFBEB;border:1px solid #FDE68A;color:#92400E;font-size:13px">
                  ${warnList.map((w) => `<div><strong>Lưu ý:</strong> ${esc(w)}</div>`).join('')}
                </div>` : ''}
              ${missingList.length ? `
                <div style="margin-top:10px;padding:10px 12px;border-radius:9px;background:var(--primary-soft);border:1px solid var(--primary-soft-border);color:var(--obsidian);font-size:13px">
                  <strong>Các nhóm linh kiện bổ sung chưa nhập kho:</strong> ${missingList.map((m) => esc(m)).join(' • ')} (số dư ngân sách bên phải dùng để dự trù cho các món này).
                </div>` : ''}
            </div>
            <div style="text-align:right">
              <div style="font-size:12.5px;color:var(--muted)">Tổng chi phí linh kiện đã chọn</div>
              <div class="detail-price">${vnd(d.total)}</div>
              <div style="font-size:12.5px;color:var(--success)">Còn dư ngân sách: ${vnd(d.remaining)}</div>
            </div>
          </div>
          <div class="table-wrap">
            <table class="data-table">
              <thead><tr><th>Nhóm linh kiện</th><th>Sản phẩm đề xuất</th><th>Mã SKU</th><th>Tồn kho</th><th style="text-align:right">Giá bán</th></tr></thead>
              <tbody>
                ${d.items.map((it) => `
                  <tr>
                    <td><strong>${esc(it.slot)}</strong></td>
                    <td>
                      <a href="san-pham/${encodeURIComponent(it.slug)}" class="table-product" data-link>
                        <img src="${esc(assetUrl(it.image_url))}" alt="${esc(it.name)}">
                        <strong>${esc(it.name)}</strong>
                      </a>
                    </td>
                    <td class="mono">${esc(it.sku)}</td>
                    <td><span class="badge badge-success">Còn ${it.stock}</span></td>
                    <td style="text-align:right" class="tabular"><strong>${vnd(it.eff_price)}</strong></td>
                  </tr>`).join('')}
              </tbody>
            </table>
          </div>
          ${!isAdmin() ? `
            <div style="display:flex;justify-content:flex-end;margin-top:18px">
              <button type="button" class="btn btn-primary btn-lg" id="btn-add-full-build">${icons.cart}Thêm ${d.items.length} linh kiện đã chọn vào giỏ hàng</button>
            </div>` : ''}
        </div>`;
      const addAll = box.querySelector('#btn-add-full-build');
      if (addAll) {
        addAll.onclick = async () => {
          if (!window.AppState.user) { toast('Vui lòng đăng nhập để thêm trọn bộ vào giỏ.', 'info'); window.App.navigate('dang-nhap'); return; }
          addAll.disabled = true;
          for (const it of d.items) {
            await window.Api.post('api/cart/items', { product_id: it.product_id, quantity: 1 });
          }
          await window.App.refreshSession();
          window.App.updateHeaderCounters();
          toast('Đã thêm trọn bộ 8 linh kiện tương thích vào giỏ hàng!', 'success');
          window.App.navigate('gio-hang');
        };
      }
    };

    main.querySelector('#builder-form').onsubmit = (e) => { e.preventDefault(); runBuild(); };
    main.querySelectorAll('[data-preset]').forEach((b) => {
      b.onclick = () => { document.getElementById('builder-budget').value = b.dataset.preset; runBuild(); };
    });
    await runBuild();
  }

  // -----------------------------------------------------------------
  // MỞ RỘNG: SO SÁNH CẤU HÌNH
  // -----------------------------------------------------------------
  async function compare(main) {
    const ids = window.AppState.compareIds;
    if (!ids.length) {
      main.innerHTML = `<div class="container" style="padding:36px 20px"><div class="empty-state"><h3>Chưa có sản phẩm trong bảng so sánh</h3><p>Nhấn biểu tượng so sánh (⇄) trên tối đa 4 linh kiện để đặt cạnh nhau đối chiếu thông số.</p><a href="san-pham" class="btn btn-primary" data-link>Chọn linh kiện</a></div></div>`;
      return;
    }
    const res = await window.Api.get(`api/compare?ids=${ids.join(',')}`);
    const { products = [], spec_keys = [] } = res.data || {};
    main.innerHTML = `
      <div class="container">
        <div class="page-header" style="display:flex;justify-content:space-between;align-items:end;flex-wrap:wrap;gap:12px">
          <div><div class="breadcrumbs"><a href="./" data-link>Trang chủ</a><span>/</span><span>So sánh cấu hình</span></div><h1 class="page-title">So sánh thông số (${products.length}/4)</h1></div>
          <button type="button" class="btn btn-danger btn-sm" id="btn-clear-cmp">Xóa tất cả</button>
        </div>
        <div class="panel table-wrap">
          <table class="data-table">
            <thead>
              <tr>
                <th style="min-width:170px">Tiêu chí</th>
                ${products.map((p) => `
                  <th style="min-width:210px;text-transform:none">
                    <div style="text-align:center">
                      <img src="${esc(assetUrl(p.image_url))}" style="width:96px;height:96px;object-fit:cover;margin:0 auto 8px;border-radius:10px;border:1px solid var(--border)">
                      <a href="san-pham/${encodeURIComponent(p.slug)}" data-link style="display:block;color:var(--obsidian);font-size:13.5px;margin-bottom:4px">${esc(p.name)}</a>
                      <div class="tabular" style="color:var(--primary);font-size:16px">${vnd(p.effective_price)}</div>
                      <button type="button" class="btn btn-ghost btn-sm" data-rm-cmp="${p.product_id}" style="margin-top:6px;color:var(--danger)">Bỏ chọn</button>
                    </div>
                  </th>`).join('')}
              </tr>
            </thead>
            <tbody>
              <tr><td><strong>Thương hiệu</strong></td>${products.map((p) => `<td>${esc(p.brand)}</td>`).join('')}</tr>
              <tr><td><strong>Mã SKU</strong></td>${products.map((p) => `<td class="mono">${esc(p.sku)}</td>`).join('')}</tr>
              <tr><td><strong>Tồn kho</strong></td>${products.map((p) => `<td>${p.stock > 0 ? `Còn ${p.stock}` : 'Hết hàng'}</td>`).join('')}</tr>
              <tr><td><strong>Bảo hành</strong></td>${products.map((p) => `<td>${p.warranty_months} tháng</td>`).join('')}</tr>
              ${spec_keys.map((k) => `
                <tr>
                  <td><strong>${esc(specLabel(k))}</strong></td>
                  ${products.map((p) => `<td>${esc(p.spec_map[k] ? p.spec_map[k].split(', ').map((v) => specDisplayVal(k, v)).join(', ') : '—')}</td>`).join('')}
                </tr>`).join('')}
            </tbody>
          </table>
        </div>
      </div>`;
    main.querySelector('#btn-clear-cmp').onclick = () => {
      window.AppState.compareIds = [];
      localStorage.setItem('tc_compare_ids', '[]');
      window.App.render();
    };
    main.querySelectorAll('[data-rm-cmp]').forEach((b) => {
      b.onclick = () => {
        window.AppState.compareIds = window.AppState.compareIds.filter((x) => x !== Number(b.dataset.rmCmp));
        localStorage.setItem('tc_compare_ids', JSON.stringify(window.AppState.compareIds));
        window.App.render();
      };
    });
  }

  // -----------------------------------------------------------------
  // 2.6 GIỎ HÀNG (ĐỒNG BỘ CLOUD DB)
  // -----------------------------------------------------------------
  async function cart(main) {
    if (!window.AppState.user) { window.App.navigate('dang-nhap?next=/gio-hang', true); return; }
    if (isAdmin()) { window.App.navigate('admin', true); return; }
    const res = await window.Api.get('api/cart');
    const c = res.data;
    window.AppState.cartCount = c.total_items || 0;
    window.App.updateHeaderCounters();

    if (!c.items.length) {
      main.innerHTML = `<div class="container" style="padding:36px 20px"><div class="empty-state"><h3>Giỏ hàng của bạn đang trống</h3><p>Hãy khám phá các linh kiện máy tính chính hãng hoặc dùng công cụ Build PC tự động.</p><a href="san-pham" class="btn btn-primary" data-link>Mua sắm ngay</a></div></div>`;
      return;
    }

    main.innerHTML = `
      <div class="container">
        <div class="page-header">
          <div class="breadcrumbs"><a href="./" data-link>Trang chủ</a><span>/</span><span>Giỏ hàng</span></div>
          <h1 class="page-title">Giỏ hàng của bạn (${c.total_items} sản phẩm)</h1>
        </div>
        <div class="two-col-checkout">
          <div class="panel table-wrap">
            <table class="data-table">
              <thead><tr><th>Sản phẩm</th><th>Đơn giá</th><th>Số lượng</th><th>Thành tiền</th><th></th></tr></thead>
              <tbody>
                ${c.items.map((it) => `
                  <tr>
                    <td>
                      <a href="san-pham/${encodeURIComponent(it.slug)}" class="table-product" data-link>
                        <img src="${esc(assetUrl(it.image_url))}" alt="${esc(it.name)}">
                        <div>
                          <strong>${esc(it.name)}</strong>
                          <div style="font-size:12px;color:var(--muted)" class="mono">${esc(it.sku)} • Kho: ${it.stock}</div>
                        </div>
                      </a>
                    </td>
                    <td class="tabular">${vnd(it.unit_price)}</td>
                    <td>
                      <div class="qty-box" style="transform:scale(0.92);transform-origin:left">
                        <button type="button" data-qdec="${it.product_id}" data-cur="${it.quantity}">−</button>
                        <input type="number" value="${it.quantity}" readonly>
                        <button type="button" data-qinc="${it.product_id}" data-cur="${it.quantity}" data-max="${it.stock}">+</button>
                      </div>
                    </td>
                    <td class="tabular"><strong>${vnd(it.line_total)}</strong></td>
                    <td><button type="button" class="icon-btn" data-del="${it.product_id}" title="Xóa">${icons.trash}</button></td>
                  </tr>`).join('')}
              </tbody>
            </table>
          </div>
          <div class="panel summary-box">
            <h3>Tóm tắt đơn hàng</h3>
            <div class="summary-row"><span>Tạm tính (${c.total_items} sản phẩm)</span><strong class="tabular">${vnd(c.subtotal)}</strong></div>
            <div class="summary-row"><span>Phí vận chuyển ước tính</span><span>${c.subtotal >= 3000000 ? '<strong style="color:var(--success)">Miễn phí</strong>' : vnd(30000)}</span></div>
            <div class="summary-total"><span>Tổng tạm tính</span><span class="tabular" style="color:var(--primary)">${vnd(c.subtotal + (c.subtotal >= 3000000 ? 0 : 30000))}</span></div>
            <a href="thanh-toan" class="btn btn-primary btn-lg btn-block" style="margin-top:16px" data-link>Tiến hành đặt hàng</a>
            <a href="san-pham" class="btn btn-outline btn-block" style="margin-top:8px" data-link>Tiếp tục mua sắm</a>
          </div>
        </div>
      </div>`;

    const updateQty = async (pid, qty) => {
      try {
        await window.Api.put('api/cart/items', { product_id: Number(pid), quantity: Number(qty) });
        await cart(main);
      } catch (err) { toast(err.message, 'error'); }
    };
    main.querySelectorAll('[data-qdec]').forEach((b) => { b.onclick = () => updateQty(b.dataset.qdec, Number(b.dataset.cur) - 1); });
    main.querySelectorAll('[data-qinc]').forEach((b) => { b.onclick = () => updateQty(b.dataset.qinc, Number(b.dataset.cur) + 1); });
    main.querySelectorAll('[data-del]').forEach((b) => {
      b.onclick = async () => {
        await window.Api.del(`api/cart/items/${b.dataset.del}`);
        toast('Đã xóa khỏi giỏ hàng.', 'info');
        await cart(main);
      };
    });
  }

  // -----------------------------------------------------------------
  // 2.7 ĐẶT HÀNG & THANH TOÁN
  // -----------------------------------------------------------------
  async function checkout(main) {
    if (!window.AppState.user) { window.App.navigate('dang-nhap?next=/thanh-toan', true); return; }
    if (isAdmin()) { window.App.navigate('admin', true); return; }
    const cartRes = await window.Api.get('api/cart');
    const c = cartRes.data;
    if (!c.items.length) {
      main.innerHTML = `<div class="container" style="padding:36px 20px"><div class="empty-state"><h3>Chưa có sản phẩm để thanh toán</h3><a href="san-pham" class="btn btn-primary" data-link>Chọn linh kiện ngay</a></div></div>`;
      return;
    }

    const u = window.AppState.user;
    let appliedCoupon = null;
    let shipMethod = 'standard';
    let payMethod = 'cod';
    const shipFee = () => shipMethod === 'pickup' ? 0 : (shipMethod === 'express' ? 50000 : (c.subtotal >= 3000000 ? 0 : 30000));
    const currentTotal = () => {
      const sf = shipFee();
      const disc = appliedCoupon ? appliedCoupon.discount : 0;
      return Math.max(0, c.subtotal - disc + sf);
    };

    const drawQrPreview = () => {
      const box = document.getElementById('checkout-qr-preview');
      if (!box) return;
      if (payMethod === 'cod') {
        box.innerHTML = '';
        return;
      }
      const bankData = buildVietQrInfo(currentTotal(), `${(window.AppState.bank?.transfer_prefix || 'THANHCONGPC')} THANH TOAN DON HANG`);
      box.innerHTML = renderBankQrBox(
        bankData,
        'unpaid',
        'Mã QR động VietinBank khớp đúng tổng thanh toán. Nội dung chuyển khoản chứa mã đơn hàng chính thức sẽ hiển thị ngay sau khi bạn bấm Xác nhận đặt hàng.'
      );
    };

    const drawSummary = () => {
      const sf = shipFee();
      const disc = appliedCoupon ? appliedCoupon.discount : 0;
      const total = currentTotal();
      document.getElementById('chk-summary-body').innerHTML = `
        <div style="max-height:220px;overflow-y:auto;margin-bottom:12px">
          ${c.items.map((it) => `
            <div style="display:flex;justify-content:space-between;gap:10px;padding:7px 0;border-bottom:1px solid var(--border);font-size:13px">
              <span>${esc(it.name)} × <strong>${it.quantity}</strong></span>
              <span class="tabular" style="white-space:nowrap">${vnd(it.line_total)}</span>
            </div>`).join('')}
        </div>
        <div class="summary-row"><span>Tạm tính</span><span class="tabular">${vnd(c.subtotal)}</span></div>
        <div class="summary-row"><span>Giảm giá${appliedCoupon ? ` (${esc(appliedCoupon.code)})` : ''}</span><span class="tabular" style="color:var(--success)">-${vnd(disc)}</span></div>
        <div class="summary-row"><span>Phí vận chuyển</span><span class="tabular">${sf === 0 ? 'Miễn phí' : vnd(sf)}</span></div>
        <div class="summary-total"><span>Tổng thanh toán</span><span class="tabular" style="color:var(--primary)">${vnd(total)}</span></div>
      `;
      drawQrPreview();
    };

    main.innerHTML = `
      <div class="container">
        <div class="page-header">
          <div class="breadcrumbs"><a href="./" data-link>Trang chủ</a><span>/</span><a href="gio-hang" data-link>Giỏ hàng</a><span>/</span><span>Thanh toán</span></div>
          <h1 class="page-title">Đặt hàng & Thanh toán</h1>
        </div>
        <form id="checkout-form" class="two-col-checkout">
          <div>
            <div class="panel">
              <h3>1. Thông tin người nhận</h3>
              <div class="form-grid-2">
                <div class="field"><label>Họ và tên *</label><input class="input" name="customer_name" required value="${esc(u.full_name)}"></div>
                <div class="field"><label>Số điện thoại *</label><input class="input" name="customer_phone" required placeholder="0912345678" value="${esc(u.phone || '')}"></div>
              </div>
              <div class="field"><label>Địa chỉ giao hàng chi tiết *</label><input class="input" name="shipping_address" required placeholder="Số nhà, đường, phường/xã, quận/huyện, tỉnh/TP" value="${esc(u.address || '')}"></div>
              <div class="field"><label>Ghi chú đơn hàng</label><textarea class="textarea" name="note" rows="2" placeholder="Yêu cầu lắp ráp sẵn, giao giờ hành chính..."></textarea></div>

              <label style="display:flex;align-items:center;gap:8px;font-weight:600;color:var(--obsidian);cursor:pointer;margin-top:6px">
                <input type="checkbox" name="need_vat_invoice" id="chk-need-vat">
                Yêu cầu xuất hóa đơn công ty (VAT)
              </label>
              <div id="vat-fields-box" class="vat-panel" style="display:none">
                <div class="form-grid-2">
                  <div class="field"><label>Tên công ty *</label><input class="input" name="vat_company_name" placeholder="Công ty TNHH ..."></div>
                  <div class="field"><label>Mã số thuế (MST) *</label><input class="input mono" name="vat_tax_code" placeholder="0318899776"></div>
                </div>
                <div class="form-grid-2">
                  <div class="field" style="margin-bottom:0"><label>Địa chỉ công ty *</label><input class="input" name="vat_company_address" placeholder="Số nhà, đường, phường/xã, tỉnh/TP"></div>
                  <div class="field" style="margin-bottom:0"><label>Email nhận hóa đơn *</label><input type="email" class="input" name="vat_email" placeholder="ketoan@congty.vn" value="${esc(u.email || '')}"></div>
                </div>
              </div>
            </div>

            <div class="panel">
              <h3>2. Phương thức vận chuyển</h3>
              <label class="option-card selected"><input type="radio" name="shipping_method" value="standard" checked><div><strong>Giao hàng tiêu chuẩn (2–4 ngày)</strong><span>${c.subtotal >= 3000000 ? 'Miễn phí cho đơn từ 3.000.000₫' : 'Phí giao 30.000₫'}</span></div></label>
              <label class="option-card"><input type="radio" name="shipping_method" value="express"><div><strong>Giao hỏa tốc nội thành (2–4 giờ)</strong><span>Phí giao 50.000₫</span></div></label>
              <label class="option-card"><input type="radio" name="shipping_method" value="pickup"><div><strong>Nhận trực tiếp tại cửa hàng Cà Mau</strong><span>Miễn phí • 6, Hùng Vương, Khóm 5, Thành phố Cà Mau</span></div></label>
            </div>

            <div class="panel">
              <h3>3. Phương thức thanh toán</h3>
              <label class="option-card selected"><input type="radio" name="payment_method" value="cod" checked><div><strong>Thanh toán khi nhận hàng (COD)</strong><span>Kiểm tra linh kiện nguyên seal trước khi thanh toán.</span></div></label>
              <label class="option-card"><input type="radio" name="payment_method" value="bank_transfer"><div><strong>Chuyển khoản ngân hàng (VietQR VietinBank)</strong><span>Quét mã QR động VietinBank hoặc chuyển khoản 24/7.</span></div></label>
              <label class="option-card"><input type="radio" name="payment_method" value="momo_qr"><div><strong>Ví điện tử MoMo / Quét mã VietQR</strong><span>Quét mã VietQR bằng app MoMo hoặc ngân hàng bất kỳ.</span></div></label>
              <label class="option-card"><input type="radio" name="payment_method" value="vnpay"><div><strong>Cổng thanh toán VNPAY / Quét mã VietQR</strong><span>Quét mã QR động VNPAY / ứng dụng ngân hàng.</span></div></label>
              <div id="checkout-qr-preview"></div>
            </div>
          </div>

          <div class="panel summary-box">
            <h3>Đơn hàng của bạn</h3>
            <div style="display:flex;gap:8px;margin-bottom:12px">
              <input class="input mono" id="coupon-input" placeholder="Nhập mã giảm giá (VD: THANHCONG10)">
              <button type="button" class="btn btn-soft" id="btn-apply-coupon">Áp dụng</button>
            </div>
            <div id="coupon-msg" style="font-size:12.5px;margin-bottom:10px"></div>
            <div id="chk-summary-body"></div>
            <button type="submit" class="btn btn-primary btn-lg btn-block" id="btn-place-order" style="margin-top:16px">Xác nhận đặt hàng</button>
          </div>
        </form>
      </div>`;

    drawSummary();

    const vatChk = main.querySelector('#chk-need-vat');
    const vatBox = main.querySelector('#vat-fields-box');
    vatChk.onchange = () => {
      const on = vatChk.checked;
      vatBox.style.display = on ? 'block' : 'none';
      vatBox.querySelectorAll('input').forEach((inp) => { inp.required = on; });
    };

    main.querySelectorAll('.option-card input').forEach((inp) => {
      inp.onchange = () => {
        inp.closest('.panel').querySelectorAll('.option-card').forEach((oc) => oc.classList.remove('selected'));
        inp.closest('.option-card').classList.add('selected');
        if (inp.name === 'shipping_method') { shipMethod = inp.value; drawSummary(); }
        if (inp.name === 'payment_method') { payMethod = inp.value; drawQrPreview(); }
      };
    });

    main.querySelector('#btn-apply-coupon').onclick = async () => {
      const code = main.querySelector('#coupon-input').value.trim();
      const msgEl = main.querySelector('#coupon-msg');
      try {
        const res = await window.Api.post('api/coupons/apply', { code });
        appliedCoupon = res.data;
        msgEl.innerHTML = `<span style="color:var(--success);font-weight:600">${esc(res.message)}</span>`;
        drawSummary();
      } catch (err) {
        appliedCoupon = null;
        msgEl.innerHTML = `<span style="color:var(--danger);font-weight:600">${esc(err.message)}</span>`;
        drawSummary();
      }
    };

    main.querySelector('#checkout-form').onsubmit = async (e) => {
      e.preventDefault();
      const btn = main.querySelector('#btn-place-order');
      btn.disabled = true;
      const fd = new FormData(e.target);
      try {
        const res = await window.Api.post('api/orders', {
          customer_name: fd.get('customer_name'),
          customer_phone: fd.get('customer_phone'),
          shipping_address: fd.get('shipping_address'),
          note: fd.get('note'),
          shipping_method: fd.get('shipping_method'),
          payment_method: fd.get('payment_method'),
          coupon_code: appliedCoupon ? appliedCoupon.code : '',
          need_vat_invoice: vatChk.checked ? 1 : 0,
          vat_company_name: fd.get('vat_company_name') || '',
          vat_tax_code: fd.get('vat_tax_code') || '',
          vat_company_address: fd.get('vat_company_address') || '',
          vat_email: fd.get('vat_email') || '',
        });
        const ord = res.data;
        window.AppState.cartCount = 0;
        window.App.updateHeaderCounters();
        toast('Đặt hàng thành công!', 'success');
        main.innerHTML = `
          <div class="container" style="padding:44px 20px;max-width:760px">
            <div class="panel" style="padding:36px 28px">
              <div style="text-align:center">
                <div style="width:60px;height:60px;border-radius:50%;background:var(--success-soft);color:var(--success);display:grid;place-items:center;margin:0 auto 16px">${icons.check}</div>
                <h1 style="margin:0 0 8px;color:var(--obsidian)">Đặt hàng thành công!</h1>
                <p style="color:var(--muted);margin:0 0 20px">Mã đơn hàng của bạn là <strong class="mono" style="color:var(--primary)">${esc(ord.order_code)}</strong> • Thời gian đặt: <strong>${esc(formatDateTime(ord.created_at))} (GMT+7)</strong></p>
              </div>
              <div class="info-kv-grid" style="text-align:left;margin-bottom:18px">
                <div class="info-kv"><span>Người nhận</span><strong>${esc(ord.customer_name)} • ${esc(ord.customer_phone)}</strong></div>
                <div class="info-kv"><span>Tổng thanh toán</span><strong class="tabular" style="color:var(--primary)">${vnd(ord.total_amount)}</strong></div>
                <div class="info-kv"><span>Địa chỉ giao</span><strong>${esc(ord.shipping_address)}</strong></div>
                <div class="info-kv"><span>Phương thức thanh toán</span><strong>${esc(PAY_METHOD[ord.payment_method] || ord.payment_method)}</strong></div>
              </div>
              ${ord.bank_info ? renderBankQrBox(ord.bank_info, ord.payment_status, 'Vui lòng chuyển khoản đúng số tiền và nội dung để hệ thống xác nhận nhanh nhất.') : ''}
              ${renderVatInfoBlock(ord)}
              <div style="display:flex;gap:10px;justify-content:center;flex-wrap:wrap;margin-top:22px">
                <button type="button" class="btn btn-soft" id="btn-print-success-inv">Xem / In hóa đơn (PDF)</button>
                <a href="don-hang" class="btn btn-primary" data-link>Xem đơn hàng của tôi</a>
                <a href="./" class="btn btn-outline" data-link>Về trang chủ</a>
              </div>
            </div>
          </div>`;
        const pBtn = main.querySelector('#btn-print-success-inv');
        if (pBtn) pBtn.onclick = () => openPrintableInvoice(ord);
      } catch (err) {
        btn.disabled = false;
        toast(err.message, 'error');
      }
    };
  }

  // -----------------------------------------------------------------
  // 2.8 QUẢN LÝ ĐƠN HÀNG & LỊCH SỬ MUA
  // -----------------------------------------------------------------
  async function orders(main) {
    if (!window.AppState.user) { window.App.navigate('dang-nhap?next=/don-hang', true); return; }
    if (isAdmin()) { window.App.navigate('admin/orders', true); return; }
    const res = await window.Api.get('api/orders');
    const list = res.data || [];

    main.innerHTML = `
      <div class="container">
        <div class="page-header">
          <div class="breadcrumbs"><a href="./" data-link>Trang chủ</a><span>/</span><span>Đơn hàng của tôi</span></div>
          <h1 class="page-title">Lịch sử & Theo dõi đơn hàng</h1>
        </div>
        ${!list.length
          ? `<div class="empty-state"><h3>Bạn chưa có đơn hàng nào</h3><p>Đặt linh kiện chính hãng ngay để theo dõi trạng thái giao hàng tại đây.</p><a href="san-pham" class="btn btn-primary" data-link>Khám phá sản phẩm</a></div>`
          : `<div class="panel table-wrap">
              <table class="data-table">
                <thead><tr><th>Mã đơn</th><th>Ngày đặt (GMT+7)</th><th>Số lượng</th><th>Tổng tiền</th><th>Thanh toán</th><th>Trạng thái</th><th style="text-align:right">Thao tác</th></tr></thead>
                <tbody>
                  ${list.map((o) => {
                    const st = ORDER_STATUS[o.status] || { label: o.status, cls: 'badge-neutral' };
                    const ps = PAY_STATUS[o.payment_status] || { label: '—', cls: 'badge-neutral' };
                    return `
                      <tr>
                        <td class="mono"><strong>${esc(o.order_code)}</strong>${Number(o.need_vat_invoice) ? ` <span class="badge badge-primary" style="font-size:10.5px">VAT</span>` : ''}</td>
                        <td>${esc(formatDateTime(o.created_at))}</td>
                        <td>${o.item_qty} sp</td>
                        <td class="tabular"><strong>${vnd(o.total_amount)}</strong></td>
                        <td><span class="badge ${ps.cls}">${esc(ps.label)}</span></td>
                        <td><span class="badge ${st.cls}">${esc(st.label)}</span></td>
                        <td style="text-align:right;white-space:nowrap">
                          <button type="button" class="btn btn-soft btn-sm" data-view-ord="${o.order_id}">Chi tiết</button>
                          ${o.status === 'pending' ? `<button type="button" class="btn btn-danger btn-sm" data-cancel-ord="${o.order_id}">Hủy đơn</button>` : ''}
                        </td>
                      </tr>`;
                  }).join('')}
                </tbody>
              </table>
            </div>`}
      </div>`;

    main.querySelectorAll('[data-view-ord]').forEach((b) => {
      b.onclick = async () => {
        const dRes = await window.Api.get(`api/orders/${b.dataset.viewOrd}`);
        const o = dRes.data;
        const steps = ['pending', 'confirmed', 'shipping', 'delivered'];
        const curIdx = steps.indexOf(o.status);
        const modal = openModal({
          title: `Chi tiết đơn hàng ${o.order_code}`,
          large: true,
          bodyHtml: `
            ${o.status !== 'cancelled' ? `
              <div class="status-stepper">
                ${steps.map((s, i) => `<div class="step-node ${i < curIdx ? 'done' : (i === curIdx ? 'current' : '')}"><div class="step-dot">${i + 1}</div><span>${esc(ORDER_STATUS[s].label)}</span></div>`).join('')}
              </div>` : `<div class="badge badge-danger" style="padding:10px 14px;margin-bottom:14px">Đơn hàng đã hủy${o.cancel_reason ? `: ${esc(o.cancel_reason)}` : ''}</div>`}
            <div class="info-kv-grid" style="margin-bottom:16px">
              <div class="info-kv"><span>Người nhận</span><strong>${esc(o.customer_name)} — ${esc(o.customer_phone)}</strong></div>
              <div class="info-kv"><span>Ngày đặt (GMT+7)</span><strong>${esc(formatDateTime(o.created_at))}</strong></div>
              <div class="info-kv"><span>Địa chỉ</span><strong>${esc(o.shipping_address)}</strong></div>
              <div class="info-kv"><span>Vận chuyển & Thanh toán</span><strong>${esc(SHIP_METHOD[o.shipping_method] || o.shipping_method)} • ${esc(PAY_METHOD[o.payment_method] || o.payment_method)}</strong></div>
            </div>
            ${o.bank_info && o.status !== 'cancelled' ? renderBankQrBox(o.bank_info, o.payment_status) : ''}
            ${renderVatInfoBlock(o)}
            <table class="data-table" style="margin-top:14px">
              <thead><tr><th>Sản phẩm</th><th>SKU</th><th>SL</th><th style="text-align:right">Thành tiền</th></tr></thead>
              <tbody>${o.items.map((it) => `<tr><td>${esc(it.product_name)}</td><td class="mono">${esc(it.product_sku)}</td><td>${it.quantity}</td><td style="text-align:right" class="tabular">${vnd(it.line_total)}</td></tr>`).join('')}</tbody>
            </table>
            <div style="margin-top:14px;max-width:300px;margin-left:auto">
              <div class="summary-row"><span>Tạm tính</span><span class="tabular">${vnd(o.subtotal)}</span></div>
              <div class="summary-row"><span>Giảm giá</span><span class="tabular">-${vnd(o.discount_amount)}</span></div>
              <div class="summary-row"><span>Vận chuyển</span><span class="tabular">${vnd(o.shipping_fee)}</span></div>
              <div class="summary-total"><span>Tổng</span><span class="tabular">${vnd(o.total_amount)}</span></div>
            </div>`,
          footHtml: `
            <button type="button" class="btn btn-soft" id="btn-cust-print-inv">Xem / In hóa đơn (PDF)</button>
            <button type="button" class="btn btn-outline" onclick="window.Utils.closeModal()">Đóng</button>`,
        });
        modal.el.querySelector('#btn-cust-print-inv').onclick = () => openPrintableInvoice(o);
      };
    });

    main.querySelectorAll('[data-cancel-ord]').forEach((b) => {
      b.onclick = async () => {
        if (!confirm('Bạn chắc chắn muốn hủy đơn hàng này?')) return;
        try {
          await window.Api.post(`api/orders/${b.dataset.cancelOrd}/cancel`, { reason: 'Khách hàng chủ động hủy đơn' });
          toast('Đã hủy đơn hàng và hoàn tồn kho.', 'success');
          orders(main);
        } catch (err) { toast(err.message, 'error'); }
      };
    });
  }

  // -----------------------------------------------------------------
  // 2.9 YÊU THÍCH & CHÍNH SÁCH BẢO HÀNH
  // -----------------------------------------------------------------
  async function favorites(main) {
    if (!window.AppState.user) { window.App.navigate('dang-nhap?next=/yeu-thich', true); return; }
    if (isAdmin()) { window.App.navigate('admin', true); return; }
    const res = await window.Api.get('api/favorites');
    const items = res.data || [];
    main.innerHTML = `
      <div class="container">
        <div class="page-header">
          <div class="breadcrumbs"><a href="./" data-link>Trang chủ</a><span>/</span><span>Sản phẩm yêu thích</span></div>
          <h1 class="page-title">Danh sách yêu thích (${items.length})</h1>
        </div>
        ${items.length
          ? `<div class="product-grid" style="margin-bottom:36px">${items.map(productCard).join('')}</div>`
          : `<div class="empty-state"><h3>Chưa có sản phẩm yêu thích</h3><p>Nhấn biểu tượng trái tim trên sản phẩm để lưu lại so sánh và mua sau.</p><a href="san-pham" class="btn btn-primary" data-link>Khám phá linh kiện</a></div>`}
      </div>`;
  }

  function policies(main) {
    const s = window.AppState.store || {};
    main.innerHTML = `
      <div class="container">
        <div class="page-header">
          <div class="breadcrumbs"><a href="./" data-link>Trang chủ</a><span>/</span><span>Chính sách & Liên hệ</span></div>
          <h1 class="page-title">Chính sách bảo hành, đổi trả & hỗ trợ</h1>
        </div>
        <div class="detail-split">
          <div class="panel">
            <h3>1. Chính sách bảo hành chính hãng</h3>
            <p>Tất cả linh kiện máy tính tại <strong>${esc(s.company || 'Công ty TNHH MTV TMDV Tin học Thành Công')}</strong> đều là hàng mới 100%, đầy đủ hóa đơn VAT và tem bảo hành chính hãng từ nhà phân phối.</p>
            <ul>
              <li>CPU, Mainboard, RAM, VGA: bảo hành 36 tháng chính hãng.</li>
              <li>SSD NVMe / Nguồn Gold: bảo hành từ 60 đến 120 tháng tùy mã.</li>
              <li>Hỗ trợ kiểm tra, vệ sinh máy và nhận bảo hành hộ khách miễn phí.</li>
            </ul>
            <h3>2. Chính sách đổi trả 30 ngày</h3>
            <p>Đổi mới 1 đổi 1 trong vòng 30 ngày đầu nếu phát sinh lỗi phần cứng từ nhà sản xuất (giữ nguyên hộp, phụ kiện và không có tác động vật lý/cháy nổ).</p>
            <h3>3. Giao hàng & Thanh toán</h3>
            <p>Miễn phí giao hàng tiêu chuẩn cho đơn từ 3.000.000₫. Hỗ trợ COD, Chuyển khoản VietQR VietinBank, Ví MoMo QR và VNPAY.</p>
          </div>
          <div class="panel">
            <h3>Thông tin liên hệ</h3>
            <div class="info-kv" style="margin-bottom:10px"><span>Tên doanh nghiệp</span><strong>${esc(s.company)}</strong></div>
            <div class="info-kv" style="margin-bottom:10px"><span>Địa chỉ cửa hàng</span><strong>${esc(s.address || '6, Hùng Vương, Khóm 5, Thành phố Cà Mau')}</strong></div>
            <div class="info-kv" style="margin-bottom:10px"><span>Hotline hỗ trợ</span><strong>${esc(s.hotline)} / ${esc(s.phone)}</strong></div>
            <div class="info-kv" style="margin-bottom:10px"><span>Email</span><strong>${esc(s.email)}</strong></div>
            <div class="info-kv"><span>Thời gian làm việc</span><strong>${esc(s.hours)}</strong></div>
          </div>
        </div>
      </div>`;
  }

  // -----------------------------------------------------------------
  // 2.2 TÀI KHOẢN: ĐĂNG NHẬP, ĐĂNG KÝ, QUÊN/ĐẶT LẠI MẬT KHẨU, HỒ SƠ
  // -----------------------------------------------------------------
  function login(main) {
    const next = new URLSearchParams(window.location.search).get('next') || '';
    main.innerHTML = `
      <div class="container">
        <div class="auth-wrap">
          <div class="auth-card">
            <h1>Đăng nhập</h1>
            <p class="auth-sub">Đồng bộ giỏ hàng, đơn hàng và cấu hình yêu thích trên cả điện thoại lẫn máy tính.</p>
            <form id="login-form">
              <div class="field"><label>Email</label><input type="email" class="input" name="email" id="login-email" required placeholder="ban@example.com"></div>
              <div class="field"><label>Mật khẩu</label><input type="password" class="input" name="password" id="login-password" required placeholder="••••••"></div>
              <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:16px;font-size:13px">
                <label style="display:flex;align-items:center;gap:7px;cursor:pointer"><input type="checkbox" name="remember" checked> Ghi nhớ đăng nhập (30 ngày)</label>
                <a href="quen-mat-khau" style="color:var(--primary);font-weight:600" data-link>Quên mật khẩu?</a>
              </div>
              <button type="submit" class="btn btn-primary btn-lg btn-block" id="btn-login-submit">Đăng nhập</button>
            </form>
            <p style="text-align:center;margin:16px 0 0;font-size:13.5px;color:var(--muted)">Chưa có tài khoản? <a href="dang-ky" style="color:var(--primary);font-weight:700" data-link>Đăng ký ngay</a></p>

            <div class="demo-creds">
              <strong>Tài khoản demo kiểm thử nhanh:</strong>
              <div class="demo-btn-row">
                <button type="button" class="btn btn-soft btn-sm" id="fill-customer">Điền Khách hàng demo</button>
                <button type="button" class="btn btn-dark btn-sm" id="fill-admin">Điền Admin demo</button>
              </div>
            </div>
          </div>
        </div>
      </div>`;

    main.querySelector('#fill-customer').onclick = () => {
      main.querySelector('#login-email').value = 'khachhang@thanhcongpc.vn';
      main.querySelector('#login-password').value = 'Khach@123456';
    };
    main.querySelector('#fill-admin').onclick = () => {
      main.querySelector('#login-email').value = 'admin@thanhcongpc.vn';
      main.querySelector('#login-password').value = 'Admin@123456';
    };
    main.querySelector('#login-form').onsubmit = async (e) => {
      e.preventDefault();
      const fd = new FormData(e.target);
      try {
        const res = await window.Api.post('api/auth/login', {
          email: fd.get('email'),
          password: fd.get('password'),
          remember: !!fd.get('remember'),
        });
        window.AppState.user = res.data.user;
        window.AppState.cartCount = res.data.cart_count || 0;
        window.AppState.favoriteIds = res.data.favorite_ids || [];
        toast('Đăng nhập thành công!', 'success');
        if (next && next.startsWith('/') && !next.startsWith('//')) {
          window.App.navigate(next);
        } else if (res.data.user.role_name === 'admin') {
          window.App.navigate('admin');
        } else {
          window.App.navigate('./');
        }
      } catch (err) { toast(err.message, 'error'); }
    };
  }

  function register(main) {
    main.innerHTML = `
      <div class="container">
        <div class="auth-wrap">
          <div class="auth-card">
            <h1>Đăng ký tài khoản</h1>
            <p class="auth-sub">Tạo tài khoản khách hàng tại Thành Công PC để đặt hàng và lưu cấu hình yêu thích.</p>
            <form id="register-form">
              <div class="field"><label>Họ và tên *</label><input class="input" name="full_name" required></div>
              <div class="field"><label>Email *</label><input type="email" class="input" name="email" required></div>
              <div class="form-grid-2">
                <div class="field"><label>Số điện thoại</label><input class="input" name="phone" placeholder="0912345678"></div>
                <div class="field"><label>Mật khẩu *</label><input type="password" class="input" name="password" minlength="6" required></div>
              </div>
              <div class="field"><label>Địa chỉ giao hàng</label><input class="input" name="address" placeholder="Số nhà, đường, quận/huyện, tỉnh/TP"></div>
              <label style="display:flex;align-items:center;gap:7px;margin-bottom:16px;font-size:13px;cursor:pointer"><input type="checkbox" name="remember" checked> Ghi nhớ đăng nhập</label>
              <button type="submit" class="btn btn-primary btn-lg btn-block">Tạo tài khoản</button>
            </form>
            <p style="text-align:center;margin:16px 0 0;font-size:13.5px;color:var(--muted)">Đã có tài khoản? <a href="dang-nhap" style="color:var(--primary);font-weight:700" data-link>Đăng nhập</a></p>
          </div>
        </div>
      </div>`;
    main.querySelector('#register-form').onsubmit = async (e) => {
      e.preventDefault();
      const fd = new FormData(e.target);
      try {
        const res = await window.Api.post('api/auth/register', {
          full_name: fd.get('full_name'),
          email: fd.get('email'),
          phone: fd.get('phone'),
          address: fd.get('address'),
          password: fd.get('password'),
          remember: !!fd.get('remember'),
        });
        window.AppState.user = res.data.user;
        window.AppState.cartCount = 0;
        window.AppState.favoriteIds = [];
        toast('Đăng ký thành công!', 'success');
        window.App.navigate('./');
      } catch (err) { toast(err.message, 'error'); }
    };
  }

  function forgotPassword(main) {
    main.innerHTML = `
      <div class="container"><div class="auth-wrap"><div class="auth-card">
        <h1>Quên mật khẩu</h1>
        <p class="auth-sub">Nhập email đã đăng ký để nhận mã đặt lại mật khẩu.</p>
        <form id="forgot-form">
          <div class="field"><label>Email tài khoản</label><input type="email" class="input" name="email" required placeholder="khachhang@thanhcongpc.vn"></div>
          <button type="submit" class="btn btn-primary btn-block">Gửi yêu cầu đặt lại</button>
        </form>
        <div id="forgot-result" style="margin-top:16px"></div>
        <p style="text-align:center;margin-top:16px;font-size:13px"><a href="dang-nhap" style="color:var(--primary);font-weight:600" data-link>← Quay lại đăng nhập</a></p>
      </div></div></div>`;
    main.querySelector('#forgot-form').onsubmit = async (e) => {
      e.preventDefault();
      const email = new FormData(e.target).get('email');
      try {
        const res = await window.Api.post('api/auth/forgot-password', { email });
        const d = res.data || {};
        document.getElementById('forgot-result').innerHTML = d.demo_reset_token
          ? `<div style="padding:14px;background:var(--primary-soft);border-radius:10px;font-size:13px">
               <strong>${esc(res.message)}</strong>
               <p style="margin:6px 0">${esc(d.note)}</p>
               <a href="reset-password?token=${encodeURIComponent(d.demo_reset_token)}" class="btn btn-primary btn-sm" data-link>Mở trang đặt lại mật khẩu →</a>
             </div>`
          : `<div class="badge badge-success" style="padding:12px">${esc(res.message)}</div>`;
      } catch (err) { toast(err.message, 'error'); }
    };
  }

  function resetPassword(main) {
    const token = new URLSearchParams(window.location.search).get('token') || '';
    main.innerHTML = `
      <div class="container"><div class="auth-wrap"><div class="auth-card">
        <h1>Đặt lại mật khẩu mới</h1>
        <form id="reset-form">
          <div class="field"><label>Mã xác nhận</label><input class="input mono" name="token" value="${esc(token)}" required></div>
          <div class="field"><label>Mật khẩu mới (tối thiểu 6 ký tự)</label><input type="password" class="input" name="new_password" minlength="6" required></div>
          <button type="submit" class="btn btn-primary btn-block">Cập nhật mật khẩu</button>
        </form>
      </div></div></div>`;
    main.querySelector('#reset-form').onsubmit = async (e) => {
      e.preventDefault();
      const fd = new FormData(e.target);
      try {
        await window.Api.post('api/auth/reset-password', { token: fd.get('token'), new_password: fd.get('new_password') });
        toast('Đặt lại mật khẩu thành công! Vui lòng đăng nhập.', 'success');
        window.App.navigate('dang-nhap');
      } catch (err) { toast(err.message, 'error'); }
    };
  }

  function account(main) {
    if (!window.AppState.user) { window.App.navigate('dang-nhap?next=/tai-khoan', true); return; }
    const u = window.AppState.user;
    main.innerHTML = `
      <div class="container">
        <div class="page-header"><h1 class="page-title">Tài khoản cá nhân</h1></div>
        <div class="detail-split">
          <div class="panel">
            <h3>Cập nhật thông tin</h3>
            <form id="profile-form">
              <div class="field"><label>Email đăng nhập</label><input class="input" value="${esc(u.email)}" disabled></div>
              <div class="field"><label>Họ và tên</label><input class="input" name="full_name" value="${esc(u.full_name)}" required></div>
              <div class="field"><label>Số điện thoại</label><input class="input" name="phone" value="${esc(u.phone || '')}"></div>
              <div class="field"><label>Địa chỉ mặc định</label><input class="input" name="address" value="${esc(u.address || '')}"></div>
              <button type="submit" class="btn btn-primary">Lưu thông tin</button>
            </form>
          </div>
          <div class="panel">
            <h3>Đổi mật khẩu</h3>
            <form id="pw-form">
              <div class="field"><label>Mật khẩu hiện tại</label><input type="password" class="input" name="current_password" required></div>
              <div class="field"><label>Mật khẩu mới (tối thiểu 6 ký tự)</label><input type="password" class="input" name="new_password" minlength="6" required></div>
              <button type="submit" class="btn btn-dark">Đổi mật khẩu</button>
            </form>
          </div>
        </div>
      </div>`;
    main.querySelector('#profile-form').onsubmit = async (e) => {
      e.preventDefault();
      const fd = new FormData(e.target);
      try {
        const res = await window.Api.put('api/auth/profile', { full_name: fd.get('full_name'), phone: fd.get('phone'), address: fd.get('address') });
        window.AppState.user = res.data.user;
        toast('Đã cập nhật hồ sơ.', 'success');
      } catch (err) { toast(err.message, 'error'); }
    };
    main.querySelector('#pw-form').onsubmit = async (e) => {
      e.preventDefault();
      const fd = new FormData(e.target);
      try {
        await window.Api.post('api/auth/change-password', { current_password: fd.get('current_password'), new_password: fd.get('new_password') });
        e.target.reset();
        toast('Đã đổi mật khẩu thành công!', 'success');
      } catch (err) { toast(err.message, 'error'); }
    };
  }

  function notFound(main) {
    main.innerHTML = `<div class="container" style="padding:52px 20px"><div class="empty-state"><h3>Không tìm thấy trang (404)</h3><p>Đường dẫn bạn truy cập không tồn tại hoặc đã thay đổi.</p><a href="./" class="btn btn-primary" data-link>Quay về trang chủ</a></div></div>`;
  }

  return { home, catalog, productDetail, buildPc, compare, cart, checkout, orders, favorites, policies, login, register, forgotPassword, resetPassword, account, notFound };
})();
