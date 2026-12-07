(function () {
  const tokenKey = 'vessel_draft_admin_token';
  const apiKey = 'vessel_draft_api_base_url';
  const defaultApiBase = 'https://surviwer-production.up.railway.app';

  function apiBase() {
    return (window.localStorage.getItem(apiKey) || defaultApiBase).replace(/\/$/, '');
  }

  function token() {
    return window.sessionStorage.getItem(tokenKey);
  }

  function setConnectionStatus(message, state) {
    document.querySelectorAll('[data-connection-status]').forEach(function (label) {
      label.textContent = message;
      label.setAttribute('role', 'status');
      label.setAttribute('aria-live', 'polite');
    });
    const modalLabel = document.getElementById('syncConnectionLabel');
    if (modalLabel) modalLabel.textContent = message;
    document.querySelectorAll('.status-dot-pulse').forEach(function (dot) {
      dot.classList.toggle('is-offline', state === 'offline');
      dot.classList.toggle('is-checking', state === 'checking');
    });
    const modalStatus = document.querySelector('.sync-status');
    if (modalStatus) modalStatus.classList.toggle('is-offline', state === 'offline');
  }

  function showNotice(id, message) {
    let notice = document.getElementById(id);
    if (!notice) {
      const wrapper = document.querySelector('.main-wrapper');
      if (!wrapper) return;
      notice = document.createElement('p');
      notice.id = id;
      notice.className = 'admin-notice';
      notice.setAttribute('role', 'alert');
      wrapper.insertBefore(notice, wrapper.querySelector('.content-area'));
    }
    notice.textContent = message;
    notice.hidden = !message;
  }

  function clearNotice(id) {
    const notice = document.getElementById(id);
    if (notice) notice.remove();
  }

  async function request(path, options) {
    const headers = Object.assign(
      { Accept: 'application/json', 'Content-Type': 'application/json' },
      (options && options.headers) || {},
    );
    const accessToken = token();
    if (accessToken) headers.Authorization = 'Bearer ' + accessToken;
    const response = await fetch(apiBase() + path, Object.assign({}, options, { headers }));
    setConnectionStatus('Server reachable', 'online');
    clearNotice('adminAuthNotice');
    let body = null;
    try { body = await response.json(); } catch (_) { /* response may be empty */ }
    if (!response.ok) {
      const message = body && body.message ? body.message : 'The server request failed.';
      const error = new Error(message);
      error.status = response.status;
      throw error;
    }
    return body;
  }

  async function requestAll(path) {
    const records = [];
    let page = 1;
    let total = 0;
    while (true) {
      const parts = path.split('?');
      const query = new URLSearchParams(parts[1] || '');
      query.set('per_page', '100');
      query.set('page', String(page));
      const response = await request(parts[0] + '?' + query.toString());
      if (!response || !Array.isArray(response.data)) {
        throw new Error('The server returned an invalid paginated response.');
      }
      records.push.apply(records, response.data);
      total = Number(response.total) || records.length;
      const lastPage = Number(response.last_page);
      if (!Number.isFinite(lastPage) || page >= lastPage) break;
      page += 1;
    }
    return { data: records, total: total };
  }

  async function adminLogin(identifier, password, serverUrl) {
    const base = (serverUrl || apiBase()).replace(/\/$/, '');
    window.localStorage.setItem(apiKey, base);
    const response = await fetch(base + '/api/v1/admin/login', {
      method: 'POST',
      headers: { Accept: 'application/json', 'Content-Type': 'application/json' },
      body: JSON.stringify({ identifier: identifier.trim(), password, device_name: 'admin-web' }),
    });
    const body = await response.json().catch(function () { return {}; });
    if (!response.ok || !body.token || !body.user || body.user.role !== 'admin') {
      throw new Error(body.message || 'Administrator sign-in failed.');
    }
    window.sessionStorage.setItem(tokenKey, body.token);
    window.sessionStorage.setItem('vessel_draft_admin_user', JSON.stringify(body.user));
    return body.user;
  }

  function logout() {
    request('/api/v1/auth/logout', { method: 'POST' }).catch(function (error) {
      console.error('Server logout failed; clearing the local session anyway.', error);
    }).finally(function () {
      window.sessionStorage.removeItem(tokenKey);
      window.sessionStorage.removeItem('vessel_draft_admin_user');
      window.location.href = 'login.html';
    });
  }

  function onLoginPage() {
    return window.location.pathname.endsWith('/login.html') || window.location.pathname.endsWith('/login');
  }

  async function requireAdmin() {
    if (onLoginPage()) return;
    setConnectionStatus('Checking server connection…', 'checking');
    if (!token()) {
      setConnectionStatus('Sign-in required', 'offline');
      window.location.replace('login.html');
      return;
    }
    try {
      const body = await request('/api/v1/auth/me');
      if (!body.user || body.user.role !== 'admin') {
        window.sessionStorage.removeItem(tokenKey);
        window.sessionStorage.removeItem('vessel_draft_admin_user');
        setConnectionStatus('Administrator access required', 'offline');
        window.location.replace('login.html');
        return;
      }
      window.sessionStorage.setItem('vessel_draft_admin_user', JSON.stringify(body.user));
      setConnectionStatus('Server connected', 'online');
      clearNotice('adminAuthNotice');
      const name = document.querySelector('.user-name-text');
      if (name) name.textContent = body.user.name || body.user.email || 'Administrator';
      let actions = document.querySelector('.header-actions');
      if (!actions) {
        const header = document.querySelector('.top-header');
        if (header) {
          actions = document.createElement('div');
          actions.className = 'header-actions';
          header.appendChild(actions);
        }
      }
      if (actions && !actions.querySelector('[data-logout]')) {
        const button = document.createElement('button');
        button.type = 'button';
        button.dataset.logout = 'true';
        button.className = 'btn-secondary header-logout';
        button.textContent = 'Log out';
        button.addEventListener('click', logout);
        actions.appendChild(button);
      }
      window.dispatchEvent(new CustomEvent('vessel-admin-ready', { detail: body.user }));
    } catch (error) {
      if (error.status === 401 || error.status === 403) {
        window.sessionStorage.removeItem(tokenKey);
        window.sessionStorage.removeItem('vessel_draft_admin_user');
        setConnectionStatus('Session expired', 'offline');
        window.location.replace('login.html');
        return;
      }
      setConnectionStatus('Connection unavailable', 'offline');
      showNotice('adminAuthNotice', 'The server could not verify your session. Check your connection and refresh this page to retry.');
      console.error('Could not verify the administrator session.', error);
    }
  }

  window.VesselSurveyAuth = { apiBase, adminLogin, clearNotice, logout, request, requestAll, setConnectionStatus, showNotice, token };
  document.addEventListener('DOMContentLoaded', requireAdmin);
}());
