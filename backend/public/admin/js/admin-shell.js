(function () {
  const collapsedKey = 'vessel_draft_admin_sidebar_collapsed';

  function createSidebarToggle() {
    const sidebar = document.querySelector('.sidebar');
    const brandSection = document.querySelector('.brand-section');
    if (!sidebar || !brandSection || brandSection.querySelector('[data-sidebar-toggle]')) return;
    const button = document.createElement('button');
    button.type = 'button';
    button.className = 'sidebar-toggle';
    button.dataset.sidebarToggle = 'true';
    button.setAttribute('aria-label', 'Collapse sidebar');
    button.innerHTML = '<span aria-hidden="true">‹</span>';
    button.addEventListener('click', function () {
      const collapsed = document.body.classList.toggle('sidebar-collapsed');
      window.localStorage.setItem(collapsedKey, collapsed ? '1' : '0');
      button.setAttribute('aria-label', collapsed ? 'Expand sidebar' : 'Collapse sidebar');
      button.innerHTML = '<span aria-hidden="true">' + (collapsed ? '›' : '‹') + '</span>';
    });
    brandSection.appendChild(button);
    if (window.localStorage.getItem(collapsedKey) === '1') {
      document.body.classList.add('sidebar-collapsed');
      button.setAttribute('aria-label', 'Expand sidebar');
      button.innerHTML = '<span aria-hidden="true">›</span>';
    }
  }

  function createSyncModal() {
    const link = document.querySelector('[data-settings-toggle]');
    if (!link || document.getElementById('syncSettingsModal')) return;
    const modal = document.createElement('div');
    modal.id = 'syncSettingsModal';
    modal.className = 'admin-modal-backdrop';
    modal.hidden = true;
    modal.innerHTML = '<section class="admin-modal" role="dialog" aria-modal="true" aria-labelledby="syncSettingsTitle">'
      + '<button type="button" class="admin-modal-close" data-sync-close aria-label="Close">×</button>'
      + '<div class="admin-modal-kicker">CONNECTION STATUS</div>'
      + '<h2 id="syncSettingsTitle">App &amp; Sync Settings</h2>'
      + '<p class="admin-modal-copy">The admin panel reads surveys, vessels, members and draft-reading evidence directly from the live server.</p>'
      + '<div class="sync-status"><span class="status-dot-pulse"></span><strong>Live server connected</strong><span id="syncStatusText">Ready</span></div>'
      + '<div class="admin-modal-actions"><button type="button" class="btn-secondary" data-sync-refresh>Refresh data</button><button type="button" class="btn-primary" data-sync-close>Close</button></div>'
      + '</section>';
    document.body.appendChild(modal);
    const close = function () { modal.hidden = true; };
    link.addEventListener('click', function (event) { event.preventDefault(); modal.hidden = false; });
    modal.querySelectorAll('[data-sync-close]').forEach(function (button) { button.addEventListener('click', close); });
    modal.addEventListener('click', function (event) { if (event.target === modal) close(); });
    modal.querySelector('[data-sync-refresh]').addEventListener('click', function () {
      const status = document.getElementById('syncStatusText');
      status.textContent = 'Refreshing…';
      window.dispatchEvent(new CustomEvent('vessel-admin-refresh'));
      window.setTimeout(function () { status.textContent = 'Refresh requested'; }, 400);
    });
  }

  document.addEventListener('DOMContentLoaded', function () {
    createSidebarToggle();
    createSyncModal();
  });
}());
