(function () {
  const tokenKey = 'vessel_draft_admin_token';
  const apiKey = 'vessel_draft_api_base_url';
  const defaultApiBase = 'https://surviwer-production.up.railway.app';

  function setApiBase(value) {
    const base = window.VesselAdminUtils.apiOrigin(value);
    window.localStorage.setItem(apiKey, base);
    return base;
  }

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

  async function fetchWithTimeout(url, options) {
    const controller = new AbortController();
    const callerSignal = options && options.signal;
    const forwardAbort = () => controller.abort();
    if (callerSignal?.aborted) controller.abort();
    else callerSignal?.addEventListener('abort', forwardAbort, {once: true});
    const configured = Number(window.VESSEL_ADMIN_REQUEST_TIMEOUT_MS);
    const duration = Number.isFinite(configured) && configured >= 1000
      ? Math.min(configured, 120000) : 20000;
    let timedOut = false;
    const timer = setTimeout(() => { timedOut = true; controller.abort(); }, duration);
    try {
      return await fetch(url, Object.assign({}, options, {signal: controller.signal}));
    } catch (error) {
      if (timedOut) throw new Error('The request timed out. Refresh records before retrying to check whether the operation completed.');
      throw error;
    } finally {
      clearTimeout(timer);
      callerSignal?.removeEventListener('abort', forwardAbort);
    }
  }

  async function request(path, options) {
    const headers = Object.assign(
      { Accept: 'application/json', 'Content-Type': 'application/json' },
      (options && options.headers) || {},
    );
    const accessToken = token();
    if (accessToken) headers.Authorization = 'Bearer ' + accessToken;
    let response;
    try { response = await fetchWithTimeout(apiBase() + path, Object.assign({}, options, { headers })); }
    catch (error) { setConnectionStatus('Connection unavailable', 'offline'); throw error; }
    setConnectionStatus('Server reachable', 'online');
    clearNotice('adminAuthNotice');
    let body = null;
    try { body = await response.json(); } catch (_) { /* response may be empty */ }
    if (!response.ok) {
      const message = body && body.message ? body.message : 'The server request failed.';
      const error = new Error(message);
      error.status = response.status;
      error.errors = body && body.errors;
      if ((response.status === 401 || response.status === 403) && !onLoginPage()) logout();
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
    const base = setApiBase(serverUrl || apiBase());
    const response = await fetchWithTimeout(base + '/api/v1/admin/login', {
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
    const accessToken = token();
    const base = apiBase();
    window.sessionStorage.removeItem(tokenKey);
    window.sessionStorage.removeItem('vessel_draft_admin_user');
    window.sessionStorage.removeItem('vessel_draft_last_activity');
    document.documentElement.style.visibility = 'hidden';
    if (accessToken) {
      const controller = new AbortController();
      setTimeout(() => controller.abort(), 2500);
      fetch(base + '/api/v1/auth/logout', {
        method: 'POST', keepalive: true, signal: controller.signal,
        headers: { Accept: 'application/json', Authorization: 'Bearer ' + accessToken },
      }).catch(() => {});
    }
    window.location.replace('login.html');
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

  window.VesselSurveyAuth = { fetchWithTimeout, apiBase, setApiBase, adminLogin, clearNotice, logout, request, requestAll, setConnectionStatus, showNotice, token };
  document.addEventListener('DOMContentLoaded', function () {
    if (onLoginPage()) return;
    const timeout = Math.max(2, Number(window.VESSEL_ADMIN_IDLE_MINUTES) || 30) * 60000;
    const activityKey = 'vessel_draft_last_activity';
    if (!sessionStorage.getItem(activityKey)) sessionStorage.setItem(activityKey, String(Date.now()));
    function checkIdleSession() {
      if (!token()) return false;
      const activity = Number(sessionStorage.getItem(activityKey));
      const elapsed = Date.now() - activity;
      if (!Number.isFinite(activity) || activity <= 0 || elapsed < 0 || elapsed >= timeout) {
        logout(); return false;
      }
      if (elapsed >= timeout - 60000) showNotice('sessionWarning', 'Session expires in less than one minute due to inactivity. Use the page to stay signed in.');
      return true;
    }
    if (!checkIdleSession()) { if (!token()) window.location.replace('login.html'); return; }
    requireAdmin();
    ['pointerdown','keydown','scroll'].forEach(event => document.addEventListener(event, () => {
      // Background tabs may suspend timers. Expiry must precede new activity.
      if (!checkIdleSession()) return;
      sessionStorage.setItem(activityKey, String(Date.now())); clearNotice('sessionWarning');
    }, {passive: true}));
    window.addEventListener('focus', checkIdleSession);
    document.addEventListener('visibilitychange', () => { if (!document.hidden) checkIdleSession(); });
    setInterval(checkIdleSession, 10000);
  });
}());
