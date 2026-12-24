/* Tiện ích chung: định dạng VNĐ, nhãn tiếng Việt, icon SVG, toast & modal */
window.Utils = (() => {
  const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({
    '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'
  }[c]));

  const vnd = (amount) => {
    const n = Number(amount || 0);
    return n.toLocaleString('vi-VN') + '₫';
  };

  const assetUrl = (url) => {
    if (!url) return 'assets/images/products/mb-atx.jpg';
    if (/^(https?:)?\/\//i.test(url) || url.startsWith('data:')) return url;
    return url.replace(/^\/+/, '');
  };

  const ORDER_STATUS = {
    pending:   { label: 'Chờ xác nhận', cls: 'badge-warning' },
    confirmed: { label: 'Đã xác nhận', cls: 'badge-primary' },
    shipping:  { label: 'Đang giao hàng', cls: 'badge-primary' },
    delivered: { label: 'Giao thành công', cls: 'badge-success' },
    cancelled: { label: 'Đã hủy', cls: 'badge-danger' },
  };

  const PAY_METHOD = {
    cod: 'Thanh toán khi nhận hàng (COD)',
    bank_transfer: 'Chuyển khoản ngân hàng',
    momo_qr: 'Ví MoMo QR',
    vnpay: 'Cổng thanh toán VNPAY',
  };

  const PAY_STATUS = {
    unpaid:   { label: 'Chưa thanh toán', cls: 'badge-warning' },
    paid:     { label: 'Đã thanh toán', cls: 'badge-success' },
    refunded: { label: 'Đã hoàn tiền', cls: 'badge-neutral' },
  };

  const SHIP_METHOD = {
    standard: 'Giao tiêu chuẩn (2–4 ngày)',
    express:  'Giao hỏa tốc nội thành (2–4 giờ)',
    pickup:   'Nhận tại cửa hàng Cà Mau',
  };

  const SPEC_LABELS = {
    SOCKET: 'Socket CPU',
    SUPPORTED_SOCKET: 'Socket hỗ trợ',
    RAM_TYPE: 'Chuẩn RAM',
    RAM_SLOTS: 'Số khe RAM',
    FORM_FACTOR: 'Chuẩn bo mạch',
    FORM_FACTOR_TIER: 'Phân cấp kích thước',
    MAX_FORM_FACTOR_TIER: 'Cỡ main tối đa',
    SUPPORTED_FORM_FACTOR: 'Chuẩn main hỗ trợ',
    STORAGE_INTERFACE: 'Chuẩn ổ cứng',
    MIN_PSU: 'Nguồn khuyến nghị (W)',
    RECOMMENDED_PSU: 'Nguồn khuyến nghị (W)',
    WATTAGE: 'Công suất thực (W)',
    EFFICIENCY: 'Chuẩn hiệu suất',
    MODULAR: 'Loại dây nguồn',
    CORES: 'Số nhân / luồng',
    CORES_THREADS: 'Số nhân / luồng',
    TDP: 'Công suất TDP (W)',
    BASE_CLOCK: 'Xung cơ bản',
    BOOST_CLOCK: 'Xung tối đa',
    IGPU: 'Đồ họa tích hợp',
    CHIPSET: 'Chipset',
    FORM_FACTOR_NOTE: 'Chuẩn kích thước chi tiết',
    PLATFORM_TYPE: 'Kiến trúc / Nền tảng',
    BUILD_ELIGIBLE: 'Ghép Build PC Desktop',
    CAPACITY_GB: 'Dung lượng (GB)',
    SPEED_MHZ: 'Bus / Tốc độ (MHz)',
    KIT: 'Bộ kit',
    VRAM: 'Bộ nhớ VRAM',
    INTERFACE: 'Giao tiếp',
    CHIP_SERIES: 'Dòng chip đồ họa',
    LENGTH_MM: 'Chiều dài (mm)',
    HEIGHT_MM: 'Chiều cao (mm)',
    RADIATOR_MM: 'Cỡ két nước (mm)',
    MAX_GPU_LENGTH_MM: 'Hỗ trợ VGA dài tối đa',
    MAX_COOLER_HEIGHT_MM: 'Hỗ trợ tản khí cao tối đa',
    MAX_RADIATOR_MM: 'Hỗ trợ tản nước tối đa',
    POWER_CONNECTOR: 'Đầu cấp nguồn',
    ATX_STANDARD: 'Chuẩn nguồn ATX',
    XMP_EXPO: 'Hỗ trợ ép xung RAM',
    PCIE_GEN: 'Chuẩn PCIe',
    VRAM_GB: 'Bộ nhớ VRAM (GB)',
    READ_SPEED: 'Tốc độ đọc',
    DRIVE_TYPE: 'Loại ổ cứng',
    RPM: 'Tốc độ quay (rpm)',
    COLOR: 'Màu sắc',
    COOLER_TYPE: 'Loại tản nhiệt',
    MAX_TDP: 'Hỗ trợ TDP tối đa (W)',
    SIZE_INCH: 'Kích thước màn (inch)',
    RESOLUTION: 'Độ phân giải',
    REFRESH_RATE: 'Tần số quét',
    PANEL: 'Tấm nền',
    CONNECTION: 'Kết nối',
    WEIGHT_G: 'Trọng lượng (g)',
    SENSOR: 'Cảm biến',
    LAYOUT: 'Layout phím',
    SWITCH: 'Loại switch',
  };

  const specLabel = (key) => SPEC_LABELS[key] || key;
  const specDisplayVal = (key, val) => {
    const v = String(val ?? '');
    if (key === 'FORM_FACTOR_TIER' || key === 'MAX_FORM_FACTOR_TIER') {
      return ({ '1': '1 (Mini-ITX)', '2': '2 (mATX)', '3': '3 (ATX)' })[v] || v;
    }
    if (key === 'MIN_PSU' || key === 'RECOMMENDED_PSU' || key === 'WATTAGE' || key === 'TDP' || key === 'MAX_TDP') return `${v}W`;
    if (key === 'LENGTH_MM' || key === 'HEIGHT_MM' || key === 'RADIATOR_MM' || key === 'MAX_GPU_LENGTH_MM' || key === 'MAX_COOLER_HEIGHT_MM' || key === 'MAX_RADIATOR_MM') return `${v} mm`;
    if (key === 'VRAM_GB' || key === 'CAPACITY_GB') return Number(v) >= 1000 && key === 'CAPACITY_GB' ? `${v / 1000}TB` : `${v}GB`;
    if (key === 'IGPU') return v === 'YES' ? 'Có tích hợp' : 'Không (bắt buộc VGA rời)';
    if (key === 'BUILD_ELIGIBLE') return v === 'YES' ? 'Có hỗ trợ' : 'Không (tham khảo / ngoại vi)';
    if (v === 'LGA1851') return 'LGA 1851';
    if (v === 'ARM_SOC') return 'ARM SoC tích hợp';
    if (v === 'SOC_INTEGRATED') return 'SoC tích hợp (Mobile / Mac)';
    if (v === 'NVME_M2') return 'NVMe M.2';
    if (v === 'SATA') return 'SATA III';
    if (v === 'MATX') return 'mATX';
    if (v === 'ITX') return 'Mini-ITX';
    if (v === 'AIR') return 'Tản nhiệt khí';
    if (v === 'AIO_LIQUID') return 'Tản nhiệt nước AIO';
    if (v === 'ATX3_1') return 'ATX 3.1 / PCIe 5.1';
    if (v === 'ATX3_0') return 'ATX 3.0 / PCIe 5.0';
    return v.replaceAll('_', ' ');
  };

  const formatDateTime = (s) => {
    if (!s) return '—';
    let iso = String(s).trim();
    if (/^\d{4}-\d{2}-\d{2} \d{2}:\d{2}(:\d{2})?$/.test(iso)) {
      iso = iso.replace(' ', 'T') + '+07:00';
    }
    const d = new Date(iso);
    if (isNaN(d.getTime())) return s;
    return d.toLocaleString('vi-VN', {
      timeZone: 'Asia/Ho_Chi_Minh',
      day: '2-digit',
      month: '2-digit',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
      hour12: false,
    });
  };

  const stars = (avg) => {
    const full = Math.round(Number(avg || 5));
    return '★'.repeat(Math.min(5, Math.max(0, full))) + '☆'.repeat(Math.max(0, 5 - full));
  };

  const icons = {
    search: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg>`,
    cart: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="9" cy="20" r="1.5"/><circle cx="18" cy="20" r="1.5"/><path d="M2 3h3l2.4 11.4A2 2 0 0 0 9.4 16H18a2 2 0 0 0 1.9-1.4L22 7H6"/></svg>`,
    user: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="8" r="4"/><path d="M4 20a8 8 0 0 1 16 0"/></svg>`,
    heart: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 21s-7.5-4.7-9.5-9A5.5 5.5 0 0 1 12 6a5.5 5.5 0 0 1 9.5 6c-2 4.3-9.5 9-9.5 9Z"/></svg>`,
    heartFill: `<svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 21s-7.5-4.7-9.5-9A5.5 5.5 0 0 1 12 6a5.5 5.5 0 0 1 9.5 6c-2 4.3-9.5 9-9.5 9Z"/></svg>`,
    compare: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M7 16V4m0 0L3 8m4-4 4 4M17 8v12m0 0 4-4m-4 4-4-4"/></svg>`,
    check: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="m5 12 5 5L20 7"/></svg>`,
    shield: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 3 4 6v6c0 5 3.5 8 8 9 4.5-1 8-4 8-9V6l-8-3Z"/><path d="m9 12 2 2 4-4"/></svg>`,
    truck: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 4h13v12H1zM14 9h4l4 4v3h-8V9Z"/><circle cx="5.5" cy="18.5" r="2.5"/><circle cx="17.5" cy="18.5" r="2.5"/></svg>`,
    cpu: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="6" y="6" width="12" height="12" rx="2"/><path d="M9 1v3m6-3v3M9 20v3m6-3v3M1 9h3m-3 6h3m17-6h3m-3 6h3"/></svg>`,
    phone: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 16.9v3a2 2 0 0 1-2.2 2A19.8 19.8 0 0 1 3 5.2 2 2 0 0 1 5 3h3a2 2 0 0 1 2 1.7c.1 1 .4 2 .7 2.9a2 2 0 0 1-.5 2.1L9 11a16 16 0 0 0 4 4l1.3-1.2a2 2 0 0 1 2.1-.5c.9.3 1.9.6 2.9.7A2 2 0 0 1 22 16.9Z"/></svg>`,
    menu: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 6h18M3 12h18M3 18h18"/></svg>`,
    close: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 6 6 18M6 6l12 12"/></svg>`,
    plus: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 5v14M5 12h14"/></svg>`,
    trash: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 6h18M8 6V4h8v2M19 6l-1 14H6L5 6"/></svg>`,
    edit: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 20h9M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4Z"/></svg>`,
    chat: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2Z"/></svg>`,
    chart: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 3v18h18M7 16l4-5 4 3 5-7"/></svg>`,
    box: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="m12 2 9 5-9 5-9-5 9-5Zm0 10v10M3 7v10l9 5 9-5V7"/></svg>`,
    layers: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="m12 2 10 5-10 5L2 7l10-5Zm-10 10 10 5 10-5M2 17l10 5 10-5"/></svg>`,
    orders: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 5H7a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-2M9 5a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2M9 12h6M9 16h4"/></svg>`,
    users: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="9" cy="7" r="4"/><path d="M3 21v-2a4 4 0 0 1 4-4h4a4 4 0 0 1 4 4v2M16 3.1a4 4 0 0 1 0 7.8M21 21v-2a4 4 0 0 0-3-3.9"/></svg>`,
    tag: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20.6 13.4 13.4 20.6a2 2 0 0 1-2.8 0L2 12V2h10l8.6 8.6a2 2 0 0 1 0 2.8Z"/><circle cx="7" cy="7" r="1.5"/></svg>`,
    link: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M10 13a5 5 0 0 0 7.1 0l3-3a5 5 0 0 0-7.1-7.1l-1.7 1.7M14 11a5 5 0 0 0-7.1 0l-3 3a5 5 0 0 0 7.1 7.1l1.7-1.7"/></svg>`,
    logout: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4M16 17l5-5-5-5M21 12H9"/></svg>`,
    spark: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M13 2 3 14h9l-1 8 10-12h-9l1-8Z"/></svg>`,
    refresh: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 12a9 9 0 1 1-2.6-6.4L21 8"/><path d="M21 3v5h-5"/></svg>`,
  };

  const toast = (message, type = 'info') => {
    const root = document.getElementById('toast-root');
    if (!root) return;
    const el = document.createElement('div');
    el.className = `toast ${type}`;
    el.innerHTML = `<span>${esc(message)}</span>`;
    root.appendChild(el);
    setTimeout(() => { el.style.opacity = '0'; el.style.transition = 'opacity 0.25s'; setTimeout(() => el.remove(), 260); }, 3200);
  };

  const openModal = ({ title, bodyHtml, footHtml = '', large = false }) => {
    const root = document.getElementById('modal-root');
    root.innerHTML = `
      <div class="modal-backdrop" id="active-modal-bg">
        <div class="modal-box ${large ? 'lg' : ''}" role="dialog" aria-modal="true">
          <div class="modal-head">
            <h3>${esc(title)}</h3>
            <button type="button" class="icon-btn" id="active-modal-close" aria-label="Đóng">${icons.close}</button>
          </div>
          <div class="modal-body">${bodyHtml}</div>
          ${footHtml ? `<div class="modal-foot">${footHtml}</div>` : ''}
        </div>
      </div>`;
    const close = () => { root.innerHTML = ''; };
    root.querySelector('#active-modal-close').onclick = close;
    root.querySelector('#active-modal-bg').onclick = (e) => { if (e.target.id === 'active-modal-bg') close(); };
    return { el: root.querySelector('.modal-box'), close };
  };

  const closeModal = () => { const root = document.getElementById('modal-root'); if (root) root.innerHTML = ''; };

  const copyText = async (text, label = 'Đã sao chép!') => {
    try { await navigator.clipboard.writeText(String(text)); toast(label, 'success'); }
    catch (_) { toast(String(text), 'info'); }
  };

  const getBankConfig = () => (window.AppState && window.AppState.bank)
    || (window.__APP_CONFIG__ && window.__APP_CONFIG__.bank)
    || {
      bank_name: 'VietinBank (CN Cà Mau - PGD Đề Thám)',
      bank_bin: '970415',
      bank_code: 'ICB',
      account_no: '102879300672',
      account_name: 'NGUYEN NHAT KHANG',
      transfer_prefix: 'THANHCONGPC',
      qr_template: 'compact2',
    };

  const buildVietQrInfo = (amount, transferContent) => {
    const cfg = getBankConfig();
    const bin = cfg.bank_bin || '970415';
    const acct = cfg.account_no || '102879300672';
    const tpl = cfg.qr_template || 'compact2';
    const name = cfg.account_name || 'NGUYEN NHAT KHANG';
    const amt = Math.max(0, Math.round(Number(amount || 0)));
    const info = String(transferContent || cfg.transfer_prefix || 'THANHCONGPC').trim();
    const qrUrl = `https://img.vietqr.io/image/${encodeURIComponent(bin)}-${encodeURIComponent(acct)}-${encodeURIComponent(tpl)}.png?amount=${amt}&addInfo=${encodeURIComponent(info)}&accountName=${encodeURIComponent(name)}`;
    return {
      bank_name: cfg.bank_name || 'VietinBank (CN Cà Mau - PGD Đề Thám)',
      bank_bin: bin,
      bank_code: cfg.bank_code || 'ICB',
      account_no: acct,
      account_name: name,
      transfer_content: info,
      amount: amt,
      qr_url: qrUrl,
    };
  };

  const renderBankQrBox = (bankData, paymentStatus = 'unpaid', previewNote = '') => {
    const ps = PAY_STATUS[paymentStatus] || { label: 'Chưa thanh toán', cls: 'badge-warning' };
    return `
      <div class="qr-payment-box">
        <div class="qr-img-card">
          <img src="${esc(bankData.qr_url)}" alt="Mã QR VietinBank VietQR" loading="lazy" onerror="this.style.display='none';this.nextElementSibling.style.display='block'">
          <div style="display:none;padding:18px 8px;font-size:12px;color:var(--muted)">Không tải được ảnh VietQR, vui lòng chuyển khoản theo STK bên cạnh.</div>
          <div style="font-size:11.5px;color:var(--muted);margin-top:6px">Quét bằng app Ngân hàng / MoMo / VNPAY (VietQR 24/7)</div>
        </div>
        <div class="qr-details-list">
          <div style="display:flex;align-items:center;justify-content:space-between;gap:8px;flex-wrap:wrap;margin-bottom:2px">
            <strong style="font-size:14.5px;color:var(--obsidian)">Thông tin chuyển khoản VietinBank</strong>
            <span class="badge ${ps.cls}">${esc(ps.label)}</span>
          </div>
          ${previewNote ? `<div style="font-size:12.5px;color:var(--primary)">${esc(previewNote)}</div>` : ''}
          <div class="qr-detail-row"><span>Ngân hàng</span><strong>${esc(bankData.bank_name)}</strong></div>
          <div class="qr-detail-row"><span>Chủ tài khoản</span><strong>${esc(bankData.account_name)}</strong></div>
          <div class="qr-detail-row">
            <span>Số tài khoản</span>
            <span><strong class="mono">${esc(bankData.account_no)}</strong> <button type="button" class="btn btn-soft btn-sm" style="padding:3px 8px;font-size:11.5px" onclick="window.Utils.copyText('${esc(bankData.account_no)}','Đã sao chép STK!')">Chép</button></span>
          </div>
          <div class="qr-detail-row"><span>Số tiền</span><strong class="tabular" style="color:var(--primary)">${vnd(bankData.amount)}</strong></div>
          <div class="qr-detail-row">
            <span>Nội dung CK</span>
            <span><strong class="mono" style="color:var(--primary)">${esc(bankData.transfer_content)}</strong> <button type="button" class="btn btn-soft btn-sm" style="padding:3px 8px;font-size:11.5px" onclick="window.Utils.copyText('${esc(bankData.transfer_content)}','Đã sao chép nội dung CK!')">Chép</button></span>
          </div>
        </div>
      </div>`;
  };

  const renderVatInfoBlock = (o) => {
    if (!Number(o.need_vat_invoice)) return '';
    return `
      <div class="vat-panel" style="margin-bottom:14px">
        <strong style="display:block;margin-bottom:8px;color:var(--obsidian)">Thông tin xuất hóa đơn công ty (VAT)</strong>
        <div class="info-kv-grid" style="margin-top:0">
          <div class="info-kv"><span>Tên công ty</span><strong>${esc(o.vat_company_name || '—')}</strong></div>
          <div class="info-kv"><span>Mã số thuế (MST)</span><strong class="mono">${esc(o.vat_tax_code || '—')}</strong></div>
          <div class="info-kv"><span>Địa chỉ công ty</span><strong>${esc(o.vat_company_address || '—')}</strong></div>
          <div class="info-kv"><span>Email nhận hóa đơn</span><strong>${esc(o.vat_email || '—')}</strong></div>
        </div>
      </div>`;
  };

  const openPrintableInvoice = (o) => {
    const s = (window.AppState && window.AppState.store) || {};
    const ps = PAY_STATUS[o.payment_status] || { label: 'Chưa thanh toán', cls: 'badge-warning' };
    openModal({
      title: `Hóa đơn đơn hàng ${o.order_code}`,
      large: true,
      bodyHtml: `
        <div class="invoice-sheet">
          <div class="invoice-head">
            <div>
              <strong style="font-size:16px;display:block;color:var(--obsidian)">${esc(s.company || 'Công ty TNHH MTV Thương mại Dịch vụ Tin học Thành Công')}</strong>
              <div style="font-size:12.5px;color:var(--text-secondary);margin-top:4px">MST: ${esc(s.tax_code || '0318899776')} • Hotline: ${esc(s.hotline || '1900 6868')}</div>
              <div style="font-size:12.5px;color:var(--text-secondary)">Địa chỉ: ${esc(s.address || '6, Hùng Vương, Khóm 5, Thành phố Cà Mau')}</div>
            </div>
            <div style="text-align:right">
              <strong style="font-size:18px;color:var(--primary)">${Number(o.need_vat_invoice) ? 'PHIẾU XUẤT KHO / YÊU CẦU VAT' : 'HÓA ĐƠN BÁN HÀNG'}</strong>
              <div class="mono" style="font-size:13px;margin-top:4px">Mã đơn: <strong>${esc(o.order_code)}</strong></div>
              <div style="font-size:12.5px;color:var(--muted)">Ngày đặt: ${esc(formatDateTime(o.created_at))} (GMT+7)</div>
            </div>
          </div>

          <div class="info-kv-grid" style="margin-bottom:14px">
            <div class="info-kv"><span>Khách hàng nhận hàng</span><strong>${esc(o.customer_name)} — ${esc(o.customer_phone)}</strong></div>
            <div class="info-kv"><span>Thanh toán</span><strong>${esc(PAY_METHOD[o.payment_method] || o.payment_method)} (${esc(ps.label)})</strong></div>
            <div class="info-kv"><span>Địa chỉ giao hàng</span><strong>${esc(o.shipping_address)}</strong></div>
            <div class="info-kv"><span>Vận chuyển</span><strong>${esc(SHIP_METHOD[o.shipping_method] || o.shipping_method)}</strong></div>
          </div>

          ${renderVatInfoBlock(o)}

          <table class="data-table" style="margin-bottom:14px">
            <thead><tr><th>STT</th><th>Sản phẩm</th><th>SKU</th><th>SL</th><th style="text-align:right">Đơn giá</th><th style="text-align:right">Thành tiền</th></tr></thead>
            <tbody>
              ${(o.items || []).map((it, idx) => `
                <tr>
                  <td>${idx + 1}</td>
                  <td>${esc(it.product_name)}</td>
                  <td class="mono">${esc(it.product_sku)}</td>
                  <td>${it.quantity}</td>
                  <td style="text-align:right" class="tabular">${vnd(it.unit_price)}</td>
                  <td style="text-align:right" class="tabular"><strong>${vnd(it.line_total)}</strong></td>
                </tr>`).join('')}
            </tbody>
          </table>

          <div style="max-width:320px;margin-left:auto">
            <div class="summary-row"><span>Tạm tính</span><span class="tabular">${vnd(o.subtotal)}</span></div>
            <div class="summary-row"><span>Giảm giá${o.coupon_code ? ` (${esc(o.coupon_code)})` : ''}</span><span class="tabular">-${vnd(o.discount_amount)}</span></div>
            <div class="summary-row"><span>Phí vận chuyển</span><span class="tabular">${vnd(o.shipping_fee)}</span></div>
            <div class="summary-total"><span>Tổng thanh toán</span><span class="tabular">${vnd(o.total_amount)}</span></div>
          </div>
          ${o.note ? `<p style="margin-top:14px;font-size:12.5px;color:var(--muted)">Ghi chú: ${esc(o.note)}</p>` : ''}
        </div>`,
      footHtml: `
        <button type="button" class="btn btn-outline no-print" onclick="window.Utils.closeModal()">Đóng</button>
        <button type="button" class="btn btn-primary no-print" onclick="window.print()">In / Lưu PDF</button>`,
    });
  };

  return { esc, vnd, assetUrl, ORDER_STATUS, PAY_METHOD, PAY_STATUS, SHIP_METHOD, specLabel, specDisplayVal, formatDateTime, stars, icons, toast, openModal, closeModal, copyText, getBankConfig, buildVietQrInfo, renderBankQrBox, renderVatInfoBlock, openPrintableInvoice };
})();
