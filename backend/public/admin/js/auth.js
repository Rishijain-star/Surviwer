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

  async function request(path, options) {
    const headers = Object.assign(
      { Accept: 'application/json', 'Content-Type': 'application/json' },
      (options && options.headers) || {},
    );
    const accessToken = token();
    if (accessToken) headers.Authorization = 'Bearer ' + accessToken;
    const response = await fetch(apiBase() + path, Object.assign({}, options, { headers }));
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
    request('/api/v1/auth/logout', { method: 'POST' }).catch(function () {}).finally(function () {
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
    if (!token()) {
      window.location.replace('login.html');
      return;
    }
    try {
      const body = await request('/api/v1/auth/me');
      if (!body.user || body.user.role !== 'admin') throw new Error('Administrator access is required.');
      window.sessionStorage.setItem('vessel_draft_admin_user', JSON.stringify(body.user));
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
    } catch (_) {
      window.sessionStorage.removeItem(tokenKey);
      window.sessionStorage.removeItem('vessel_draft_admin_user');
      window.location.replace('login.html');
    }
  }

  window.VesselSurveyAuth = { apiBase, adminLogin, logout, request, token };
  document.addEventListener('DOMContentLoaded', requireAdmin);
}());
