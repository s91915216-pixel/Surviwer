(function () {
  const pendingButtons = new WeakSet();
  function setBusy(button, busy) {
    if (!button) return;
    if (busy) button.style.setProperty('--api-spinner-color', getComputedStyle(button).color);
    button.classList.toggle('is-api-busy', busy);
    if (busy) button.setAttribute('aria-busy', 'true');
    else { button.removeAttribute('aria-busy'); button.style.removeProperty('--api-spinner-color'); }
  }
  async function withBusy(button, task) {
    if (!button) return task();
    if (pendingButtons.has(button)) return;
    const disabled = button.disabled;
    pendingButtons.add(button); button.disabled = true; setBusy(button, true);
    try { return await task(); }
    finally { pendingButtons.delete(button); setBusy(button, false); button.disabled = disabled; }
  }

  function notify(message) {
    let node = document.getElementById('adminFeedback');
    if (!node) {
      node = document.createElement('div');
      node.id = 'adminFeedback';
      node.setAttribute('role', 'status');
      node.setAttribute('aria-live', 'polite');
      node.className = 'admin-feedback';
      const text = document.createElement('span');
      const close = document.createElement('button');
      close.type = 'button'; close.textContent = 'Dismiss';
      close.addEventListener('click', () => { node.hidden = true; });
      node.append(text, close); document.body.append(node);
    }
    node.firstChild.textContent = message; node.hidden = false;
  }
  function form(title, fields, submit) {
    return new Promise(resolve => {
      const previous = document.activeElement;
      let busy = false;
      const dialog = document.createElement('dialog');
      dialog.className = 'admin-dialog';
      const heading = document.createElement('h2');
      heading.id = 'adminDialogTitle'; heading.textContent = title;
      dialog.setAttribute('aria-labelledby', heading.id);
      const form = document.createElement('form');
      form.noValidate = true;
      const inputs = {};
      const fieldErrors = {};
      fields.forEach(field => {
        const label = document.createElement('label'); label.textContent = field.label;
        const input = document.createElement('input');
        input.type = field.type || 'text'; input.value = field.value ?? '';
        input.required = true;
        if (input.type === 'number') { input.min = '0'; input.step = 'any'; }
        const feedback = document.createElement('span'); feedback.setAttribute('role', 'alert');
        feedback.id = 'error-' + field.name; input.setAttribute('aria-describedby', feedback.id);
        fieldErrors[field.name] = feedback;
        inputs[field.name] = input; label.append(input, feedback); form.append(label);
      });
      const error = document.createElement('p'); error.id = 'adminDialogError'; error.setAttribute('role', 'alert');
      const cancel = document.createElement('button'); cancel.type = 'button'; cancel.textContent = 'Cancel';
      const save = document.createElement('button'); save.type = 'submit'; save.textContent = fields.length ? 'Save' : 'Delete permanently';
      const finish = result => { dialog.close(); dialog.remove(); previous?.focus(); resolve(result); };
      cancel.addEventListener('click', () => { if (!busy) finish(false); });
      dialog.addEventListener('cancel', event => { event.preventDefault(); if (!busy) finish(false); });
      form.addEventListener('submit', async event => {
        event.preventDefault();
        if (busy) return;
        const values = {};
        Object.values(fieldErrors).forEach(label => { label.textContent = ''; });
        for (const [key, input] of Object.entries(inputs)) {
          if (!input.value.trim() || (input.type === 'number' && (!Number.isFinite(Number(input.value)) || Number(input.value) < 0))) {
            error.textContent = 'Enter finite quantities of zero or more in MT.';
            fieldErrors[key].textContent = error.textContent; input.focus(); return;
          }
          values[key] = input.type === 'number' ? Number(input.value) : input.value;
        }
        busy = true;
        dialog.setAttribute('aria-busy', 'true');
        setBusy(save, true);
        save.disabled = cancel.disabled = true;
        try { if (submit) await submit(values); finish(true); }
        catch (failure) {
          error.textContent = failure.message || 'Unable to save. Please retry.';
          Object.entries(failure.errors || {}).forEach(([key, messages]) => { if (fieldErrors[key]) fieldErrors[key].textContent = messages.join(', '); });
        }
        finally { busy = false; setBusy(save, false); dialog.removeAttribute('aria-busy'); save.disabled = cancel.disabled = false; }
      });
      form.append(error, cancel, save); dialog.append(heading, form); document.body.append(dialog);
      dialog.showModal(); (Object.values(inputs)[0] || cancel).focus();
    });
  }
  window.AdminUI = { notify, form, setBusy, withBusy, confirm: message => form(message + ' This action is recorded in the audit log. Continue?', []) };
  document.addEventListener('DOMContentLoaded', () => {
    document.querySelectorAll('svg:not([aria-label])').forEach(svg => svg.setAttribute('aria-hidden', 'true'));
    document.querySelectorAll('table').forEach(table => {
      const parent = document.createElement('div');
      table.before(parent); parent.append(table);
      parent.classList.add('admin-table-scroll'); parent.tabIndex = 0;
      parent.setAttribute('role', 'region'); parent.setAttribute('aria-label', 'Scrollable data table');
    });
  });
}());
