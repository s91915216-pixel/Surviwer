(function (root) {
  function csvText(value) {
    const text = String(value == null ? '' : value);
    return /^[\s\u0000-\u001f]*[=+\-@]/.test(text) ? "'" + text : text;
  }
  function csvCell(value) { return '"' + csvText(value).replace(/"/g, '""') + '"'; }
  function difference(left, right) {
    if (left == null || right == null || left === '' || right === '') return null;
    const a = Number(left), b = Number(right);
    return Number.isFinite(a) && Number.isFinite(b) ? a - b : null;
  }
  function apiOrigin(value) {
    const url = new URL(String(value).trim());
    if (!['http:', 'https:'].includes(url.protocol) || url.username || url.password || url.search || url.hash || url.pathname !== '/') {
      throw new Error('Enter an HTTP or HTTPS API origin without credentials, path, query or fragment.');
    }
    return url.origin;
  }
  function mediaUrl(value, base, extraOrigins = []) {
    if (!value) return '';
    try {
      const path = String(value);
      if (!/^https?:\/\//i.test(path) && !path.startsWith('/storage/')) return '';
      const url = new URL(path, base);
      if (!['http:', 'https:'].includes(url.protocol) || url.username || url.password ||
          ![new URL(base).origin, ...extraOrigins].includes(url.origin)) return '';
      return url.href;
    } catch (_) { return ''; }
  }
  root.VesselAdminUtils = {csvText, csvCell, difference, apiOrigin, mediaUrl};
  if (typeof module !== 'undefined') module.exports = root.VesselAdminUtils;
}(typeof window === 'undefined' ? globalThis : window));
