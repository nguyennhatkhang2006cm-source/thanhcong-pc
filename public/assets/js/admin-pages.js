/* Toàn bộ phân hệ Quản trị viên (Admin 4.1 – 4.7 + Chat hỗ trợ) */
window.AdminPages = (() => {
  const { esc, vnd, assetUrl, ORDER_STATUS, PAY_METHOD, PAY_STATUS, formatDateTime, icons, toast, openModal, closeModal, renderBankQrBox, renderVatInfoBlock, openPrintableInvoice } = window.Utils;
  let adminChatTimer = null;

  const MENU = [
    { path: '/admin',            label: 'Thống kê & Doanh thu', icon: icons.chart },
    { path: '/admin/products',   label: 'Sản phẩm & Thông số',  icon: icons.box },
    { path: '/admin/categories', label: 'Danh mục linh kiện',   icon: icons.layers },
    { path: '/admin/orders',     label: 'Quản lý đơn hàng',     icon: icons.orders },
    { path: '/admin/customers',  label: 'Khách hàng',           icon: icons.users },
    { path: '/admin/coupons',    label: 'Khuyến mãi / Coupon',  icon: icons.tag },
    { path: '/admin/rules',      label: 'Quy tắc tương thích',  icon: icons.link },
    { path: '/admin/banners',    label: 'Banner & Gợi ý SP',    icon: icons.spark },
    { path: '/admin/chat',       label: 'Tin nhắn hỗ trợ',      icon: icons.chat },
  ];

  function layout(activePath, title, bodyHtml, headerExtra = '') {
    const unread = window.AppState.unreadChatCount || 0;
    return `
      <div class="admin-shell">
        <aside class="admin-sidebar">
          <div class="admin-brand">
            <div class="logo-mark" style="width:36px;height:36px;background:#0062E3">TC</div>
            <div><strong>Thành Công PC</strong><span>Quản trị hệ thống</span></div>
          </div>
          ${MENU.map((m) => `
            <a href="${m.path.slice(1)}" class="admin-nav-btn ${activePath === m.path ? 'active' : ''}" data-link>
              ${m.icon}
              <span style="flex:1">${esc(m.label)}</span>
              ${m.path === '/admin/chat' && unread > 0 ? `<span class="badge badge-danger" style="padding:2px 7px;font-size:11px">${unread}</span>` : ''}
            </a>`).join('')}
          <div class="admin-sidebar-foot">
            <a href="./" class="admin-nav-btn" data-link>${icons.spark}<span>Xem trang khách hàng</span></a>
            <button type="button" class="admin-nav-btn" id="admin-logout">${icons.logout}<span>Đăng xuất</span></button>
          </div>
        </aside>
        <main class="admin-main">
          <div class="admin-topbar">
            <div>
              <h1>${esc(title)}</h1>
              <span style="font-size:13px;color:var(--muted)">Xin chào, <strong>${esc(window.AppState.user?.full_name || 'Admin')}</strong></span>
            </div>
            <div>${headerExtra}</div>
          </div>
          <div id="admin-content">${bodyHtml}</div>
        </main>
      </div>`;
  }

  function bindAdminShell(root) {
    const out = root.querySelector('#admin-logout');
    if (out) {
      out.onclick = async () => {
        await window.Api.post('api/auth/logout');
        window.AppState.user = null;
        window.AppState.cartCount = 0;
        toast('Đã đăng xuất.', 'success');
        window.App.navigate('./');
      };
    }
  }

  function renderRevenueSvg(rows) {
    if (!rows || !rows.length) {
      return `<div style="padding:48px;text-align:center;color:var(--muted)">Chưa có dữ liệu doanh thu trong giai đoạn này.</div>`;
    }
    const W = 760, H = 260, padL = 78, padR = 20, padT = 24, padB = 40;
    const plotW = W - padL - padR;
    const plotH = H - padT - padB;
    const maxVal = Math.max(...rows.map((r) => r.revenue), 1000000);
    const stepW = plotW / rows.length;
    const barW = Math.min(48, Math.max(16, stepW * 0.56));

    const yTicks = [0, 0.25, 0.5, 0.75, 1].map((t) => {
      const y = padT + plotH - t * plotH;
      const val = Math.round((maxVal * t) / 1000000 * 10) / 10;
      return `
        <line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="#E2E8F0" stroke-dasharray="${t === 0 ? '' : '4 4'}"/>
        <text x="${padL - 8}" y="${y + 4}" text-anchor="end" font-size="11" fill="#64748B">${val}tr</text>`;
    }).join('');

    const bars = rows.map((r, i) => {
      const bh = (r.revenue / maxVal) * plotH;
      const x = padL + i * stepW + (stepW - barW) / 2;
      const y = padT + plotH - bh;
      return `
        <g>
          <rect x="${x}" y="${y}" width="${barW}" height="${Math.max(3, bh)}" rx="6" fill="#0062E3">
            <title>${esc(r.label)}: ${vnd(r.revenue)} (${r.orders_count} đơn)</title>
          </rect>
          <text x="${x + barW / 2}" y="${H - 14}" text-anchor="middle" font-size="11.5" fill="#475569">${esc(r.label)}</text>
          ${bh > 22 ? `<text x="${x + barW / 2}" y="${y - 6}" text-anchor="middle" font-size="10.5" font-weight="600" fill="#0F172A">${(r.revenue/1e6).toFixed(1)}tr</text>` : ''}
        </g>`;
    }).join('');

    return `<svg viewBox="0 0 ${W} ${H}" class="chart-svg" role="img" aria-label="Biểu đồ doanh thu">${yTicks}${bars}</svg>`;
  }

  async function dashboard(root, period = 'month') {
    const res = await window.Api.get(`api/admin/stats?period=${period}`);
    const d = res.data;
    const s = d.summary;

    root.innerHTML = layout('/admin', 'Thống kê & Báo cáo doanh thu', `
      <div class="kpi-grid">
        <div class="kpi-card"><span>Tổng doanh thu (trừ hủy)</span><strong style="color:var(--primary)">${vnd(s.total_revenue)}</strong><small>Đã giao: ${vnd(s.delivered_revenue)}</small></div>
        <div class="kpi-card"><span>Tổng đơn hàng</span><strong>${s.total_orders}</strong><small>${s.pending_orders} đơn đang chờ xác nhận</small></div>
        <div class="kpi-card"><span>Khách hàng đăng ký</span><strong>${s.total_customers}</strong><small>Tài khoản khách hàng hoạt động</small></div>
        <div class="kpi-card"><span>Sản phẩm & Tồn kho</span><strong>${s.total_products}</strong><small style="color:var(--warning)">${s.low_stock_count} mã tồn kho ≤ 10</small></div>
      </div>

      <div class="panel">
        <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:12px;margin-bottom:14px">
          <h3 style="margin:0">Biểu đồ doanh thu</h3>
          <div class="tabs" id="chart-period-tabs">
            <button type="button" class="tab-btn ${period === 'day' ? 'active' : ''}" data-period="day">Theo ngày (14 ngày)</button>
            <button type="button" class="tab-btn ${period === 'month' ? 'active' : ''}" data-period="month">Theo tháng</button>
            <button type="button" class="tab-btn ${period === 'year' ? 'active' : ''}" data-period="year">Theo năm</button>
          </div>
        </div>
        ${renderRevenueSvg(d.revenue_chart)}
      </div>

      <div class="detail-split">
        <div class="panel table-wrap">
          <h3>Sản phẩm bán chạy nhất</h3>
          <table class="data-table">
            <thead><tr><th>Sản phẩm</th><th>Đã bán</th><th>Tồn</th></tr></thead>
            <tbody>${d.top_selling.map((p) => `<tr><td><strong>${esc(p.name)}</strong><div style="font-size:11.5px;color:var(--muted)" class="mono">${esc(p.sku)}</div></td><td><strong>${p.sold_count}</strong></td><td>${p.stock}</td></tr>`).join('')}</tbody>
          </table>
        </div>
        <div class="panel table-wrap">
          <h3>Cảnh báo tồn kho thấp</h3>
          <table class="data-table">
            <thead><tr><th>Sản phẩm</th><th>Danh mục</th><th>Tồn</th></tr></thead>
            <tbody>${d.inventory_watch.map((p) => `<tr><td><strong>${esc(p.name)}</strong></td><td>${esc(p.category_name.split('(')[0].trim())}</td><td><span class="badge ${p.stock === 0 ? 'badge-danger' : (p.stock <= 10 ? 'badge-warning' : 'badge-success')}">${p.stock}</span></td></tr>`).join('')}</tbody>
          </table>
        </div>
      </div>`);
    bindAdminShell(root);
    root.querySelectorAll('[data-period]').forEach((b) => { b.onclick = () => dashboard(root, b.dataset.period); });
  }

  async function products(root) {
    const [pRes, cRes] = await Promise.all([
      window.Api.get('api/admin/products'),
      window.Api.get('api/admin/categories'),
    ]);
    const list = pRes.data || [];
    const cats = cRes.data || [];

    root.innerHTML = layout('/admin/products', 'Quản lý sản phẩm & thông số kỹ thuật', `
      <div class="panel table-wrap">
        <table class="data-table">
          <thead><tr><th>Sản phẩm</th><th>Danh mục</th><th>Giá bán</th><th>Tồn kho</th><th>Thông số</th><th style="text-align:right">Thao tác</th></tr></thead>
          <tbody>
            ${list.map((p) => `
              <tr>
                <td>
                  <div class="table-product">
                    <img src="${esc(assetUrl(p.image_url))}" alt="${esc(p.name)}">
                    <div>
                      <strong>${esc(p.name)}</strong>
                      <div style="font-size:12px;color:var(--muted)" class="mono">${esc(p.sku)} • ${esc(p.brand)}</div>
                    </div>
                  </div>
                </td>
                <td>${esc(p.category_name.split('(')[0].trim())}</td>
                <td class="tabular">
                  <strong>${vnd(p.effective_price)}</strong>
                  ${p.sale_price ? `<div style="font-size:11.5px;color:var(--muted);text-decoration:line-through">${vnd(p.price)}</div>` : ''}
                </td>
                <td><span class="badge ${p.stock <= 0 ? 'badge-danger' : (p.stock <= 5 ? 'badge-warning' : 'badge-success')}">${p.stock}</span></td>
                <td><span class="badge badge-primary">${p.specs_count || 0} specs</span></td>
                <td style="text-align:right;white-space:nowrap">
                  <button type="button" class="btn btn-soft btn-sm" data-edit-prod="${p.product_id}">${icons.edit}Sửa</button>
                  <button type="button" class="btn btn-danger btn-sm" data-del-prod="${p.product_id}">${icons.trash}</button>
                </td>
              </tr>`).join('')}
          </tbody>
        </table>
      </div>
    `, `<button type="button" class="btn btn-primary" id="btn-add-prod">${icons.plus}Thêm sản phẩm</button>`);
    bindAdminShell(root);

    const openEditor = async (productId = 0) => {
      let p = { category_id: cats[0]?.category_id || 1, sku: '', name: '', brand: '', origin: 'Chính hãng', warranty_months: 36, price: 0, sale_price: '', stock: 10, short_description: '', description: '', is_featured: 0, is_new: 1, status: 'active', specs: [{ spec_key: 'SOCKET', spec_value: 'LGA1851' }], images: [] };
      if (productId > 0) {
        const dRes = await window.Api.get(`api/admin/products/${productId}`);
        p = dRes.data;
      }

      const drawSpecRows = (arr) => arr.map((sp, i) => `
        <div class="specs-editor-row" data-srow="${i}">
          <input class="input mono sp-key" placeholder="SPEC_KEY (VD: SOCKET)" value="${esc(sp.spec_key)}">
          <input class="input mono sp-val" placeholder="VALUE (VD: LGA1851)" value="${esc(sp.spec_value)}">
          <button type="button" class="btn btn-danger btn-sm rm-spec">Xóa</button>
        </div>`).join('');

      const initialUrlRows = productId > 0
        ? ['']
        : ['', ''];

      const drawUrlRows = (urls) => urls.map((u, idx) => `
        <div class="img-url-row" style="display:flex;gap:8px;margin-bottom:8px;align-items:center">
          <input class="input prod-img-url-inp" placeholder="URL ảnh ${idx === 0 && productId === 0 ? '(chính)' : 'bổ sung'} (VD: assets/images/products/... hoặc https://...)" value="${esc(u)}">
          <button type="button" class="btn btn-danger btn-sm rm-img-url">Xóa</button>
        </div>`).join('');

      const modal = openModal({
        title: productId > 0 ? `Sửa sản phẩm: ${p.sku}` : 'Thêm sản phẩm linh kiện mới',
        large: true,
        bodyHtml: `
          <form id="prod-editor-form">
            <div class="form-grid-3">
              <div class="field"><label>Danh mục *</label><select class="select" name="category_id">${cats.map((c) => `<option value="${c.category_id}" ${Number(p.category_id) === Number(c.category_id) ? 'selected' : ''}>${esc(c.name)}</option>`).join('')}</select></div>
              <div class="field"><label>Mã SKU *</label><input class="input mono" name="sku" value="${esc(p.sku)}" required></div>
              <div class="field"><label>Thương hiệu *</label><input class="input" name="brand" value="${esc(p.brand)}" required></div>
            </div>
            <div class="field"><label>Tên sản phẩm *</label><input class="input" name="name" value="${esc(p.name)}" required></div>
            <div class="form-grid-3">
              <div class="field"><label>Giá gốc (VNĐ) *</label><input type="number" class="input" name="price" value="${esc(p.price)}" required min="1000"></div>
              <div class="field"><label>Giá khuyến mãi (VNĐ)</label><input type="number" class="input" name="sale_price" value="${esc(p.sale_price ?? '')}" min="0"></div>
              <div class="field"><label>Số lượng tồn kho *</label><input type="number" class="input" name="stock" value="${esc(p.stock)}" required min="0"></div>
            </div>
            <div class="form-grid-3">
              <div class="field"><label>Xuất xứ</label><input class="input" name="origin" value="${esc(p.origin || 'Chính hãng')}"></div>
              <div class="field"><label>Bảo hành (tháng)</label><input type="number" class="input" name="warranty_months" value="${esc(p.warranty_months || 36)}"></div>
              <div class="field"><label>Trạng thái</label><select class="select" name="status"><option value="active" ${p.status === 'active' ? 'selected' : ''}>Đang bán</option><option value="inactive" ${p.status === 'inactive' ? 'selected' : ''}>Ngừng bán</option></select></div>
            </div>

            <div class="panel" style="padding:14px;background:var(--surface-alt);margin:0 0 14px">
              <div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap;margin-bottom:10px">
                <div>
                  <strong>Thư viện hình ảnh sản phẩm (hỗ trợ 2–3+ ảnh)</strong>
                  <div style="font-size:12px;color:var(--muted)">Ảnh tải từ máy được lưu bền vững trong MySQL/TiDB Cloud (không mất khi redeploy).</div>
                </div>
                <button type="button" class="btn btn-soft btn-sm" id="btn-add-img-url">${icons.plus}Thêm ô URL ảnh</button>
              </div>

              <div id="prod-gallery-wrap" style="margin-bottom:12px"></div>

              <div style="margin-bottom:10px">
                <label style="font-size:12.5px;font-weight:600;display:block;margin-bottom:6px">Thêm ảnh bằng đường dẫn (URL hoặc assets/...):</label>
                <div id="img-url-list">${drawUrlRows(initialUrlRows)}</div>
              </div>

              <div style="padding-top:10px;border-top:1px dashed var(--border-strong)">
                <label style="font-size:12.5px;font-weight:600;display:block;margin-bottom:6px">Hoặc chọn nhiều file ảnh từ thiết bị (có thể chọn 2–3 ảnh cùng lúc):</label>
                <div style="display:flex;gap:10px;align-items:center;flex-wrap:wrap">
                  <input type="file" id="prod-upload-files" multiple accept="image/jpeg,image/png,image/webp,image/gif">
                  <label style="display:flex;align-items:center;gap:6px;font-size:12.5px;margin:0">
                    <input type="checkbox" id="prod-upload-primary" ${productId === 0 ? 'checked' : ''}> Đặt ảnh tải lên đầu tiên làm ảnh chính
                  </label>
                  ${productId > 0 ? `<button type="button" class="btn btn-soft btn-sm" id="btn-upload-imgs">Tải các ảnh đã chọn lên ngay</button>` : ''}
                </div>
                <div id="prod-pending-previews" class="prod-admin-gallery" style="margin-top:8px"></div>
              </div>
            </div>

            <div class="field"><label>Mô tả ngắn</label><input class="input" name="short_description" value="${esc(p.short_description || '')}"></div>
            <div class="field"><label>Mô tả chi tiết</label><textarea class="textarea" name="description">${esc(p.description || '')}</textarea></div>
            <div style="display:flex;gap:20px;margin-bottom:14px">
              <label style="display:flex;align-items:center;gap:6px"><input type="checkbox" name="is_featured" ${p.is_featured ? 'checked' : ''}> Nổi bật</label>
              <label style="display:flex;align-items:center;gap:6px"><input type="checkbox" name="is_new" ${p.is_new ? 'checked' : ''}> Sản phẩm mới</label>
            </div>
            <div class="panel" style="padding:14px;background:var(--surface-alt);margin:0">
              <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:10px">
                <strong>Thông số chuẩn hóa (ProductSpecs — phục vụ gợi ý tương thích)</strong>
                <button type="button" class="btn btn-soft btn-sm" id="btn-add-spec">${icons.plus}Thêm dòng</button>
              </div>
              <div id="specs-editor-list">${drawSpecRows(p.specs && p.specs.length ? p.specs : [{ spec_key: '', spec_value: '' }])}</div>
              <small style="color:var(--muted)">Khóa phổ biến: SOCKET (LGA1851/LGA1700/AM5), CHIPSET, RAM_TYPE (DDR5), STORAGE_INTERFACE (NVME_M2/SATA), FORM_FACTOR_TIER (1/2/3), MIN_PSU, WATTAGE, TDP, IGPU.</small>
            </div>
            <div style="display:flex;justify-content:flex-end;gap:10px;margin-top:18px">
              <button type="button" class="btn btn-outline" id="btn-cancel-prod">Hủy</button>
              <button type="submit" class="btn btn-primary">Lưu sản phẩm</button>
            </div>
          </form>`,
      });

      const galleryWrap = modal.el.querySelector('#prod-gallery-wrap');
      const renderGallery = () => {
        const imgs = p.images || [];
        if (!imgs.length) {
          galleryWrap.innerHTML = productId > 0
            ? `<div style="font-size:12.5px;color:var(--muted)">Sản phẩm hiện chưa có ảnh nào. Hãy tải 2–3 ảnh từ thiết bị hoặc nhập URL bên dưới.</div>`
            : '';
          return;
        }
        galleryWrap.innerHTML = `
          <div style="font-size:12.5px;font-weight:600;margin-bottom:6px">Ảnh hiện có (${imgs.length} ảnh):</div>
          <div class="prod-admin-gallery">
            ${imgs.map((im, idx) => `
              <div class="prod-admin-thumb-card">
                <img src="${esc(assetUrl(im.image_url))}" alt="Ảnh ${idx + 1}">
                <div style="display:flex;align-items:center;justify-content:space-between;gap:4px;margin-top:6px">
                  <span class="badge ${Number(im.is_primary) ? 'badge-primary' : 'badge-neutral'}" style="font-size:10.5px;padding:2px 6px">${Number(im.is_primary) ? 'Ảnh chính' : `Ảnh #${idx + 1}`}</span>
                  <button type="button" class="btn btn-danger btn-sm" style="padding:2px 6px;font-size:11px" data-del-img="${im.image_id}">Xóa</button>
                </div>
                ${!Number(im.is_primary) ? `<button type="button" class="btn btn-soft btn-sm" style="width:100%;margin-top:5px;padding:3px 6px;font-size:11px" data-pri-img="${im.image_id}">Đặt ảnh chính</button>` : ''}
              </div>`).join('')}
          </div>`;

        galleryWrap.querySelectorAll('[data-del-img]').forEach((btn) => {
          btn.onclick = async () => {
            if (!confirm('Xóa ảnh này khỏi sản phẩm?')) return;
            try {
              await window.Api.del(`api/admin/images/${btn.dataset.delImg}`);
              const ref = await window.Api.get(`api/admin/products/${productId}`);
              p.images = ref.data.images || [];
              renderGallery();
              toast('Đã xóa ảnh.', 'success');
            } catch (err) { toast(err.message, 'error'); }
          };
        });
        galleryWrap.querySelectorAll('[data-pri-img]').forEach((btn) => {
          btn.onclick = async () => {
            try {
              await window.Api.put(`api/admin/images/${btn.dataset.priImg}/primary`, {});
              const ref = await window.Api.get(`api/admin/products/${productId}`);
              p.images = ref.data.images || [];
              renderGallery();
              toast('Đã đặt làm ảnh chính.', 'success');
            } catch (err) { toast(err.message, 'error'); }
          };
        });
      };
      renderGallery();

      const urlListEl = modal.el.querySelector('#img-url-list');
      const bindUrlRm = () => urlListEl.querySelectorAll('.rm-img-url').forEach((b) => {
        b.onclick = () => {
          if (urlListEl.querySelectorAll('.img-url-row').length > 1) {
            b.closest('.img-url-row').remove();
          } else {
            b.closest('.img-url-row').querySelector('input').value = '';
          }
        };
      });
      bindUrlRm();
      modal.el.querySelector('#btn-add-img-url').onclick = () => {
        urlListEl.insertAdjacentHTML('beforeend', drawUrlRows(['']));
        bindUrlRm();
      };

      const filesInput = modal.el.querySelector('#prod-upload-files');
      const pendingPreviewEl = modal.el.querySelector('#prod-pending-previews');
      if (filesInput && pendingPreviewEl) {
        filesInput.onchange = () => {
          const files = Array.from(filesInput.files || []);
          pendingPreviewEl.innerHTML = files.map((f, i) => `
            <div class="prod-admin-thumb-card">
              <img src="${URL.createObjectURL(f)}" alt="Preview ${i + 1}">
              <div style="font-size:11px;color:var(--muted);margin-top:4px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${esc(f.name)}</div>
            </div>`).join('');
        };
      }

      const uploadSelectedFiles = async (targetPid) => {
        const files = Array.from(filesInput?.files || []);
        if (!files.length) return 0;
        const firstAsPrimary = !!modal.el.querySelector('#prod-upload-primary')?.checked;
        for (let i = 0; i < files.length; i++) {
          const fd = new FormData();
          fd.append('image', files[i]);
          fd.append('is_primary', (firstAsPrimary && i === 0) ? '1' : '0');
          await window.Api.upload(`api/admin/products/${targetPid}/images`, fd);
        }
        filesInput.value = '';
        if (pendingPreviewEl) pendingPreviewEl.innerHTML = '';
        return files.length;
      };

      const upBtn = modal.el.querySelector('#btn-upload-imgs');
      if (upBtn) {
        upBtn.onclick = async () => {
          if (!filesInput.files.length) { toast('Vui lòng chọn ít nhất 1 file ảnh.', 'error'); return; }
          upBtn.disabled = true;
          try {
            const cnt = await uploadSelectedFiles(productId);
            const ref = await window.Api.get(`api/admin/products/${productId}`);
            p.images = ref.data.images || [];
            renderGallery();
            toast(`Đã tải lên ${cnt} ảnh bền vững vào CSDL!`, 'success');
          } catch (err) { toast(err.message, 'error'); }
          finally { upBtn.disabled = false; }
        };
      }

      const specList = modal.el.querySelector('#specs-editor-list');
      const bindRm = () => specList.querySelectorAll('.rm-spec').forEach((b) => { b.onclick = () => b.closest('.specs-editor-row').remove(); });
      bindRm();
      modal.el.querySelector('#btn-add-spec').onclick = () => {
        specList.insertAdjacentHTML('beforeend', drawSpecRows([{ spec_key: '', spec_value: '' }]));
        bindRm();
      };
      modal.el.querySelector('#btn-cancel-prod').onclick = modal.close;

      modal.el.querySelector('#prod-editor-form').onsubmit = async (e) => {
        e.preventDefault();
        const fd = new FormData(e.target);
        const specs = Array.from(specList.querySelectorAll('.specs-editor-row')).map((r) => ({
          spec_key: r.querySelector('.sp-key').value.trim(),
          spec_value: r.querySelector('.sp-val').value.trim(),
        })).filter((x) => x.spec_key && x.spec_value);

        const urlImages = Array.from(urlListEl.querySelectorAll('.prod-img-url-inp'))
          .map((inp) => inp.value.trim())
          .filter((u) => u !== '');

        const payload = {
          category_id: Number(fd.get('category_id')),
          sku: fd.get('sku'),
          name: fd.get('name'),
          brand: fd.get('brand'),
          origin: fd.get('origin'),
          warranty_months: Number(fd.get('warranty_months')),
          price: Number(fd.get('price')),
          sale_price: fd.get('sale_price') === '' ? null : Number(fd.get('sale_price')),
          stock: Number(fd.get('stock')),
          short_description: fd.get('short_description'),
          description: fd.get('description'),
          status: fd.get('status'),
          images: urlImages,
          is_featured: !!fd.get('is_featured'),
          is_new: !!fd.get('is_new'),
          specs,
        };
        try {
          const saveRes = productId > 0
            ? await window.Api.put(`api/admin/products/${productId}`, payload)
            : await window.Api.post('api/admin/products', payload);
          const savedId = productId > 0 ? productId : saveRes.data?.product_id;
          if (savedId && filesInput?.files?.length) {
            await uploadSelectedFiles(savedId);
          }
          closeModal();
          toast('Đã lưu sản phẩm và hình ảnh thành công!', 'success');
          products(root);
        } catch (err) { toast(err.message, 'error'); }
      };
    };

    root.querySelector('#btn-add-prod').onclick = () => openEditor(0);
    root.querySelectorAll('[data-edit-prod]').forEach((b) => { b.onclick = () => openEditor(Number(b.dataset.editProd)); });
    root.querySelectorAll('[data-del-prod]').forEach((b) => {
      b.onclick = async () => {
        if (!confirm('Xóa (hoặc ngừng kinh doanh nếu đã có trong đơn hàng) sản phẩm này?')) return;
        try {
          const r = await window.Api.del(`api/admin/products/${b.dataset.delProd}`);
          toast(r.message, 'success');
          products(root);
        } catch (err) { toast(err.message, 'error'); }
      };
    });
  }

  async function categories(root) {
    const res = await window.Api.get('api/admin/categories');
    const list = res.data || [];
    root.innerHTML = layout('/admin/categories', 'Quản lý danh mục sản phẩm', `
      <div class="panel table-wrap">
        <table class="data-table">
          <thead><tr><th>Thứ tự</th><th>Ảnh</th><th>Tên danh mục</th><th>Mã chuẩn</th><th>Số sản phẩm</th><th>Trạng thái</th><th style="text-align:right">Thao tác</th></tr></thead>
          <tbody>
            ${list.map((c) => `
              <tr>
                <td>${c.sort_order}</td>
                <td>
                  <img src="${esc(assetUrl(c.image_url || ''))}" alt="${esc(c.name)}" style="width:46px;height:46px;object-fit:cover;border-radius:8px;border:1px solid var(--border);background:var(--surface-alt)">
                </td>
                <td><strong>${esc(c.name)}</strong><div style="font-size:12px;color:var(--muted)">${esc(c.description || '')}</div></td>
                <td class="mono">${esc(c.code)}</td>
                <td>${c.product_count}</td>
                <td><span class="badge ${Number(c.is_active) ? 'badge-success' : 'badge-neutral'}">${Number(c.is_active) ? 'Hiển thị' : 'Ẩn'}</span></td>
                <td style="text-align:right;white-space:nowrap">
                  <button type="button" class="btn btn-soft btn-sm" data-ecat="${c.category_id}">Sửa & Đổi ảnh</button>
                  <button type="button" class="btn btn-danger btn-sm" data-dcat="${c.category_id}">${icons.trash}</button>
                </td>
              </tr>`).join('')}
          </tbody>
        </table>
      </div>
    `, `<button type="button" class="btn btn-primary" id="btn-add-cat">${icons.plus}Thêm danh mục</button>`);
    bindAdminShell(root);

    const openCat = (c = { category_id: 0, name: '', code: '', description: '', image_url: '', sort_order: 11, is_active: 1 }) => {
      const m = openModal({
        title: c.category_id ? `Sửa danh mục: ${c.name}` : 'Thêm danh mục mới',
        bodyHtml: `
          <form id="cat-form">
            <div class="form-grid-2">
              <div class="field"><label>Tên danh mục *</label><input class="input" name="name" value="${esc(c.name)}" required></div>
              <div class="field"><label>Mã chuẩn *</label><input class="input mono" name="code" value="${esc(c.code)}" required></div>
            </div>
            <div class="field"><label>Mô tả</label><input class="input" name="description" value="${esc(c.description || '')}"></div>
            <div class="form-grid-2" style="align-items:start">
              <div class="field">
                <label>Đường dẫn ảnh danh mục (URL hoặc assets/...)</label>
                <input class="input" name="image_url" id="cat-img-url" value="${esc(c.image_url || '')}" placeholder="assets/images/products/cpu-intel.jpg">
              </div>
              <div class="field">
                <label>Hoặc tải ảnh từ máy (lưu bền vững MySQL)</label>
                <input class="input" type="file" id="cat-img-file" accept="image/jpeg,image/png,image/webp,image/gif">
                <small style="color:var(--muted)">Chọn file ảnh để tự động upload & cập nhật ngay khi bấm Lưu.</small>
              </div>
            </div>
            <div id="cat-img-preview-wrap" style="margin-bottom:14px;display:${c.image_url ? 'flex' : 'none'};align-items:center;gap:12px;padding:10px;border:1px solid var(--border);border-radius:10px;background:var(--surface-alt)">
              <img id="cat-img-preview" src="${esc(assetUrl(c.image_url || ''))}" alt="Xem trước ảnh danh mục" style="width:64px;height:64px;object-fit:cover;border-radius:8px;border:1px solid var(--border)">
              <span style="font-size:12.5px;color:var(--text-secondary)">Xem trước ảnh đại diện danh mục trên trang chủ</span>
            </div>
            <div class="form-grid-2">
              <div class="field"><label>Thứ tự hiển thị</label><input type="number" class="input" name="sort_order" value="${c.sort_order}"></div>
              <div class="field"><label>Trạng thái</label><select class="select" name="is_active"><option value="1" ${Number(c.is_active) ? 'selected' : ''}>Hiển thị</option><option value="0" ${!Number(c.is_active) ? 'selected' : ''}>Ẩn</option></select></div>
            </div>
            <div style="display:flex;justify-content:flex-end;gap:10px"><button type="submit" class="btn btn-primary">Lưu danh mục</button></div>
          </form>`,
      });
      const urlInp = m.el.querySelector('#cat-img-url');
      const fileInp = m.el.querySelector('#cat-img-file');
      const prevWrap = m.el.querySelector('#cat-img-preview-wrap');
      const prevImg = m.el.querySelector('#cat-img-preview');
      if (urlInp) {
        urlInp.oninput = () => {
          const val = urlInp.value.trim();
          if (val) { prevImg.src = assetUrl(val); prevWrap.style.display = 'flex'; }
          else if (!fileInp.files.length) { prevWrap.style.display = 'none'; }
        };
      }
      if (fileInp) {
        fileInp.onchange = () => {
          if (fileInp.files && fileInp.files[0]) {
            prevImg.src = URL.createObjectURL(fileInp.files[0]);
            prevWrap.style.display = 'flex';
          }
        };
      }
      m.el.querySelector('#cat-form').onsubmit = async (e) => {
        e.preventDefault();
        const fd = new FormData(e.target);
        const body = {
          name: fd.get('name'),
          code: fd.get('code'),
          description: fd.get('description'),
          image_url: fd.get('image_url'),
          sort_order: Number(fd.get('sort_order')),
          is_active: Number(fd.get('is_active')),
        };
        try {
          const saveRes = c.category_id
            ? await window.Api.put(`api/admin/categories/${c.category_id}`, body)
            : await window.Api.post('api/admin/categories', body);
          const savedId = c.category_id || saveRes.data?.category_id;
          if (savedId && fileInp && fileInp.files && fileInp.files[0]) {
            const upFd = new FormData();
            upFd.append('image', fileInp.files[0]);
            await window.Api.upload(`api/admin/categories/${savedId}/image`, upFd);
          }
          const catSync = await window.Api.get('api/categories').catch(() => null);
          if (catSync && catSync.data) window.AppState.categories = catSync.data;
          closeModal();
          toast('Đã lưu danh mục & cập nhật ảnh thành công.', 'success');
          categories(root);
        } catch (err) { toast(err.message, 'error'); }
      };
    };
    root.querySelector('#btn-add-cat').onclick = () => openCat();
    root.querySelectorAll('[data-ecat]').forEach((b) => { b.onclick = () => openCat(list.find((x) => Number(x.category_id) === Number(b.dataset.ecat))); });
    root.querySelectorAll('[data-dcat]').forEach((b) => {
      b.onclick = async () => {
        if (!confirm('Xóa danh mục này?')) return;
        try { await window.Api.del(`api/admin/categories/${b.dataset.dcat}`); toast('Đã xóa danh mục.', 'success'); categories(root); }
        catch (err) { toast(err.message, 'error'); }
      };
    });
  }

  async function orders(root, filterStatus = '') {
    const res = await window.Api.get(`api/admin/orders${filterStatus ? `?status=${filterStatus}` : ''}`);
    const list = res.data || [];
    root.innerHTML = layout('/admin/orders', 'Quản lý đơn hàng', `
      <div class="tabs" style="margin-bottom:16px">
        ${[['','Tất cả'],['pending','Chờ xác nhận'],['confirmed','Đã xác nhận'],['shipping','Đang giao'],['delivered','Giao thành công'],['cancelled','Đã hủy']].map(([k,l]) =>
          `<button type="button" class="tab-btn ${filterStatus === k ? 'active' : ''}" data-ost="${k}">${l}</button>`).join('')}
      </div>
      <div class="panel table-wrap">
        <table class="data-table">
          <thead><tr><th>Mã đơn</th><th>Khách hàng</th><th>Ngày đặt (GMT+7)</th><th>Tổng tiền</th><th>Thanh toán</th><th>Trạng thái</th><th style="text-align:right">Cập nhật</th></tr></thead>
          <tbody>
            ${list.length ? list.map((o) => {
              const st = ORDER_STATUS[o.status] || { label: o.status, cls: 'badge-neutral' };
              const ps = PAY_STATUS[o.payment_status] || { label: '—', cls: 'badge-neutral' };
              return `
                <tr>
                  <td class="mono"><strong>${esc(o.order_code)}</strong>${Number(o.need_vat_invoice) ? ` <span class="badge badge-primary" style="font-size:10.5px">VAT</span>` : ''}</td>
                  <td><strong>${esc(o.customer_name)}</strong><div style="font-size:12px;color:var(--muted)">${esc(o.customer_phone)}</div></td>
                  <td>${esc(formatDateTime(o.created_at))}</td>
                  <td class="tabular"><strong>${vnd(o.total_amount)}</strong></td>
                  <td><span class="badge ${ps.cls}">${esc(ps.label)}</span></td>
                  <td><span class="badge ${st.cls}">${esc(st.label)}</span></td>
                  <td style="text-align:right;white-space:nowrap">
                    <button type="button" class="btn btn-soft btn-sm" data-aord="${o.order_id}">Chi tiết / Xử lý</button>
                  </td>
                </tr>`;
            }).join('') : `<tr><td colspan="7" style="text-align:center;color:var(--muted);padding:32px">Chưa có đơn hàng nào.</td></tr>`}
          </tbody>
        </table>
      </div>`);
    bindAdminShell(root);
    root.querySelectorAll('[data-ost]').forEach((b) => { b.onclick = () => orders(root, b.dataset.ost); });
    root.querySelectorAll('[data-aord]').forEach((b) => {
      b.onclick = async () => {
        const dRes = await window.Api.get(`api/admin/orders/${b.dataset.aord}`);
        const o = dRes.data;
        const m = openModal({
          title: `Xử lý đơn hàng ${o.order_code}`,
          large: true,
          bodyHtml: `
            <div class="info-kv-grid" style="margin-bottom:16px">
              <div class="info-kv"><span>Khách hàng</span><strong>${esc(o.customer_name)} (${esc(o.customer_phone)})</strong></div>
              <div class="info-kv"><span>Ngày đặt (GMT+7)</span><strong>${esc(formatDateTime(o.created_at))}</strong></div>
              <div class="info-kv"><span>Địa chỉ giao</span><strong>${esc(o.shipping_address)}</strong></div>
              <div class="info-kv"><span>Thanh toán</span><strong>${esc(PAY_METHOD[o.payment_method] || o.payment_method)} • ${esc(PAY_STATUS[o.payment_status]?.label || '')}</strong></div>
            </div>
            ${o.bank_info ? renderBankQrBox(o.bank_info, o.payment_status) : ''}
            ${renderVatInfoBlock(o)}
            <table class="data-table" style="margin:14px 0 16px">
              <thead><tr><th>Sản phẩm</th><th>SL</th><th style="text-align:right">Thành tiền</th></tr></thead>
              <tbody>${o.items.map((it) => `<tr><td>${esc(it.product_name)} <span class="mono" style="color:var(--muted)">(${esc(it.product_sku)})</span></td><td>${it.quantity}</td><td style="text-align:right" class="tabular">${vnd(it.line_total)}</td></tr>`).join('')}</tbody>
            </table>
            <div style="text-align:right;font-size:17px;margin-bottom:18px">Tổng cộng: <strong class="tabular" style="color:var(--primary)">${vnd(o.total_amount)}</strong></div>
            <div style="display:flex;gap:8px;flex-wrap:wrap;justify-content:space-between;align-items:center">
              <div style="display:flex;gap:8px;flex-wrap:wrap">
                <button type="button" class="btn btn-soft" id="btn-adm-print-inv">Xem / In hóa đơn (PDF)</button>
                ${o.payment_status !== 'paid' && o.status !== 'cancelled' ? `<button type="button" class="btn btn-success" data-setpay="paid">Xác nhận đã thanh toán</button>` : ''}
                ${o.payment_status === 'paid' && o.status !== 'cancelled' ? `<button type="button" class="btn btn-outline btn-sm" data-setpay="unpaid">Đánh dấu chưa TT</button>` : ''}
              </div>
              <div style="display:flex;gap:8px;flex-wrap:wrap">
                ${o.status === 'pending' ? `<button type="button" class="btn btn-primary" data-setst="confirmed">Xác nhận đơn</button>` : ''}
                ${o.status === 'confirmed' ? `<button type="button" class="btn btn-primary" data-setst="shipping">Chuyển sang Đang giao</button>` : ''}
                ${(o.status === 'shipping' || o.status === 'confirmed') ? `<button type="button" class="btn btn-success" data-setst="delivered">Xác nhận giao thành công</button>` : ''}
                ${o.status !== 'delivered' && o.status !== 'cancelled' ? `<button type="button" class="btn btn-danger" data-setst="cancelled">Hủy đơn hàng</button>` : ''}
              </div>
            </div>`,
        });
        m.el.querySelector('#btn-adm-print-inv').onclick = () => openPrintableInvoice(o);
        m.el.querySelectorAll('[data-setpay]').forEach((pb) => {
          pb.onclick = async () => {
            try {
              await window.Api.put(`api/admin/orders/${o.order_id}/payment`, { payment_status: pb.dataset.setpay });
              closeModal();
              toast('Đã cập nhật trạng thái thanh toán!', 'success');
              orders(root, filterStatus);
            } catch (err) { toast(err.message, 'error'); }
          };
        });
        m.el.querySelectorAll('[data-setst]').forEach((sb) => {
          sb.onclick = async () => {
            try {
              await window.Api.put(`api/admin/orders/${o.order_id}/status`, { status: sb.dataset.setst });
              closeModal();
              toast('Đã cập nhật trạng thái đơn hàng.', 'success');
              orders(root, filterStatus);
            } catch (err) { toast(err.message, 'error'); }
          };
        });
      };
    });
  }

  async function customers(root) {
    const res = await window.Api.get('api/admin/customers');
    const list = res.data || [];
    root.innerHTML = layout('/admin/customers', 'Quản lý khách hàng', `
      <div class="panel table-wrap">
        <table class="data-table">
          <thead><tr><th>Khách hàng</th><th>Điện thoại</th><th>Số đơn</th><th>Tổng chi tiêu</th><th>Trạng thái</th><th style="text-align:right">Thao tác</th></tr></thead>
          <tbody>
            ${list.map((u) => `
              <tr>
                <td><strong>${esc(u.full_name)}</strong><div style="font-size:12px;color:var(--muted)">${esc(u.email)}</div></td>
                <td>${esc(u.phone || '—')}</td>
                <td>${u.orders_count}</td>
                <td class="tabular"><strong>${vnd(u.total_spent)}</strong></td>
                <td><span class="badge ${u.is_locked ? 'badge-danger' : 'badge-success'}">${u.is_locked ? 'Đã khóa' : 'Hoạt động'}</span></td>
                <td style="text-align:right;white-space:nowrap">
                  <button type="button" class="btn btn-soft btn-sm" data-chist="${u.user_id}" data-cname="${esc(u.full_name)}">Lịch sử mua</button>
                  <button type="button" class="btn ${u.is_locked ? 'btn-success' : 'btn-danger'} btn-sm" data-clock="${u.user_id}" data-val="${u.is_locked ? 0 : 1}">${u.is_locked ? 'Mở khóa' : 'Khóa'}</button>
                </td>
              </tr>`).join('')}
          </tbody>
        </table>
      </div>`);
    bindAdminShell(root);
    root.querySelectorAll('[data-clock]').forEach((b) => {
      b.onclick = async () => {
        await window.Api.put(`api/admin/customers/${b.dataset.clock}`, { is_locked: Number(b.dataset.val) });
        toast('Đã cập nhật trạng thái tài khoản.', 'success');
        customers(root);
      };
    });
    root.querySelectorAll('[data-chist]').forEach((b) => {
      b.onclick = async () => {
        const hRes = await window.Api.get(`api/admin/customers/${b.dataset.chist}/orders`);
        const ords = hRes.data || [];
        openModal({
          title: `Lịch sử mua hàng: ${b.dataset.cname}`,
          bodyHtml: ords.length
            ? `<table class="data-table"><thead><tr><th>Mã đơn</th><th>Ngày</th><th>Tổng tiền</th><th>Trạng thái</th></tr></thead><tbody>${ords.map((o) => `<tr><td class="mono">${esc(o.order_code)}</td><td>${esc(formatDateTime(o.created_at))}</td><td class="tabular">${vnd(o.total_amount)}</td><td><span class="badge ${ORDER_STATUS[o.status]?.cls || 'badge-neutral'}">${esc(ORDER_STATUS[o.status]?.label || o.status)}</span></td></tr>`).join('')}</tbody></table>`
            : `<p style="color:var(--muted)">Khách hàng chưa phát sinh đơn hàng nào.</p>`,
        });
      };
    });
  }

  async function coupons(root) {
    const res = await window.Api.get('api/admin/coupons');
    const list = res.data || [];
    root.innerHTML = layout('/admin/coupons', 'Quản lý mã giảm giá (Khuyến mãi)', `
      <div class="panel table-wrap">
        <table class="data-table">
          <thead><tr><th>Mã</th><th>Mô tả</th><th>Mức giảm</th><th>Đơn tối thiểu</th><th>Đã dùng</th><th>Trạng thái</th><th style="text-align:right">Thao tác</th></tr></thead>
          <tbody>
            ${list.map((c) => `
              <tr>
                <td class="mono"><strong style="color:var(--primary)">${esc(c.code)}</strong></td>
                <td>${esc(c.description || '')}<div style="font-size:11.5px;color:var(--muted)">${esc(formatDateTime(c.start_at))} → ${esc(formatDateTime(c.end_at))}</div></td>
                <td class="tabular"><strong>${c.discount_type === 'percent' ? `${c.discount_value}%` : vnd(c.discount_value)}</strong>${c.max_discount ? `<div style="font-size:11px;color:var(--muted)">Tối đa ${vnd(c.max_discount)}</div>` : ''}</td>
                <td class="tabular">${vnd(c.min_order_amount)}</td>
                <td>${c.used_count}/${c.usage_limit ?? '∞'}</td>
                <td><span class="badge ${Number(c.is_active) ? 'badge-success' : 'badge-neutral'}">${Number(c.is_active) ? 'Hoạt động' : 'Tắt'}</span></td>
                <td style="text-align:right;white-space:nowrap">
                  <button type="button" class="btn btn-soft btn-sm" data-ecp="${c.coupon_id}">Sửa</button>
                  <button type="button" class="btn btn-danger btn-sm" data-dcp="${c.coupon_id}">${icons.trash}</button>
                </td>
              </tr>`).join('')}
          </tbody>
        </table>
      </div>
    `, `<button type="button" class="btn btn-primary" id="btn-add-cp">${icons.plus}Tạo mã giảm giá</button>`);
    bindAdminShell(root);

    const openCp = (c = { coupon_id: 0, code: '', description: '', discount_type: 'fixed', discount_value: 200000, max_discount: '', min_order_amount: 2000000, usage_limit: 50, start_at: '2026-01-01 00:00:00', end_at: '2028-12-31 23:59:59', is_active: 1 }) => {
      const m = openModal({
        title: c.coupon_id ? `Sửa mã ${c.code}` : 'Tạo mã giảm giá mới',
        bodyHtml: `
          <form id="cp-form">
            <div class="form-grid-2">
              <div class="field"><label>Mã coupon *</label><input class="input mono" name="code" value="${esc(c.code)}" required></div>
              <div class="field"><label>Loại giảm</label><select class="select" name="discount_type"><option value="fixed" ${c.discount_type === 'fixed' ? 'selected' : ''}>Số tiền cố định (VNĐ)</option><option value="percent" ${c.discount_type === 'percent' ? 'selected' : ''}>Phần trăm (%)</option></select></div>
            </div>
            <div class="field"><label>Mô tả chương trình</label><input class="input" name="description" value="${esc(c.description || '')}"></div>
            <div class="form-grid-3">
              <div class="field"><label>Giá trị giảm *</label><input type="number" class="input" name="discount_value" value="${c.discount_value}" required></div>
              <div class="field"><label>Giảm tối đa (nếu %)</label><input type="number" class="input" name="max_discount" value="${esc(c.max_discount ?? '')}"></div>
              <div class="field"><label>Đơn tối thiểu</label><input type="number" class="input" name="min_order_amount" value="${c.min_order_amount}"></div>
            </div>
            <div class="form-grid-3">
              <div class="field"><label>Giới hạn lượt</label><input type="number" class="input" name="usage_limit" value="${esc(c.usage_limit ?? '')}"></div>
              <div class="field"><label>Bắt đầu</label><input class="input" name="start_at" value="${esc(String(c.start_at).slice(0,19))}"></div>
              <div class="field"><label>Kết thúc</label><input class="input" name="end_at" value="${esc(String(c.end_at).slice(0,19))}"></div>
            </div>
            <div style="display:flex;justify-content:space-between;align-items:center">
              <label style="display:flex;align-items:center;gap:6px"><input type="checkbox" name="is_active" ${Number(c.is_active) ? 'checked' : ''}> Kích hoạt ngay</label>
              <button type="submit" class="btn btn-primary">Lưu mã giảm giá</button>
            </div>
          </form>`,
      });
      m.el.querySelector('#cp-form').onsubmit = async (e) => {
        e.preventDefault();
        const fd = new FormData(e.target);
        const body = { code: fd.get('code'), description: fd.get('description'), discount_type: fd.get('discount_type'), discount_value: Number(fd.get('discount_value')), max_discount: fd.get('max_discount') || null, min_order_amount: Number(fd.get('min_order_amount')), usage_limit: fd.get('usage_limit') || null, start_at: fd.get('start_at'), end_at: fd.get('end_at'), is_active: !!fd.get('is_active') };
        try {
          if (c.coupon_id) await window.Api.put(`api/admin/coupons/${c.coupon_id}`, body);
          else await window.Api.post('api/admin/coupons', body);
          closeModal();
          toast('Đã lưu mã giảm giá.', 'success');
          coupons(root);
        } catch (err) { toast(err.message, 'error'); }
      };
    };
    root.querySelector('#btn-add-cp').onclick = () => openCp();
    root.querySelectorAll('[data-ecp]').forEach((b) => { b.onclick = () => openCp(list.find((x) => Number(x.coupon_id) === Number(b.dataset.ecp))); });
    root.querySelectorAll('[data-dcp]').forEach((b) => {
      b.onclick = async () => {
        if (!confirm('Xóa mã giảm giá này?')) return;
        await window.Api.del(`api/admin/coupons/${b.dataset.dcp}`);
        toast('Đã xóa mã.', 'success');
        coupons(root);
      };
    });
  }

  async function rules(root) {
    const [rRes, cRes] = await Promise.all([
      window.Api.get('api/admin/compatibility-rules'),
      window.Api.get('api/admin/categories'),
    ]);
    const list = rRes.data || [];
    const cats = cRes.data || [];

    root.innerHTML = layout('/admin/rules', 'Quản lý quy tắc tương thích linh kiện', `
      <div class="panel" style="background:var(--primary-soft);border-color:var(--primary-soft-border);margin-bottom:18px">
        <p style="margin:0;color:var(--obsidian);font-size:13.5px"><strong>Cơ chế động:</strong> Khu vực <em>"Linh kiện tương thích gợi ý"</em>&nbsp;trên trang chi tiết sản phẩm đọc trực tiếp từ bảng <code>compatibility_rules</code> dưới đây. Thay đổi tại đây có hiệu lực ngay lập tức!</p>
      </div>
      <div class="panel table-wrap">
        <table class="data-table">
          <thead><tr><th>ID</th><th>Danh mục nguồn</th><th>Khóa thông số nguồn</th><th>Phép so khớp</th><th>Danh mục đích</th><th>Khóa thông số đích</th><th style="text-align:right">Thao tác</th></tr></thead>
          <tbody>
            ${list.map((r) => `
              <tr>
                <td class="mono">#${r.rule_id}</td>
                <td><strong>${esc(r.source_category_name)}</strong></td>
                <td class="mono">${esc(r.source_spec_key)}</td>
                <td><span class="badge ${r.match_type === '>=' ? 'badge-warning' : 'badge-success'} mono">${r.match_type === '>=' ? 'đích ≥ nguồn' : 'bằng (=)'}</span></td>
                <td><strong>${esc(r.target_category_name)}</strong></td>
                <td class="mono">${esc(r.target_spec_key)}</td>
                <td style="text-align:right;white-space:nowrap">
                  <button type="button" class="btn btn-soft btn-sm" data-erule="${r.rule_id}">Sửa</button>
                  <button type="button" class="btn btn-danger btn-sm" data-drule="${r.rule_id}">${icons.trash}</button>
                </td>
              </tr>`).join('')}
          </tbody>
        </table>
      </div>
    `, `<button type="button" class="btn btn-primary" id="btn-add-rule">${icons.plus}Thêm quy tắc</button>`);
    bindAdminShell(root);

    const openRule = (r = { rule_id: 0, source_category_id: 2, source_spec_key: 'SOCKET', target_category_id: 1, target_spec_key: 'SOCKET', match_type: '=' }) => {
      const m = openModal({
        title: r.rule_id ? `Sửa quy tắc #${r.rule_id}` : 'Thêm quy tắc tương thích mới',
        bodyHtml: `
          <form id="rule-form">
            <div class="form-grid-2">
              <div class="field"><label>Danh mục nguồn</label><select class="select" name="source_category_id">${cats.map((c) => `<option value="${c.category_id}" ${Number(r.source_category_id) === Number(c.category_id) ? 'selected' : ''}>${esc(c.name)}</option>`).join('')}</select></div>
              <div class="field"><label>Khóa thông số nguồn *</label><input class="input mono" name="source_spec_key" value="${esc(r.source_spec_key)}" required></div>
            </div>
            <div class="field"><label>Kiểu so khớp</label><select class="select" name="match_type"><option value="=" ${r.match_type === '=' ? 'selected' : ''}>= (Khớp chính xác chuỗi chuẩn hóa, VD: LGA1700, DDR5)</option><option value=">=" ${r.match_type === '>=' ? 'selected' : ''}>&gt;= (Giá trị đích &gt;= giá trị nguồn, VD: WATTAGE &gt;= MIN_PSU)</option></select></div>
            <div class="form-grid-2">
              <div class="field"><label>Danh mục đích</label><select class="select" name="target_category_id">${cats.map((c) => `<option value="${c.category_id}" ${Number(r.target_category_id) === Number(c.category_id) ? 'selected' : ''}>${esc(c.name)}</option>`).join('')}</select></div>
              <div class="field"><label>Khóa thông số đích *</label><input class="input mono" name="target_spec_key" value="${esc(r.target_spec_key)}" required></div>
            </div>
            <div style="display:flex;justify-content:flex-end"><button type="submit" class="btn btn-primary">Lưu quy tắc</button></div>
          </form>`,
      });
      m.el.querySelector('#rule-form').onsubmit = async (e) => {
        e.preventDefault();
        const fd = new FormData(e.target);
        const body = { source_category_id: Number(fd.get('source_category_id')), source_spec_key: fd.get('source_spec_key'), target_category_id: Number(fd.get('target_category_id')), target_spec_key: fd.get('target_spec_key'), match_type: fd.get('match_type') };
        try {
          if (r.rule_id) await window.Api.put(`api/admin/compatibility-rules/${r.rule_id}`, body);
          else await window.Api.post('api/admin/compatibility-rules', body);
          closeModal();
          toast('Đã lưu quy tắc tương thích!', 'success');
          rules(root);
        } catch (err) { toast(err.message, 'error'); }
      };
    };
    root.querySelector('#btn-add-rule').onclick = () => openRule();
    root.querySelectorAll('[data-erule]').forEach((b) => { b.onclick = () => openRule(list.find((x) => Number(x.rule_id) === Number(b.dataset.erule))); });
    root.querySelectorAll('[data-drule]').forEach((b) => {
      b.onclick = async () => {
        if (!confirm('Xóa quy tắc tương thích này?')) return;
        await window.Api.del(`api/admin/compatibility-rules/${b.dataset.drule}`);
        toast('Đã xóa quy tắc.', 'success');
        rules(root);
      };
    });
  }

  async function chat(root, selectedCustomerId = 0) {
    if (adminChatTimer) { clearInterval(adminChatTimer); adminChatTimer = null; }
    const tRes = await window.Api.get('api/admin/chat/threads');
    const threads = tRes.data.threads || [];
    window.AppState.unreadChatCount = tRes.data.total_unread || 0;
    let activeCid = selectedCustomerId || (threads[0] ? threads[0].customer_id : 0);

    root.innerHTML = layout('/admin/chat', 'Tin nhắn hỗ trợ khách hàng', `
      <div class="admin-chat-grid">
        <div class="chat-thread-list" id="adm-thread-list">
          ${threads.length ? threads.map((t) => `
            <button type="button" class="chat-thread-item ${Number(t.customer_id) === Number(activeCid) ? 'active' : ''}" data-cid="${t.customer_id}">
              <div style="display:flex;justify-content:space-between;align-items:center;gap:8px">
                <strong>${esc(t.full_name)}</strong>
                ${t.unread_count > 0 ? `<span class="badge badge-danger" style="padding:2px 7px;font-size:11px">${t.unread_count}</span>` : ''}
              </div>
              <div style="font-size:12px;color:var(--muted)">${esc(t.email)}</div>
              <div style="font-size:12.5px;color:var(--text-secondary);white-space:nowrap;overflow:hidden;text-overflow:ellipsis">
                ${t.last_message ? `${t.last_sender_role === 'admin' ? 'Bạn: ' : ''}${esc(t.last_message)}` : '<em>Chưa có tin nhắn</em>'}
              </div>
            </button>`).join('') : `<div style="padding:24px;text-align:center;color:var(--muted)">Chưa có tài khoản khách hàng nào.</div>`}
        </div>
        <div class="chat-thread-panel">
          <div style="display:flex;justify-content:space-between;align-items:center;padding-bottom:12px;border-bottom:1px solid var(--border);margin-bottom:12px">
            <strong id="adm-chat-title">Chọn khách hàng để trò chuyện</strong>
            <button type="button" class="btn btn-soft btn-sm" id="btn-adm-chat-refresh">${icons.refresh}Làm mới</button>
          </div>
          <div class="chat-messages" id="adm-chat-messages">
            <div style="text-align:center;color:var(--muted);margin:auto">Chọn một khách hàng ở cột trái để xem hội thoại.</div>
          </div>
          <form class="chat-form" id="adm-chat-form">
            <input class="input" id="adm-chat-input" placeholder="Nhập phản hồi gửi khách hàng..." maxlength="2000" required autocomplete="off" ${activeCid ? '' : 'disabled'}>
            <button type="submit" class="btn btn-primary" ${activeCid ? '' : 'disabled'}>Gửi phản hồi</button>
          </form>
        </div>
      </div>`);
    bindAdminShell(root);

    const loadThread = async (cid) => {
      if (!cid) return;
      activeCid = Number(cid);
      const t = threads.find((x) => Number(x.customer_id) === activeCid);
      const titleEl = root.querySelector('#adm-chat-title');
      if (titleEl && t) titleEl.textContent = `${t.full_name} (${t.email})`;
      root.querySelectorAll('.chat-thread-item').forEach((btn) => btn.classList.toggle('active', Number(btn.dataset.cid) === activeCid));
      const mRes = await window.Api.get(`api/admin/chat/threads/${activeCid}`);
      const msgs = mRes.data.messages || [];
      const box = root.querySelector('#adm-chat-messages');
      if (!box) return;
      if (!msgs.length) {
        box.innerHTML = `<div style="text-align:center;color:var(--muted);margin:auto">Chưa có tin nhắn nào với khách hàng này.</div>`;
      } else {
        box.innerHTML = msgs.map((m) => {
          const mine = m.sender_role === 'admin';
          const status = mine ? (Number(m.is_read_by_customer) ? 'Khách đã xem' : 'Đã gửi') : (t ? t.full_name : 'Khách');
          return `
            <div class="chat-bubble ${mine ? 'mine' : 'theirs'}">
              <div>${esc(m.message).replace(/\n/g, '<br>')}</div>
              <div class="chat-meta"><span>${esc(status)}</span><span>${esc(formatDateTime(m.created_at))}</span></div>
            </div>`;
        }).join('');
        box.scrollTop = box.scrollHeight;
      }
    };

    root.querySelectorAll('.chat-thread-item').forEach((btn) => {
      btn.onclick = () => loadThread(btn.dataset.cid);
    });
    root.querySelector('#btn-adm-chat-refresh').onclick = () => chat(root, activeCid);

    const form = root.querySelector('#adm-chat-form');
    form.onsubmit = async (e) => {
      e.preventDefault();
      if (!activeCid) return;
      const inp = root.querySelector('#adm-chat-input');
      const msg = inp.value.trim();
      if (!msg) return;
      inp.disabled = true;
      try {
        await window.Api.post(`api/admin/chat/threads/${activeCid}`, { message: msg });
        inp.value = '';
        await loadThread(activeCid);
      } catch (err) { toast(err.message, 'error'); }
      finally { inp.disabled = false; inp.focus(); }
    };

    if (activeCid) await loadThread(activeCid);

    adminChatTimer = setInterval(() => {
      if (!document.getElementById('adm-chat-messages')) {
        clearInterval(adminChatTimer);
        adminChatTimer = null;
        return;
      }
      if (activeCid) loadThread(activeCid).catch(() => {});
    }, 5000);
  }

  async function banners(root, activeTab = 'hero_slide') {
    const [bRes, sRes] = await Promise.all([
      window.Api.get('api/admin/banners'),
      window.Api.get('api/admin/suggestions'),
    ]);
    const allBanners = bRes.data || [];
    const { suggestions = [], products: allProducts = [] } = sRes.data || {};

    const heroMain = allBanners.filter((b) => b.placement === 'hero_slide' || b.placement === 'mid_banner');
    const heroSides = allBanners.filter((b) => b.placement === 'hero_side');

    const renderBannerList = (items, emptyText) => {
      if (!items.length) {
        return `<div class="panel" style="text-align:center;padding:36px;color:var(--muted)">${esc(emptyText)}</div>`;
      }
      return items.map((b) => {
        const placeLabel = b.placement === 'hero_side'
          ? 'Thẻ gợi ý cột phải'
          : (b.placement === 'mid_banner' ? 'Banner giữa trang' : 'Banner chính (Hero Slider)');
        const hasImg = !!b.image_url;
        return `
          <div class="admin-banner-card">
            <div class="admin-banner-thumb" style="${b.overlay_theme === 'light' ? 'background:#F1F5F9;color:#0F172A' : ''}">
              ${hasImg ? `<img src="${esc(assetUrl(b.image_url))}" alt="${esc(b.title)}">` : `<span>${esc(placeLabel)}</span>`}
            </div>
            <div style="min-width:0">
              <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;margin-bottom:6px">
                <span class="badge badge-primary">${esc(placeLabel)}</span>
                ${b.badge_text ? `<span class="badge badge-${esc(b.badge_variant || 'primary')}">${esc(b.badge_text)}</span>` : ''}
                <span class="badge ${b.is_active ? 'badge-success' : 'badge-danger'}">${b.is_active ? 'Đang hiển thị' : 'Đang ẩn'}</span>
                <span class="mono" style="font-size:12px;color:var(--muted)">Thứ tự: ${b.sort_order}</span>
              </div>
              <h3 style="margin:0 0 4px;font-size:16px">${esc(b.title)}</h3>
              ${b.subtitle ? `<p style="margin:0 0 6px;color:var(--text-secondary);font-size:13px">${esc(b.subtitle)}</p>` : ''}
              <div style="font-size:12px;color:var(--muted);display:flex;gap:14px;flex-wrap:wrap">
                ${b.cta_primary_text ? `<span>Nút 1: <strong>${esc(b.cta_primary_text)}</strong> → <code>${esc(b.cta_primary_link || '')}</code></span>` : ''}
                ${b.cta_secondary_text ? `<span>Nút 2: <strong>${esc(b.cta_secondary_text)}</strong> → <code>${esc(b.cta_secondary_link || '')}</code></span>` : ''}
              </div>
            </div>
            <div style="display:flex;flex-direction:column;gap:8px;min-width:130px">
              <button type="button" class="btn btn-soft btn-sm" data-ebanner="${b.banner_id}">Sửa & Đổi ảnh</button>
              <button type="button" class="btn btn-outline btn-sm" data-toggle-banner="${b.banner_id}">${b.is_active ? 'Ẩn banner' : 'Hiện banner'}</button>
              <button type="button" class="btn btn-danger btn-sm" data-dbanner="${b.banner_id}">${icons.trash} Xóa</button>
            </div>
          </div>`;
      }).join('');
    };

    const renderSuggestionsTab = () => {
      const activeProds = allProducts.filter((p) => p.status === 'active');
      return `
        <div class="panel" style="background:var(--primary-soft);border-color:var(--primary-soft-border);margin-bottom:18px">
          <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap">
            <p style="margin:0;color:var(--obsidian);font-size:13.5px">
              <strong>Tùy chỉnh Gợi ý sản phẩm Trang chủ:</strong> Chọn trực tiếp các sản phẩm hiển thị ở tab <em>"Gợi ý nổi bật"</em> hoặc mục <em>"Gợi ý sản phẩm dành cho bạn"</em>. (Nếu muốn chỉnh logic tự động ghép cặp theo socket/nguồn ở trang chi tiết sản phẩm, hãy mở <a href="admin/rules" data-link style="color:var(--primary);font-weight:700;text-decoration:underline">Quy tắc tương thích</a>.)
            </p>
            <a href="admin/products" class="btn btn-outline btn-sm" data-link>Quản lý sản phẩm</a>
          </div>
        </div>

        <div class="panel" style="margin-bottom:18px">
          <h3 style="margin:0 0 12px;font-size:16px">Thêm sản phẩm vào danh sách gợi ý trang chủ</h3>
          ${activeProds.length ? `
          <form id="add-sug-form" style="display:grid;grid-template-columns:repeat(auto-fit,minmax(190px,1fr));gap:12px;align-items:end">
            <div class="field" style="margin:0">
              <label>Chọn sản phẩm *</label>
              <select class="select" name="product_id" required>
                ${activeProds.map((p) => `<option value="${p.product_id}">[${esc(p.sku)}] ${esc(p.name)} (${vnd(p.sale_price || p.price)} • Kho: ${p.stock})</option>`).join('')}
              </select>
            </div>
            <div class="field" style="margin:0">
              <label>Vị trí hiển thị</label>
              <select class="select" name="section_key">
                <option value="featured">Tab Gợi ý nổi bật</option>
                <option value="recommended">Mục Gợi ý dành cho bạn</option>
              </select>
            </div>
            <div class="field" style="margin:0">
              <label>Nhãn gợi ý</label>
              <input class="input" name="badge_text" placeholder="VD: Khuyên dùng" maxlength="80">
            </div>
            <div class="field" style="margin:0">
              <label>Lý do / Ghi chú ngắn</label>
              <input class="input" name="reason_text" placeholder="VD: Best P/P Gaming 2K" maxlength="180">
            </div>
            <div class="field" style="margin:0">
              <label>Thứ tự</label>
              <input class="input" type="number" name="sort_order" value="1">
            </div>
            <button type="submit" class="btn btn-primary">${icons.plus}Thêm gợi ý</button>
          </form>` : `
          <div style="color:var(--muted);font-size:13.5px">Hiện chưa có sản phẩm nào đang kinh doanh trong kho. Hãy <a href="admin/products" data-link style="color:var(--primary);font-weight:700">thêm sản phẩm mới</a> trước khi ghim vào danh sách gợi ý.</div>`}
        </div>

        <div class="panel table-wrap">
          <table class="data-table">
            <thead>
              <tr><th>Vị trí</th><th>Sản phẩm</th><th>Nhãn & Lý do gợi ý</th><th>Giá / Tồn kho</th><th>Thứ tự</th><th>Trạng thái</th><th style="text-align:right">Thao tác</th></tr>
            </thead>
            <tbody>
              ${suggestions.length ? suggestions.map((s) => `
                <tr>
                  <td><span class="badge ${s.section_key === 'recommended' ? 'badge-success' : 'badge-primary'}">${s.section_key === 'recommended' ? 'Gợi ý dành cho bạn' : 'Gợi ý nổi bật'}</span></td>
                  <td>
                    <strong>${esc(s.product_name)}</strong>
                    <div style="font-size:12px;color:var(--muted)"><code>${esc(s.sku)}</code> • ${esc(s.category_name)}</div>
                  </td>
                  <td>
                    ${s.badge_text ? `<span class="badge badge-success">${esc(s.badge_text)}</span>` : '<span style="color:var(--muted)">—</span>'}
                    ${s.reason_text ? `<div style="font-size:12px;color:var(--text-secondary);margin-top:4px">${esc(s.reason_text)}</div>` : ''}
                  </td>
                  <td>
                    <strong>${vnd(s.sale_price || s.price)}</strong>
                    <div style="font-size:12px;color:${s.stock > 0 ? 'var(--success)' : 'var(--danger)'}">Kho: ${s.stock}</div>
                  </td>
                  <td class="mono">${s.sort_order}</td>
                  <td><span class="badge ${s.is_active ? 'badge-success' : 'badge-danger'}">${s.is_active ? 'Hiển thị' : 'Đang ẩn'}</span></td>
                  <td style="text-align:right;white-space:nowrap">
                    <button type="button" class="btn btn-soft btn-sm" data-esug="${s.suggestion_id}">Sửa</button>
                    <button type="button" class="btn btn-danger btn-sm" data-dsug="${s.suggestion_id}">${icons.trash}</button>
                  </td>
                </tr>`).join('') : `<tr><td colspan="7" style="text-align:center;padding:28px;color:var(--muted)">Chưa có sản phẩm gợi ý thủ công nào (khi chưa ghim thủ công, tab Nổi bật tự hiển thị sản phẩm có đánh dấu Nổi bật).</td></tr>`}
            </tbody>
          </table>
        </div>`;
    };

    root.innerHTML = layout('/admin/banners', 'Quản lý Banner trang web & Gợi ý sản phẩm', `
      <div class="tabs" id="adm-banner-tabs" style="margin-bottom:18px">
        <button type="button" class="tab-btn ${activeTab === 'hero_slide' ? 'active' : ''}" data-btab="hero_slide">Banner chính & Giữa trang (${heroMain.length})</button>
        <button type="button" class="tab-btn ${activeTab === 'hero_side' ? 'active' : ''}" data-btab="hero_side">Thẻ gợi ý cạnh Banner (${heroSides.length})</button>
        <button type="button" class="tab-btn ${activeTab === 'suggestions' ? 'active' : ''}" data-btab="suggestions">Gợi ý sản phẩm Trang chủ (${suggestions.length})</button>
      </div>
      <div id="adm-banner-tab-body">
        ${activeTab === 'hero_side'
          ? renderBannerList(heroSides, 'Chưa có thẻ gợi ý cạnh banner nào.')
          : (activeTab === 'suggestions'
            ? renderSuggestionsTab()
            : renderBannerList(heroMain, 'Chưa có banner chính nào.'))}
      </div>
    `, `<div style="display:flex;gap:8px;flex-wrap:wrap">
          <a href="./" class="btn btn-outline btn-sm" data-link>Xem trang chủ</a>
          <button type="button" class="btn btn-primary" id="btn-add-banner">${icons.plus}Thêm Banner / Thẻ gợi ý</button>
        </div>`);
    bindAdminShell(root);

    root.querySelectorAll('#adm-banner-tabs .tab-btn').forEach((btn) => {
      btn.onclick = () => banners(root, btn.dataset.btab);
    });

    const openBannerModal = (b = {
      banner_id: 0,
      placement: activeTab === 'hero_side' ? 'hero_side' : 'hero_slide',
      badge_text: '',
      badge_variant: 'primary',
      title: '',
      subtitle: '',
      image_url: 'assets/images/banners/hero-pc.jpg',
      overlay_theme: 'dark',
      cta_primary_text: 'Xem ngay',
      cta_primary_link: 'san-pham',
      cta_secondary_text: '',
      cta_secondary_link: '',
      sort_order: 1,
      is_active: 1,
    }) => {
      const m = openModal({
        title: b.banner_id ? `Chỉnh sửa Banner #${b.banner_id}` : 'Thêm Banner / Thẻ gợi ý mới',
        wide: true,
        bodyHtml: `
          <form id="banner-form">
            <div class="form-grid-3">
              <div class="field">
                <label>Vị trí hiển thị</label>
                <select class="select" name="placement">
                  <option value="hero_slide" ${b.placement === 'hero_slide' ? 'selected' : ''}>Banner chính (Hero Slider)</option>
                  <option value="hero_side" ${b.placement === 'hero_side' ? 'selected' : ''}>Thẻ gợi ý cột phải cạnh Banner</option>
                  <option value="mid_banner" ${b.placement === 'mid_banner' ? 'selected' : ''}>Banner giữa trang (Build PC)</option>
                </select>
              </div>
              <div class="field">
                <label>Kiểu nền / Phủ</label>
                <select class="select" name="overlay_theme">
                  <option value="dark" ${b.overlay_theme === 'dark' ? 'selected' : ''}>Nền tối (Dark)</option>
                  <option value="light-side" ${b.overlay_theme === 'light-side' ? 'selected' : ''}>Phủ gradient vừa (Hero Slide 2)</option>
                  <option value="light" ${b.overlay_theme === 'light' ? 'selected' : ''}>Nền sáng (Thẻ cột phải)</option>
                </select>
              </div>
              <div class="field">
                <label>Thứ tự hiển thị</label>
                <input class="input" type="number" name="sort_order" value="${b.sort_order ?? 1}">
              </div>
            </div>
            <div class="form-grid-2">
              <div class="field">
                <label>Nhãn nhỏ / Kicker (VD: Ưu đãi 2026)</label>
                <input class="input" name="badge_text" value="${esc(b.badge_text || '')}">
              </div>
              <div class="field">
                <label>Màu nhãn (áp dụng thẻ cột phải)</label>
                <select class="select" name="badge_variant">
                  <option value="primary" ${b.badge_variant === 'primary' ? 'selected' : ''}>Xanh dương (Primary)</option>
                  <option value="success" ${b.badge_variant === 'success' ? 'selected' : ''}>Xanh lá (Success)</option>
                  <option value="warning" ${b.badge_variant === 'warning' ? 'selected' : ''}>Cam (Warning)</option>
                </select>
              </div>
            </div>
            <div class="field"><label>Tiêu đề chính *</label><input class="input" name="title" value="${esc(b.title || '')}" required></div>
            <div class="field"><label>Mô tả ngắn</label><textarea class="textarea" name="subtitle" rows="2">${esc(b.subtitle || '')}</textarea></div>
            <div class="form-grid-2">
              <div class="field">
                <label>Đường dẫn ảnh (URL hoặc assets/...)</label>
                <input class="input" name="image_url" id="banner-img-url" value="${esc(b.image_url || '')}" placeholder="assets/images/banners/hero-pc.jpg">
                <div style="display:flex;gap:6px;flex-wrap:wrap;margin-top:6px">
                  <button type="button" class="btn btn-soft btn-sm" data-preset-img="assets/images/banners/hero-pc.jpg">Ảnh mẫu PC 1</button>
                  <button type="button" class="btn btn-soft btn-sm" data-preset-img="assets/images/banners/hero-build.jpg">Ảnh mẫu PC 2</button>
                </div>
              </div>
              <div class="field">
                <label>Hoặc tải ảnh banner từ máy (lưu bền vững MySQL)</label>
                <input class="input" type="file" id="banner-img-file" accept="image/jpeg,image/png,image/webp,image/gif">
                <small style="color:var(--muted)">Chọn file ảnh để tự động upload & cập nhật ngay khi lưu.</small>
              </div>
            </div>
            <div class="form-grid-2">
              <div class="field"><label>Nút CTA 1 (Chữ hiển thị)</label><input class="input" name="cta_primary_text" value="${esc(b.cta_primary_text || '')}"></div>
              <div class="field"><label>Nút CTA 1 (Đường dẫn đích)</label><input class="input" name="cta_primary_link" value="${esc(b.cta_primary_link || '')}" placeholder="san-pham?category=mainboard"></div>
            </div>
            <div class="form-grid-2">
              <div class="field"><label>Nút CTA 2 (Chữ hiển thị - tùy chọn)</label><input class="input" name="cta_secondary_text" value="${esc(b.cta_secondary_text || '')}"></div>
              <div class="field"><label>Nút CTA 2 (Đường dẫn đích - tùy chọn)</label><input class="input" name="cta_secondary_link" value="${esc(b.cta_secondary_link || '')}" placeholder="build-pc"></div>
            </div>
            <div style="display:flex;justify-content:space-between;align-items:center;margin-top:14px">
              <label style="display:flex;align-items:center;gap:6px"><input type="checkbox" name="is_active" ${b.is_active !== 0 ? 'checked' : ''}> Hiển thị trên trang chủ</label>
              <button type="submit" class="btn btn-primary">Lưu Banner</button>
            </div>
          </form>`,
      });
      m.el.querySelectorAll('[data-preset-img]').forEach((pb) => {
        pb.onclick = () => { m.el.querySelector('#banner-img-url').value = pb.dataset.presetImg; };
      });
      m.el.querySelector('#banner-form').onsubmit = async (e) => {
        e.preventDefault();
        const fd = new FormData(e.target);
        const body = {
          placement: fd.get('placement'),
          overlay_theme: fd.get('overlay_theme'),
          sort_order: Number(fd.get('sort_order') || 0),
          badge_text: fd.get('badge_text'),
          badge_variant: fd.get('badge_variant'),
          title: fd.get('title'),
          subtitle: fd.get('subtitle'),
          image_url: fd.get('image_url'),
          cta_primary_text: fd.get('cta_primary_text'),
          cta_primary_link: fd.get('cta_primary_link'),
          cta_secondary_text: fd.get('cta_secondary_text'),
          cta_secondary_link: fd.get('cta_secondary_link'),
          is_active: !!fd.get('is_active'),
        };
        try {
          const saveRes = b.banner_id
            ? await window.Api.put(`api/admin/banners/${b.banner_id}`, body)
            : await window.Api.post('api/admin/banners', body);
          const savedId = b.banner_id || saveRes.data?.banner_id;
          const fileInp = m.el.querySelector('#banner-img-file');
          if (savedId && fileInp && fileInp.files && fileInp.files[0]) {
            const upFd = new FormData();
            upFd.append('image', fileInp.files[0]);
            await window.Api.upload(`api/admin/banners/${savedId}/image`, upFd);
          }
          closeModal();
          toast('Đã lưu banner thành công!', 'success');
          banners(root, body.placement === 'hero_side' ? 'hero_side' : 'hero_slide');
        } catch (err) { toast(err.message, 'error'); }
      };
    };

    root.querySelector('#btn-add-banner').onclick = () => openBannerModal();
    root.querySelectorAll('[data-ebanner]').forEach((btn) => {
      btn.onclick = () => {
        const item = allBanners.find((x) => x.banner_id === Number(btn.dataset.ebanner));
        if (item) openBannerModal(item);
      };
    });
    root.querySelectorAll('[data-toggle-banner]').forEach((btn) => {
      btn.onclick = async () => {
        const item = allBanners.find((x) => x.banner_id === Number(btn.dataset.toggleBanner));
        if (!item) return;
        try {
          await window.Api.put(`api/admin/banners/${item.banner_id}`, { ...item, is_active: item.is_active ? 0 : 1 });
          toast(item.is_active ? 'Đã ẩn banner.' : 'Đã bật hiển thị banner.', 'success');
          banners(root, activeTab);
        } catch (err) { toast(err.message, 'error'); }
      };
    });
    root.querySelectorAll('[data-dbanner]').forEach((btn) => {
      btn.onclick = async () => {
        if (!confirm('Xóa vĩnh viễn banner này?')) return;
        try {
          await window.Api.del(`api/admin/banners/${btn.dataset.dbanner}`);
          toast('Đã xóa banner.', 'success');
          banners(root, activeTab);
        } catch (err) { toast(err.message, 'error'); }
      };
    });

    const addSugForm = root.querySelector('#add-sug-form');
    if (addSugForm) {
      addSugForm.onsubmit = async (e) => {
        e.preventDefault();
        const fd = new FormData(e.target);
        try {
          await window.Api.post('api/admin/suggestions', {
            product_id: Number(fd.get('product_id')),
            section_key: fd.get('section_key'),
            badge_text: fd.get('badge_text'),
            reason_text: fd.get('reason_text'),
            sort_order: Number(fd.get('sort_order') || 1),
            is_active: 1,
          });
          toast('Đã thêm sản phẩm vào gợi ý trang chủ!', 'success');
          banners(root, 'suggestions');
        } catch (err) { toast(err.message, 'error'); }
      };
    }

    root.querySelectorAll('[data-esug]').forEach((btn) => {
      btn.onclick = () => {
        const s = suggestions.find((x) => x.suggestion_id === Number(btn.dataset.esug));
        if (!s) return;
        const m = openModal({
          title: `Sửa gợi ý: ${s.product_name}`,
          bodyHtml: `
            <form id="sug-edit-form">
              <div class="form-grid-2">
                <div class="field">
                  <label>Vị trí hiển thị</label>
                  <select class="select" name="section_key">
                    <option value="featured" ${s.section_key === 'featured' ? 'selected' : ''}>Tab Gợi ý nổi bật</option>
                    <option value="recommended" ${s.section_key === 'recommended' ? 'selected' : ''}>Mục Gợi ý dành cho bạn</option>
                  </select>
                </div>
                <div class="field"><label>Thứ tự</label><input class="input" type="number" name="sort_order" value="${s.sort_order}"></div>
              </div>
              <div class="field"><label>Nhãn gợi ý (trên ảnh)</label><input class="input" name="badge_text" value="${esc(s.badge_text || '')}" maxlength="80"></div>
              <div class="field"><label>Lý do / Ghi chú ngắn</label><input class="input" name="reason_text" value="${esc(s.reason_text || '')}" maxlength="180"></div>
              <div style="display:flex;justify-content:space-between;align-items:center">
                <label style="display:flex;align-items:center;gap:6px"><input type="checkbox" name="is_active" ${s.is_active ? 'checked' : ''}> Hiển thị</label>
                <button type="submit" class="btn btn-primary">Lưu thay đổi</button>
              </div>
            </form>`,
        });
        m.el.querySelector('#sug-edit-form').onsubmit = async (e) => {
          e.preventDefault();
          const fd = new FormData(e.target);
          try {
            await window.Api.put(`api/admin/suggestions/${s.suggestion_id}`, {
              section_key: fd.get('section_key'),
              sort_order: Number(fd.get('sort_order') || 0),
              badge_text: fd.get('badge_text'),
              reason_text: fd.get('reason_text'),
              is_active: !!fd.get('is_active'),
            });
            closeModal();
            toast('Đã cập nhật gợi ý sản phẩm!', 'success');
            banners(root, 'suggestions');
          } catch (err) { toast(err.message, 'error'); }
        };
      };
    });

    root.querySelectorAll('[data-dsug]').forEach((btn) => {
      btn.onclick = async () => {
        if (!confirm('Gỡ sản phẩm này khỏi danh sách gợi ý trang chủ?')) return;
        try {
          await window.Api.del(`api/admin/suggestions/${btn.dataset.dsug}`);
          toast('Đã gỡ khỏi gợi ý.', 'success');
          banners(root, 'suggestions');
        } catch (err) { toast(err.message, 'error'); }
      };
    });
  }

  async function render(root, path) {
    if (adminChatTimer) { clearInterval(adminChatTimer); adminChatTimer = null; }
    if (path === '/admin/products') await products(root);
    else if (path === '/admin/categories') await categories(root);
    else if (path === '/admin/orders') await orders(root);
    else if (path === '/admin/customers') await customers(root);
    else if (path === '/admin/coupons') await coupons(root);
    else if (path === '/admin/rules') await rules(root);
    else if (path === '/admin/banners') await banners(root);
    else if (path === '/admin/chat') await chat(root);
    else await dashboard(root);
  }

  return { render };
})();
