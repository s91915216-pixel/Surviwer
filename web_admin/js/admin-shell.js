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

  function createMobileMenuToggle() {
    const sidebar = document.querySelector('.sidebar');
    const headerActions = document.querySelector('.top-header .header-actions');
    if (!sidebar || !headerActions || headerActions.querySelector('[data-mobile-menu-toggle]')) return;

    if (!sidebar.id) sidebar.id = 'adminSidebar';
    const toggle = document.createElement('button');
    toggle.type = 'button';
    toggle.className = 'mobile-menu-toggle';
    toggle.dataset.mobileMenuToggle = 'true';
    toggle.setAttribute('aria-controls', sidebar.id);
    toggle.setAttribute('aria-expanded', 'false');
    toggle.innerHTML = '<span aria-hidden="true">☰</span><span>Menu</span>';
    headerActions.insertBefore(toggle, headerActions.firstChild);

    const backdrop = document.createElement('button');
    backdrop.type = 'button';
    backdrop.className = 'mobile-nav-backdrop';
    backdrop.setAttribute('aria-label', 'Close navigation');
    backdrop.hidden = true;
    document.body.insertBefore(backdrop, sidebar);

    function closeMenu(returnFocus) {
      document.body.classList.remove('sidebar-mobile-open');
      backdrop.hidden = true;
      toggle.setAttribute('aria-expanded', 'false');
      if (returnFocus) toggle.focus();
    }

    toggle.addEventListener('click', function () {
      const isOpen = document.body.classList.toggle('sidebar-mobile-open');
      backdrop.hidden = !isOpen;
      toggle.setAttribute('aria-expanded', String(isOpen));
      if (isOpen) {
        const firstLink = sidebar.querySelector('.nav-link');
        if (firstLink) firstLink.focus();
      }
    });
    backdrop.addEventListener('click', function () { closeMenu(true); });
    sidebar.querySelectorAll('.nav-link').forEach(function (link) {
      link.addEventListener('click', function () { closeMenu(false); });
    });
    document.addEventListener('keydown', function (event) {
      if (event.key === 'Escape' && document.body.classList.contains('sidebar-mobile-open')) {
        closeMenu(true);
      }
    });
  }

  function enhancePageModals() {
    document.querySelectorAll('.modal-overlay').forEach(function (overlay) {
      const dialog = overlay.querySelector('.modal-box');
      if (!dialog) return;
      let wasOpen = overlay.classList.contains('active');
      let returnFocus = null;

      function focusableElements() {
        return Array.from(dialog.querySelectorAll(
          'button:not([disabled]), a[href], input:not([disabled]), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])',
        )).filter(function (element) { return element.offsetParent !== null; });
      }

      overlay.addEventListener('keydown', function (event) {
        if (event.key === 'Escape') {
          event.preventDefault();
          overlay.classList.remove('active');
          return;
        }
        if (event.key !== 'Tab') return;
        const focusable = focusableElements();
        if (!focusable.length) {
          event.preventDefault();
          dialog.focus();
          return;
        }
        const first = focusable[0];
        const last = focusable[focusable.length - 1];
        if (event.shiftKey && document.activeElement === first) {
          event.preventDefault();
          last.focus();
        } else if (!event.shiftKey && document.activeElement === last) {
          event.preventDefault();
          first.focus();
        }
      });

      new MutationObserver(function () {
        const isOpen = overlay.classList.contains('active');
        if (isOpen && !wasOpen) {
          wasOpen = true;
          returnFocus = document.activeElement;
          const first = focusableElements()[0];
          if (first) first.focus();
          else dialog.focus();
        } else if (!isOpen && wasOpen) {
          wasOpen = false;
          if (returnFocus && returnFocus.isConnected) returnFocus.focus();
        }
      }).observe(overlay, { attributes: true, attributeFilter: ['class'] });
    });
  }

  function createSyncModal() {
    const link = document.querySelector('[data-settings-toggle]');
    if (!link || document.getElementById('syncSettingsModal')) return;
    const modal = document.createElement('div');
    modal.id = 'syncSettingsModal';
    modal.className = 'admin-modal-backdrop';
    modal.hidden = true;
    modal.innerHTML = '<section class="admin-modal" role="dialog" aria-modal="true" aria-labelledby="syncSettingsTitle" tabindex="-1">'
      + '<button type="button" class="admin-modal-close" data-sync-close aria-label="Close">×</button>'
      + '<div class="admin-modal-kicker">CONNECTION STATUS</div>'
      + '<h2 id="syncSettingsTitle">Server Connection</h2>'
      + '<p class="admin-modal-copy">The admin panel reads surveys, vessels, members and draft-reading evidence directly from the server.</p>'
      + '<div class="sync-status"><span class="status-dot-pulse" aria-hidden="true"></span><strong id="syncConnectionLabel" role="status" aria-live="polite">Checking server connection…</strong><span id="syncStatusText" role="status" aria-live="polite">Not refreshed yet</span></div>'
      + '<div class="admin-modal-actions"><button type="button" class="btn-secondary" data-sync-refresh>Refresh data</button><button type="button" class="btn-primary" data-sync-close>Close</button></div>'
      + '</section>';
    document.body.appendChild(modal);
    const dialog = modal.querySelector('.admin-modal');
    const closeButton = modal.querySelector('.admin-modal-close');
    const status = document.getElementById('syncStatusText');
    const refreshButton = modal.querySelector('[data-sync-refresh]');

    function close() {
      modal.hidden = true;
      link.focus();
    }

    link.addEventListener('click', function (event) {
      event.preventDefault();
      modal.hidden = false;
      closeButton.focus();
    });
    modal.querySelectorAll('[data-sync-close]').forEach(function (button) {
      button.addEventListener('click', close);
    });
    modal.addEventListener('click', function (event) {
      if (event.target === modal) close();
    });
    modal.addEventListener('keydown', function (event) {
      if (event.key === 'Escape') {
        event.preventDefault();
        close();
        return;
      }
      if (event.key !== 'Tab') return;
      const focusable = Array.from(dialog.querySelectorAll(
        'button:not([disabled]), a[href], input:not([disabled]), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])',
      ));
      if (!focusable.length) return;
      const first = focusable[0];
      const last = focusable[focusable.length - 1];
      if (event.shiftKey && document.activeElement === first) {
        event.preventDefault();
        last.focus();
      } else if (!event.shiftKey && document.activeElement === last) {
        event.preventDefault();
        first.focus();
      }
    });
    refreshButton.addEventListener('click', function () {
      const tasks = [];
      refreshButton.disabled = true; window.AdminUI?.setBusy(refreshButton, true);
      status.textContent = 'Refreshing…';
      window.dispatchEvent(new CustomEvent('vessel-admin-refresh', {
        detail: { waitUntil: function (task) { tasks.push(Promise.resolve(task)); } },
      }));
      if (!tasks.length) {
        status.textContent = 'No data refresh handlers are available.';
        window.AdminUI?.setBusy(refreshButton, false); refreshButton.disabled = false;
        return;
      }
      Promise.all(tasks.map(function (task) {
        return task.then(function (result) { return result !== false; }, function () { return false; });
      })).then(function (results) {
        const complete = results.filter(Boolean).length;
        status.textContent = complete === results.length
          ? 'Updated just now'
          : complete + ' of ' + results.length + ' data sources refreshed';
      }).finally(function () {
        window.AdminUI?.setBusy(refreshButton, false); refreshButton.disabled = false;
      });
    });
  }

  document.addEventListener('DOMContentLoaded', function () {
    createSidebarToggle();
    createMobileMenuToggle();
    enhancePageModals();
    createSyncModal();
  });
}());
