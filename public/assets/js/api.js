/* API client dùng URL động tương đối theo domain thật (không ghi cứng localhost) */
window.Api = (() => {
  const getCsrf = () => (window.__APP_CONFIG__ && window.__APP_CONFIG__.csrfToken)
    || document.querySelector('meta[name="csrf-token"]')?.content || '';

  const setCsrf = (token) => {
    if (!token) return;
    if (window.__APP_CONFIG__) window.__APP_CONFIG__.csrfToken = token;
    const m = document.querySelector('meta[name="csrf-token"]');
    if (m) m.setAttribute('content', token);
  };

  async function request(method, path, body = null, isFormData = false, retryLeft = null) {
    const url = path.replace(/^\/+/, '');
    const headers = { 'X-Requested-With': 'XMLHttpRequest' };
    if (method !== 'GET' && method !== 'HEAD') {
      headers['X-CSRF-Token'] = getCsrf();
    }
    const opts = { method, headers, credentials: 'same-origin' };
    if (body !== null) {
      if (isFormData) {
        opts.body = body;
      } else {
        headers['Content-Type'] = 'application/json';
        opts.body = JSON.stringify(body);
      }
    }
    const attemptsLeft = retryLeft !== null ? retryLeft : (method === 'GET' ? 2 : 0);
    let res;
    try {
      res = await fetch(url, opts);
    } catch (netErr) {
      if (attemptsLeft > 0) {
        await new Promise((r) => setTimeout(r, 1200));
        return request(method, path, body, isFormData, attemptsLeft - 1);
      }
      throw netErr;
    }
    if ((res.status === 502 || res.status === 503 || res.status === 504) && attemptsLeft > 0) {
      await new Promise((r) => setTimeout(r, 1200));
      return request(method, path, body, isFormData, attemptsLeft - 1);
    }
    let json = {};
    try { json = await res.json(); } catch (_) { json = { success: false, message: 'Phản hồi máy chủ không hợp lệ.' }; }
    if (json?.data?.csrf_token) setCsrf(json.data.csrf_token);
    if (!res.ok || json.success === false) {
      const err = new Error(json.message || `Lỗi máy chủ (${res.status})`);
      err.status = res.status;
      throw err;
    }
    return json;
  }

  return {
    get: (p) => request('GET', p),
    post: (p, b) => request('POST', p, b),
    put: (p, b) => request('PUT', p, b),
    del: (p) => request('DELETE', p),
    upload: (p, fd) => request('POST', p, fd, true),
    setCsrf,
  };
})();
