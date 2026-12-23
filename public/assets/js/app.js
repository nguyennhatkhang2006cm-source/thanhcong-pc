/* Bộ định tuyến phía trình duyệt, đồng bộ phiên & trạng thái ứng dụng */
window.AppState = {
  user: null,
  cartCount: 0,
  favoriteIds: [],
  categories: [],
  store: (window.__APP_CONFIG__ && window.__APP_CONFIG__.store) || {},
  compareIds: JSON.parse(localStorage.getItem('tc_compare_ids') || '[]'),
  pendingCoupon: null,
};

window.App = (() => {
  const { toast } = window.Utils;

  const basePath = () => ((window.__APP_CONFIG__ && window.__APP_CONFIG__.basePath) || '').replace(/\/+$/, '');

  function currentRelPath() {
    let p = window.location.pathname;
    const bp = basePath();
    if (bp && p.startsWith(bp)) p = p.slice(bp.length);
    if (!p.startsWith('/')) p = '/' + p;
    return p.length > 1 ? p.replace(/\/+$/, '') : '/';
  }

  function updateHeaderCounters() {
    const badge = document.getElementById('header-cart-badge');
    if (badge) {
      badge.textContent = String(window.AppState.cartCount || 0);
      badge.style.display = window.AppState.cartCount > 0 ? '' : 'none';
    }
  }

  async function refreshSession() {
    const res = await window.Api.get('api/auth/me');
    const d = res.data || {};
    window.AppState.user = d.user || null;
    window.AppState.cartCount = d.cart_count || 0;
    window.AppState.favoriteIds = d.favorite_ids || [];
    if (d.store_info) window.AppState.store = d.store_info;
    return d;
  }

  function navigate(targetUrl, replace = false) {
    const cleaned = targetUrl === './' ? '' : String(targetUrl).replace(/^\/+/, '');
    const full = (basePath() ? basePath() + '/' : '/') + cleaned;
    if (replace) window.history.replaceState({}, '', full);
    else window.history.pushState({}, '', full);
    window.scrollTo({ top: 0, behavior: 'instant' });
    render();
  }

  function bindShellEvents() {
    // Search
    const searchForm = document.getElementById('global-search-form');
    if (searchForm) {
      searchForm.onsubmit = (e) => {
        e.preventDefault();
        const q = document.getElementById('global-search-input').value.trim();
        navigate(q ? `san-pham?q=${encodeURIComponent(q)}` : 'san-pham');
      };
    }

    // User dropdown
    const btnUser = document.getElementById('btn-user-menu');
    const dd = document.getElementById('user-dropdown');
    if (btnUser && dd) {
      btnUser.onclick = (e) => {
        e.stopPropagation();
        dd.style.display = dd.style.display === 'none' ? 'block' : 'none';
      };
      document.onclick = () => { dd.style.display = 'none'; };
    }

    // Logout
    const btnLogout = document.getElementById('btn-logout');
    if (btnLogout) {
      btnLogout.onclick = async () => {
        try {
          await window.Api.post('api/auth/logout');
          window.AppState.user = null;
          window.AppState.cartCount = 0;
          window.AppState.favoriteIds = [];
          window.AppState.pendingCoupon = null;
          toast('Đã đăng xuất an toàn.', 'success');
          navigate('./');
        } catch (err) { toast(err.message, 'error'); }
      };
    }

    // Mobile drawer
    const openD = document.getElementById('btn-open-drawer');
    const closeD = document.getElementById('btn-close-drawer');
    const dBg = document.getElementById('drawer-backdrop');
    const drawer = document.getElementById('mobile-drawer');
    const setDrawer = (show) => {
      if (dBg) dBg.style.display = show ? 'block' : 'none';
      if (drawer) drawer.style.display = show ? 'block' : 'none';
    };
    if (openD) openD.onclick = () => setDrawer(true);
    if (closeD) closeD.onclick = () => setDrawer(false);
    if (dBg) dBg.onclick = () => setDrawer(false);

    // Support popover
    const supBtn = document.getElementById('btn-support-toggle');
    const supPop = document.getElementById('support-popover');
    const supClose = document.getElementById('btn-support-close');
    if (supBtn && supPop) {
      supBtn.onclick = () => { supPop.style.display = supPop.style.display === 'none' ? 'block' : 'none'; };
    }
    if (supClose && supPop) supClose.onclick = () => { supPop.style.display = 'none'; };
  }

  async function handleAddCart(productId, qty = 1) {
    if (!window.AppState.user) {
      toast('Vui lòng đăng nhập để thêm sản phẩm vào giỏ hàng.', 'info');
      navigate(`dang-nhap?next=${encodeURIComponent(window.location.pathname + window.location.search)}`);
      return false;
    }
    if (window.AppState.user.role_name === 'admin') {
      toast('Tài khoản Quản trị viên không thực hiện mua hàng / giỏ hàng.', 'error');
      return false;
    }
    try {
      const res = await window.Api.post('api/cart/items', { product_id: Number(productId), quantity: Number(qty) });
      window.AppState.cartCount = res.data.total_items || 0;
      updateHeaderCounters();
      toast('Đã thêm sản phẩm vào giỏ hàng!', 'success');
      return true;
    } catch (err) {
      toast(err.message, 'error');
      return false;
    }
  }

  async function handleToggleFavorite(productId, btnEl) {
    if (!window.AppState.user) {
      toast('Vui lòng đăng nhập để lưu sản phẩm yêu thích.', 'info');
      navigate('dang-nhap');
      return;
    }
    if (window.AppState.user.role_name === 'admin') {
      toast('Tài khoản Quản trị viên không sử dụng tính năng yêu thích.', 'error');
      return;
    }
    try {
      const res = await window.Api.post('api/favorites/toggle', { product_id: Number(productId) });
      window.AppState.favoriteIds = res.data.favorite_ids || [];
      if (btnEl) {
        btnEl.classList.toggle('active', res.data.favorited);
        btnEl.innerHTML = res.data.favorited ? window.Utils.icons.heartFill : window.Utils.icons.heart;
      }
      toast(res.message, 'success');
    } catch (err) { toast(err.message, 'error'); }
  }

  function handleToggleCompare(productId, btnEl) {
    const id = Number(productId);
    const list = window.AppState.compareIds;
    const idx = list.indexOf(id);
    if (idx >= 0) {
      list.splice(idx, 1);
      toast('Đã bỏ khỏi danh sách so sánh.', 'info');
    } else {
      if (list.length >= 4) { toast('Chỉ so sánh tối đa 4 sản phẩm cùng lúc.', 'error'); return; }
      list.push(id);
      toast(`Đã thêm vào so sánh (${list.length}/4).`, 'success');
    }
    localStorage.setItem('tc_compare_ids', JSON.stringify(list));
    if (btnEl) btnEl.classList.toggle('active', list.includes(id));
    renderHeaderOnly();
  }

  function renderHeaderOnly() {
    const headerWrap = document.getElementById('shell-header');
    if (headerWrap) {
      headerWrap.innerHTML = window.Components.renderHeader(currentRelPath());
      bindShellEvents();
    }
  }

  async function render() {
    const root = document.getElementById('app');
    const path = currentRelPath();

    // Khu vực Admin tách layout riêng
    if (path === '/admin' || path.startsWith('/admin/')) {
      if (!window.AppState.user) {
        navigate(`dang-nhap?next=${encodeURIComponent(path)}`, true);
        return;
      }
      if (window.AppState.user.role_name !== 'admin') {
        toast('Bạn không có quyền truy cập khu vực Quản trị viên.', 'error');
        navigate('./', true);
        return;
      }
      await window.AdminPages.render(root, path);
      return;
    }

    // Khung Storefront chung
    root.innerHTML = `
      <div id="shell-header">${window.Components.renderHeader(path)}</div>
      ${window.Components.renderDrawer()}
      <main id="page-main"><div class="container" style="padding:48px 20px;text-align:center;color:var(--muted)"><div class="boot-spinner" style="margin:0 auto 12px"></div>Đang tải...</div></main>
      ${window.Components.renderFooter()}
    `;
    bindShellEvents();

    const main = document.getElementById('page-main');
    try {
      if (path === '/') await window.StorePages.home(main);
      else if (path === '/san-pham') await window.StorePages.catalog(main);
      else if (path.startsWith('/san-pham/')) await window.StorePages.productDetail(main, decodeURIComponent(path.slice(10)));
      else if (path === '/build-pc') await window.StorePages.buildPc(main);
      else if (path === '/so-sanh') await window.StorePages.compare(main);
      else if (path === '/gio-hang') await window.StorePages.cart(main);
      else if (path === '/thanh-toan') await window.StorePages.checkout(main);
      else if (path === '/don-hang') await window.StorePages.orders(main);
      else if (path === '/yeu-thich') await window.StorePages.favorites(main);
      else if (path === '/tai-khoan') await window.StorePages.account(main);
      else if (path === '/chinh-sach') window.StorePages.policies(main);
      else if (path === '/dang-nhap') window.StorePages.login(main);
      else if (path === '/dang-ky') window.StorePages.register(main);
      else if (path === '/quen-mat-khau') window.StorePages.forgotPassword(main);
      else if (path === '/reset-password') window.StorePages.resetPassword(main);
      else window.StorePages.notFound(main);
    } catch (err) {
      main.innerHTML = `<div class="container" style="padding:40px 20px"><div class="empty-state"><h3>Không thể tải trang</h3><p>${window.Utils.esc(err.message)}</p><a href="./" class="btn btn-primary" data-link>Về trang chủ</a></div></div>`;
    }
  }

  // Event delegation toàn cục cho link SPA và action nút trên thẻ sản phẩm
  document.addEventListener('click', (e) => {
    const link = e.target.closest('a[data-link]');
    if (link && !e.metaKey && !e.ctrlKey && !e.shiftKey) {
      e.preventDefault();
      navigate(link.getAttribute('href') || './');
      return;
    }
    const actBtn = e.target.closest('[data-action]');
    if (!actBtn) return;
    const action = actBtn.dataset.action;
    const id = actBtn.dataset.id;
    if (action === 'add-cart') handleAddCart(id, 1);
    else if (action === 'fav') handleToggleFavorite(id, actBtn);
    else if (action === 'compare') handleToggleCompare(id, actBtn);
  });

  window.addEventListener('popstate', () => render());

  async function init() {
    try {
      const [, catRes] = await Promise.all([
        refreshSession().catch(() => ({})),
        window.Api.get('api/categories').catch(() => ({ data: [] })),
      ]);
      window.AppState.categories = catRes.data || [];
    } catch (_) {}
    render();
  }

  return { init, navigate, render, refreshSession, updateHeaderCounters, handleAddCart, handleToggleFavorite, handleToggleCompare, currentRelPath };
})();

document.addEventListener('DOMContentLoaded', () => window.App.init());
