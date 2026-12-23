/* Các thành phần giao diện dùng lại: Header, Footer, Product Card, Support Chat */
window.Components = (() => {
  const { esc, vnd, assetUrl, stars, icons } = window.Utils;

  const isAdmin = () => window.AppState.user && window.AppState.user.role_name === 'admin';
  const isCustomer = () => window.AppState.user && window.AppState.user.role_name === 'customer';

  function productCard(p) {
    const admin = isAdmin();
    const fav = window.AppState.favoriteIds.includes(Number(p.product_id));
    const compared = window.AppState.compareIds.includes(Number(p.product_id));
    const stockBadge = p.stock <= 0
      ? `<span class="stock-text stock-out">Hết hàng</span>`
      : p.stock <= 5
        ? `<span class="stock-text stock-low">Còn ${p.stock}</span>`
        : `<span class="stock-text stock-in">Còn ${p.stock} sp</span>`;

    const badgeChips = (p.badges || []).slice(0, 3).map((b) => {
      let txt = b.spec_value;
      if (b.spec_key === 'MIN_PSU') txt = `PSU≥${b.spec_value}W`;
      else if (b.spec_key === 'WATTAGE' || b.spec_key === 'TDP') txt = `${b.spec_value}W`;
      else if (b.spec_key === 'CAPACITY_GB') txt = `${b.spec_value}GB`;
      else if (b.spec_key === 'IGPU') txt = b.spec_value === 'NO' ? 'Cần VGA rời' : 'Có iGPU';
      else if (b.spec_value === 'LGA1851') txt = 'LGA 1851';
      else if (b.spec_value === 'ARM_SOC') txt = 'ARM SoC';
      else if (b.spec_value === 'NVME_M2') txt = 'NVMe M.2';
      else if (b.spec_value === 'MATX') txt = 'mATX';
      else if (b.spec_value === 'ITX') txt = 'ITX';
      return `<span class="spec-chip">${esc(txt)}</span>`;
    }).join('');

    return `
      <article class="product-card">
        <div class="media-badges">
          ${p.suggestion_badge ? `<span class="badge badge-success">${esc(p.suggestion_badge)}</span>` : ''}
          ${p.discount_percent > 0 ? `<span class="badge badge-danger">-${p.discount_percent}%</span>` : ''}
          ${p.is_new ? `<span class="badge badge-primary">Mới</span>` : ''}
        </div>
        <div class="media-actions">
          ${!admin ? `<button type="button" class="icon-btn ${fav ? 'active' : ''}" data-action="fav" data-id="${p.product_id}" title="Yêu thích">${fav ? icons.heartFill : icons.heart}</button>` : ''}
          <button type="button" class="icon-btn ${compared ? 'active' : ''}" data-action="compare" data-id="${p.product_id}" title="So sánh cấu hình">${icons.compare}</button>
        </div>
        <a href="san-pham/${encodeURIComponent(p.slug)}" class="product-media" data-link>
          <img src="${esc(assetUrl(p.image_url))}" alt="${esc(p.name)}" loading="lazy">
        </a>
        <div class="product-body">
          <div class="product-brand-row">
            <span class="product-brand">${esc(p.brand)}</span>
            <span class="product-sku">${esc(p.sku)}</span>
          </div>
          <a href="san-pham/${encodeURIComponent(p.slug)}" class="product-title" data-link>${esc(p.name)}</a>
          ${p.suggestion_reason ? `<div class="suggestion-reason-pill">${esc(p.suggestion_reason)}</div>` : ''}
          ${badgeChips ? `<div class="spec-chips">${badgeChips}</div>` : ''}
          <div class="product-rating">
            <span class="stars">${stars(p.rating_avg)}</span>
            <span>(${p.review_count || 0}) • Đã bán ${p.sold_count || 0}</span>
          </div>
          <div class="product-price-block">
            <span class="price-current">${vnd(p.effective_price)}</span>
            ${p.sale_price ? `<span class="price-old">${vnd(p.price)}</span>` : ''}
          </div>
          <div class="product-foot">
            ${stockBadge}
            ${admin
              ? `<a href="san-pham/${encodeURIComponent(p.slug)}" class="btn btn-soft btn-sm" data-link>Xem chi tiết</a>`
              : `<button type="button" class="btn btn-primary btn-sm" data-action="add-cart" data-id="${p.product_id}" ${p.stock <= 0 ? 'disabled' : ''}>${icons.cart}<span>Thêm</span></button>`}
          </div>
        </div>
      </article>`;
  }

  function renderHeader(activePath = '/') {
    const u = window.AppState.user;
    const store = window.AppState.store || {};
    const cats = window.AppState.categories || [];
    const admin = isAdmin();
    const cmpCount = window.AppState.compareIds.length;
    const cartCount = window.AppState.cartCount || 0;
    const qVal = new URLSearchParams(window.location.search).get('q') || '';

    return `
      <div class="topbar">
        <div class="container topbar-inner">
          <div class="topbar-items">
            <span class="topbar-item">${icons.shield}<span>Chính hãng 100% — Bảo hành tận nơi</span></span>
            <span class="topbar-item">${icons.truck}<span>Miễn phí giao hàng đơn từ 3.000.000₫</span></span>
          </div>
          <div class="topbar-items topbar-right">
            <a href="tel:${esc((store.hotline || '19006868').replace(/\s+/g,''))}" class="topbar-item">${icons.phone}<span>Hotline: <strong>${esc(store.hotline || '1900 6868')}</strong></span></a>
            <a href="chinh-sach" data-link>Bảo hành & Đổi trả</a>
          </div>
        </div>
      </div>

      <header class="site-header">
        <div class="container header-main">
          <button type="button" class="icon-btn mobile-menu-btn" id="btn-open-drawer" aria-label="Mở menu">${icons.menu}</button>
          <a href="./" class="logo" data-link>
            <div class="logo-mark">TC</div>
            <div class="logo-text">
              <span class="logo-title">Thành Công PC</span>
              <span class="logo-sub">Linh kiện máy tính chính hãng</span>
            </div>
          </a>

          <form class="header-search" id="global-search-form" role="search">
            <input type="search" id="global-search-input" placeholder="Tìm CPU, Mainboard, VGA, mã SKU..." value="${esc(qVal)}" autocomplete="off">
            <button type="submit" aria-label="Tìm kiếm">${icons.search}<span class="action-label">Tìm</span></button>
          </form>

          <div class="header-actions">
            <a href="so-sanh" class="action-pill" data-link title="So sánh linh kiện">
              ${icons.compare}<span class="action-label">So sánh</span>
              ${cmpCount > 0 ? `<span class="count-dot">${cmpCount}</span>` : ''}
            </a>
            ${!admin ? `
              <a href="yeu-thich" class="action-pill" data-link title="Yêu thích">
                ${icons.heart}<span class="action-label">Yêu thích</span>
              </a>
              <a href="gio-hang" class="action-pill cart-pill" data-link title="Giỏ hàng">
                ${icons.cart}<span class="action-label">Giỏ hàng</span>
                <span class="count-dot" id="header-cart-badge" style="${cartCount > 0 ? '' : 'display:none'}">${cartCount}</span>
              </a>
            ` : `
              <a href="admin" class="btn btn-dark btn-sm" data-link>Trang Quản trị</a>
            `}

            ${u ? `
              <div class="user-menu-wrap">
                <button type="button" class="action-pill" id="btn-user-menu">
                  ${icons.user}
                  <span class="action-label">${esc(u.full_name.split(' ').slice(-2).join(' '))}</span>
                </button>
                <div class="user-dropdown" id="user-dropdown" style="display:none">
                  <div class="user-dropdown-head">
                    <strong>${esc(u.full_name)}</strong>
                    <span>${esc(u.email)} • ${admin ? 'Quản trị viên' : 'Khách hàng'}</span>
                  </div>
                  ${admin ? `<a href="admin" class="dropdown-item" data-link>${icons.chart}Bảng điều khiển Admin</a>` : `
                    <a href="don-hang" class="dropdown-item" data-link>${icons.orders}Đơn hàng của tôi</a>
                    <a href="yeu-thich" class="dropdown-item" data-link>${icons.heart}Sản phẩm yêu thích</a>
                  `}
                  <a href="tai-khoan" class="dropdown-item" data-link>${icons.user}Thông tin cá nhân</a>
                  <button type="button" class="dropdown-item danger" id="btn-logout">${icons.logout}Đăng xuất</button>
                </div>
              </div>
            ` : `
              <a href="dang-nhap" class="btn btn-outline btn-sm" data-link>Đăng nhập</a>
            `}
          </div>
        </div>
        <nav class="nav-strip" aria-label="Danh mục chính">
          <div class="container nav-strip-inner">
            <a href="./" class="nav-link ${activePath === '/' ? 'active' : ''}" data-link>Trang chủ</a>
            <a href="san-pham" class="nav-link ${activePath === '/san-pham' ? 'active' : ''}" data-link>Tất cả linh kiện</a>
            <a href="build-pc" class="nav-link highlight ${activePath === '/build-pc' ? 'active' : ''}" data-link>${icons.spark}Build PC theo ngân sách</a>
            ${cats.slice(0, 8).map((c) => `
              <a href="san-pham?category=${encodeURIComponent(c.slug)}" class="nav-link" data-link>${esc(c.name.split('(')[0].trim())}</a>
            `).join('')}
          </div>
        </nav>
      </header>
    `;
  }

  function renderFooter() {
    const s = window.AppState.store || {};
    return `
      <footer class="site-footer">
        <div class="container">
          <div class="footer-grid">
            <div>
              <div class="logo" style="margin-bottom:14px">
                <div class="logo-mark" style="background:#0062E3">TC</div>
                <div class="logo-text">
                  <span class="logo-title" style="color:#fff">Thành Công PC</span>
                  <span class="logo-sub" style="color:rgba(255,255,255,.65)">Uy tín tạo niềm tin</span>
                </div>
              </div>
              <p style="margin:0 0 12px;font-size:13.5px;line-height:1.65">${esc(s.company || 'Công ty TNHH MTV Thương mại Dịch vụ Tin học Thành Công')}</p>
              <p style="margin:0;font-size:13px;color:rgba(255,255,255,.62)">MST: ${esc(s.tax_code || '0318899776')} • Giờ mở cửa: ${esc(s.hours || '08:00 – 21:00')}</p>
            </div>
            <div>
              <h4>Danh mục nổi bật</h4>
              <ul class="footer-links">
                <li><a href="san-pham?category=cpu" data-link>CPU - Bộ vi xử lý</a></li>
                <li><a href="san-pham?category=mainboard" data-link>Mainboard - Bo mạch chủ</a></li>
                <li><a href="san-pham?category=ram" data-link>RAM - Bộ nhớ trong</a></li>
                <li><a href="san-pham?category=vga" data-link>VGA - Card màn hình</a></li>
                <li><a href="san-pham?category=psu" data-link>PSU - Nguồn máy tính</a></li>
              </ul>
            </div>
            <div>
              <h4>Hỗ trợ & Chính sách</h4>
              <ul class="footer-links">
                <li><a href="chinh-sach" data-link>Chính sách bảo hành & đổi trả</a></li>
                <li><a href="build-pc" data-link>Xây dựng cấu hình PC tự động</a></li>
                <li><a href="so-sanh" data-link>So sánh thông số kỹ thuật</a></li>
                <li><a href="don-hang" data-link>Tra cứu & quản lý đơn hàng</a></li>
              </ul>
            </div>
            <div>
              <h4>Liên hệ cửa hàng</h4>
              <ul class="footer-links">
                <li>${esc(s.address || '6, Hùng Vương, Khóm 5, Thành phố Cà Mau')}</li>
                <li>Hotline: <strong style="color:#fff">${esc(s.hotline || '1900 6868')}</strong></li>
                <li>Kinh doanh: <a href="tel:0909888999">${esc(s.phone || '0909 888 999')}</a></li>
                <li>Email: <a href="mailto:${esc(s.email || 'hotro@thanhcongpc.vn')}">${esc(s.email || 'hotro@thanhcongpc.vn')}</a></li>
              </ul>
            </div>
          </div>
          <div class="footer-bottom">
            <span>© ${new Date().getFullYear()} Công ty TNHH MTV Thương mại Dịch vụ Tin học Thành Công. Đã đăng ký bản quyền.</span>
            <span>Hệ thống gợi ý linh kiện tương thích tự động • Thanh toán an toàn VNĐ</span>
          </div>
        </div>
      </footer>

      <button type="button" class="support-fab" id="btn-support-toggle" aria-label="Chat hỗ trợ">
        ${icons.chat}<span>${isAdmin() ? 'Hộp thư khách' : 'Chat hỗ trợ'}</span>
        <span class="fab-badge" id="chat-fab-badge" style="${(window.AppState.unreadChatCount || 0) > 0 ? '' : 'display:none'}">${window.AppState.unreadChatCount || 0}</span>
      </button>
      <div class="support-popover" id="support-popover" style="display:none">
        <div class="support-popover-head">
          <div>
            <strong style="display:block;font-size:14.5px">${isCustomer() ? 'Trò chuyện với Admin' : 'Hỗ trợ Thành Công PC'}</strong>
            <span style="font-size:12px;color:#93C5FD">Phản hồi trực tuyến 08:00 – 21:00</span>
          </div>
          <button type="button" class="btn-ghost" id="btn-support-close" style="color:#fff;border:0;padding:4px">${icons.close}</button>
        </div>
        <div class="support-popover-body" id="support-popover-body">
          ${isCustomer() ? `
            <div class="chat-messages" id="cust-chat-messages">
              <div style="text-align:center;color:var(--muted);font-size:12.5px;margin:auto">Đang tải lịch sử trò chuyện...</div>
            </div>
            <form class="chat-form" id="cust-chat-form">
              <input class="input" id="cust-chat-input" placeholder="Nhập tin nhắn gửi Admin..." maxlength="2000" required autocomplete="off">
              <button type="submit" class="btn btn-primary btn-sm">Gửi</button>
            </form>
            <div style="display:flex;justify-content:space-between;margin-top:8px;font-size:12px;color:var(--muted)">
              <a href="tel:${esc((s.hotline || '19006868').replace(/\s+/g,''))}">Hotline: ${esc(s.hotline || '1900 6868')}</a>
              <a href="build-pc" data-link style="color:var(--primary);font-weight:600">Build PC tự động</a>
            </div>
          ` : isAdmin() ? `
            <p style="margin:0 0 12px;color:var(--text-secondary)">Bạn đang đăng nhập bằng tài khoản Quản trị viên. Mở hộp thư để xem và trả lời tin nhắn từ khách hàng.</p>
            <a href="admin/chat" class="btn btn-primary btn-block" data-link>${icons.chat}Mở hộp thư khách hàng</a>
          ` : `
            <p style="margin:0 0 12px;color:var(--text-secondary)">Đăng nhập bằng tài khoản khách hàng để nhắn tin trực tiếp với Admin và lưu lịch sử hội thoại.</p>
            <div style="display:flex;flex-direction:column;gap:8px">
              <a href="dang-nhap" class="btn btn-primary btn-block" data-link>${icons.chat}Đăng nhập để chat với Admin</a>
              <a href="tel:${esc((s.hotline || '19006868').replace(/\s+/g,''))}" class="btn btn-soft btn-block">${icons.phone}Gọi ${esc(s.hotline || '1900 6868')}</a>
              <a href="build-pc" class="btn btn-outline btn-block" data-link>${icons.spark}Tự động phối cấu hình theo ngân sách</a>
            </div>
          `}
        </div>
      </div>
    `;
  }

  function renderDrawer() {
    const cats = window.AppState.categories || [];
    const admin = isAdmin();
    return `
      <div class="drawer-backdrop" id="drawer-backdrop" style="display:none"></div>
      <aside class="mobile-drawer" id="mobile-drawer" style="display:none" aria-label="Menu di động">
        <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:16px">
          <strong style="font-size:17px;color:var(--obsidian)">Thành Công PC</strong>
          <button type="button" class="icon-btn" id="btn-close-drawer">${icons.close}</button>
        </div>
        <div style="display:flex;flex-direction:column;gap:4px">
          <a href="./" class="dropdown-item" data-link>Trang chủ</a>
          <a href="san-pham" class="dropdown-item" data-link>Tất cả linh kiện</a>
          <a href="build-pc" class="dropdown-item" data-link>${icons.spark}Build PC theo ngân sách</a>
          <a href="so-sanh" class="dropdown-item" data-link>${icons.compare}So sánh cấu hình</a>
          ${admin ? `<a href="admin" class="dropdown-item" data-link>${icons.chart}Trang Quản trị Admin</a>` : `
            <a href="gio-hang" class="dropdown-item" data-link>${icons.cart}Giỏ hàng</a>
            <a href="don-hang" class="dropdown-item" data-link>${icons.orders}Đơn hàng của tôi</a>
            <a href="yeu-thich" class="dropdown-item" data-link>${icons.heart}Yêu thích</a>
          `}
          <a href="chinh-sach" class="dropdown-item" data-link>${icons.shield}Bảo hành & Đổi trả</a>
          <hr style="border:0;border-top:1px solid var(--border);margin:8px 0">
          <strong style="padding:4px 12px;font-size:12px;color:var(--muted);text-transform:uppercase">Danh mục linh kiện</strong>
          ${cats.map((c) => `<a href="san-pham?category=${encodeURIComponent(c.slug)}" class="dropdown-item" data-link>${esc(c.name)}</a>`).join('')}
        </div>
      </aside>`;
  }

  return { productCard, renderHeader, renderFooter, renderDrawer, isAdmin, isCustomer };
})();
