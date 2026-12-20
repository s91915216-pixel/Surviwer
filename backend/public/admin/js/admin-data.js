(function () {
  const stationLabels = { FP: 'FP', FS: 'FS', MP: 'MP', MS: 'MS', AP: 'AP', AS: 'AS' };
  let selectedRecord = null;
  let recordsCache = [];

  function escapeHtml(value) {
    return String(value == null ? '' : value).replace(/[&<>"']/g, function (char) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[char];
    });
  }

  function mediaUrl(value) {
    return window.VesselAdminUtils.mediaUrl(value, window.VesselSurveyAuth.apiBase(), window.VESSEL_MEDIA_ORIGINS || []);
  }

  function number(value, digits) {
    if (value == null || value === '' || !Number.isFinite(Number(value))) return '—';
    return Number(value).toLocaleString(undefined, { minimumFractionDigits: digits || 0, maximumFractionDigits: digits || 3 });
  }

  function result(record, key) {
    return record.calculation_results && record.calculation_results[key];
  }

  function readings(record) {
    const map = {};
    (record.readings || []).forEach(function (reading) { map[reading.station] = reading.reading_m; });
    return map;
  }

  function discrepancy(record) {
    const draft = Number(result(record, 'cargo_mt'));
    const shore = Number(record.shore_scale_cargo_mt);
    if (result(record, 'cargo_mt') == null || record.shore_scale_cargo_mt == null || !Number.isFinite(draft) || !Number.isFinite(shore)) return null;
    return { mt: shore - draft, pct: draft === 0 ? null : ((shore - draft) / draft) * 100 };
  }

  function isFlagged(record) {
    const diff = discrepancy(record);
    return record.status === 'rejected' || Boolean(diff && Math.abs(diff.pct) > 0.5);
  }

  function renderDashboard(summary, records) {
    const cards = document.querySelectorAll('.kpi-number');
    if (cards[0]) cards[0].textContent = number(summary.vessels, 0);
    if (cards[1]) cards[1].textContent = number(summary.active_members ?? summary.active_surveyors, 0);
    if (cards[2]) cards[2].textContent = number(summary.surveys_this_month, 0);
    if (cards[3]) cards[3].textContent = number(summary.needs_review, 0);

    const body = document.getElementById('surveysBody');
    if (!body) return;
    if (!records.length) {
      body.innerHTML = '<tr><td colspan="7" class="empty-state">No surveys have been synced yet.</td></tr>';
      return;
    }
    body.innerHTML = records.map(function (record) {
      const flagged = isFlagged(record);
      const diff = discrepancy(record);
      const calculation = result(record, 'quarter_mean_draft_m');
      const displacement = result(record, 'final_displacement_mt');
      const cargo = result(record, 'cargo_mt');
      const status = record.status === 'approved' ? 'Approved' : (record.status || 'Draft');
      const statusClass = flagged ? 'badge-danger' : 'badge-verified';
      const shortExcess = cargo != null && record.bl_cargo_mt != null && Number.isFinite(Number(cargo)) && Number.isFinite(Number(record.bl_cargo_mt))
        ? Number(cargo) - Number(record.bl_cargo_mt)
        : null;
      const shortExcessText = shortExcess === null
        ? 'Not Entered'
        : (shortExcess < 0 ? number(Math.abs(shortExcess), 3) + ' MT Short' : number(shortExcess, 3) + ' MT Excess');
      const diffText = diff ? number(diff.mt, 0) + ' MT (' + (diff.pct > 0 ? '+' : '') + number(diff.pct, 2) + '%)' : '—';
      const blText = record.bl_cargo_mt != null && record.bl_cargo_mt !== '' && Number.isFinite(Number(record.bl_cargo_mt)) ? number(record.bl_cargo_mt, 3) + ' MT' : 'Not Entered';
      const shoreText = record.shore_scale_cargo_mt != null && record.shore_scale_cargo_mt !== '' && Number.isFinite(Number(record.shore_scale_cargo_mt)) ? number(record.shore_scale_cargo_mt, 3) + ' MT' : 'Not Entered';
      return '<tr data-status="' + (flagged ? 'flagged' : 'verified') + '" align="center">'
        + '<td><a href="surveys.html?survey=' + encodeURIComponent(record.id) + '" class="survey-id-tag">' + escapeHtml(record.id) + '</a></td>'
        + '<td><span class="vessel-name">' + escapeHtml(record.vessel && record.vessel.name) + '</span><span class="vessel-imo">IMO: ' + escapeHtml(record.vessel && record.vessel.imo_number) + '</span></td>'
        + '<td><div class="draft-val">' + number(calculation, 3) + ' m</div><div class="disp-sub">' + number(displacement, 3) + ' MT</div></td>'
        + '<td><div class="draft-val">B/L: ' + escapeHtml(blText) + '</div><div class="disp-sub">Survey: ' + number(cargo, 3) + ' MT</div></td>'
        + '<td><div class="draft-val">' + escapeHtml(shortExcessText) + '</div><div class="disp-sub">Draft survey − B/L</div></td>'
        + '<td><div class="draft-val">' + escapeHtml(diffText) + '</div><div class="disp-sub">Shore: ' + escapeHtml(shoreText) + '</div></td>'
        + '<td><span class="badge ' + statusClass + '">' + escapeHtml(status + (flagged ? ' · Needs review' : '')) + '</span></td>'
        + '</tr>';
    }).join('');
  }

  function renderSurveyList(records) {
    const list = document.getElementById('surveysList');
    if (!list) return;
    list.innerHTML = '';
    if (!records.length) {
      list.innerHTML = '<div class="empty-state">No synced surveys are available.</div>';
      selectedRecord = null;
      updateApproveButton(null);
      document.getElementById('inspVessel').textContent = 'No surveys available';
      document.getElementById('inspSub').textContent = 'No survey records are available to inspect.';
      document.getElementById('signedText').textContent = 'No survey selected';
      ['markFP', 'markFS', 'markMP', 'markMS', 'markAP', 'markAS', 'markFPStatus', 'markFSStatus', 'markMPStatus', 'markMSStatus', 'markAPStatus', 'markASStatus', 'hydroMean', 'hydroTrim', 'hydroDisp', 'hydroDwt', 'finBL', 'finDraft', 'finShore', 'finDisc'].forEach(function (id) {
        const element = document.getElementById(id);
        if (element) element.textContent = '—';
      });
      document.getElementById('finDiscTile').className = 'hydro-tile';
      document.getElementById('finDiscBadge').textContent = '—';
      document.getElementById('evidenceGallery').innerHTML = '<div class="empty-state">No captured draft evidence is available.</div>';
      return;
    }
    const requestedSurveyId = new URLSearchParams(window.location.search).get('survey');
    const requestedIndex = requestedSurveyId
      ? records.findIndex(function (record) { return String(record.id) === requestedSurveyId; })
      : -1;
    const currentIndex = selectedRecord
      ? records.findIndex(function (record) { return String(record.id) === String(selectedRecord.id); })
      : -1;
    const selectedIndex = requestedIndex >= 0 ? requestedIndex : (currentIndex >= 0 ? currentIndex : 0);
    records.forEach(function (record, index) {
      const item = document.createElement('div');
      item.tabIndex = 0; item.setAttribute('role', 'button');
      item.addEventListener('keydown', event => { if (event.key === 'Enter' || event.key === ' ') { event.preventDefault(); item.click(); } });
      item.className = 'survey-item' + (index === selectedIndex ? ' active' : '');
      const flagged = isFlagged(record);
      item.dataset.status = flagged ? 'flagged' : 'verified';
      item.innerHTML = '<div class="item-top"><span class="item-id">' + escapeHtml(record.id) + '</span><span class="badge ' + (flagged ? 'badge-danger' : 'badge-verified') + '">' + escapeHtml(record.status || 'Draft') + '</span></div>'
        + '<div class="item-vessel">' + escapeHtml(record.vessel && record.vessel.name) + '</div>'
        + '<div class="item-meta">' + escapeHtml(record.survey_date || '') + ' • ' + escapeHtml(record.port || '—') + '</div>';
      item.addEventListener('click', function () {
        document.querySelectorAll('.survey-item').forEach(function (node) { node.classList.remove('active'); });
        item.classList.add('active');
        inspect(record, item);
      });
      list.appendChild(item);
      if (index === selectedIndex && typeof window.selectSurvey === 'function') inspect(record, item);
    });
  }

  function inspect(record, item) {
    selectedRecord = record;
    const draftReadings = readings(record);
    const calculation = record.calculation_results || {};
    if (typeof window.selectSurvey === 'function') {
      window.selectSurvey(
        record.id,
        record.vessel && record.vessel.name || 'Unknown vessel',
        record.port || '—',
        record.survey_date || '—',
        draftReadings.FP ?? '—', draftReadings.FS ?? '—', draftReadings.MP ?? '—', draftReadings.MS ?? '—', draftReadings.AP ?? '—', draftReadings.AS ?? '—',
        number(calculation.quarter_mean_draft_m, 3) + ' m',
        number(calculation.real_trim_m, 3) + ' m',
        number(calculation.final_displacement_mt, 3) + ' MT',
        number(calculation.cargo_mt, 3) + ' MT',
        record.bl_cargo_mt == null || record.bl_cargo_mt === '' ? null : Number(record.bl_cargo_mt),
        calculation.cargo_mt == null ? null : Number(calculation.cargo_mt),
        record.shore_scale_cargo_mt == null || record.shore_scale_cargo_mt === '' ? null : Number(record.shore_scale_cargo_mt),
        record.status === 'approved', item,
      );
    }
    updateApproveButton(record);
    renderEvidence(record);
  }

  function renderEvidence(record) {
    const gallery = document.getElementById('evidenceGallery');
    if (!gallery) return;
    const observations = record.observations || [];
    if (!observations.length) {
      gallery.innerHTML = '<div class="empty-state">No captured draft evidence has been synced for this survey.</div>';
      return;
    }
    gallery.innerHTML = observations.map(function (observation) {
      const imagePath = mediaUrl(observation.image_path);
      const videoPath = mediaUrl(observation.video_path);
      const mediaLink = function (path) { return /^https?:\/\//i.test(path) || path.indexOf('/storage/') === 0; };
      let media = '';
      if (mediaLink(imagePath)) {
        media += '<a href="' + escapeHtml(imagePath) + '" target="_blank" rel="noopener"><img src="' + escapeHtml(imagePath) + '" alt="' + escapeHtml(observation.station) + ' draft photo"></a>';
      }
      if (mediaLink(videoPath)) {
        media += '<video controls preload="metadata" src="' + escapeHtml(videoPath) + '" aria-label="' + escapeHtml(observation.station) + ' draft video"></video><a href="' + escapeHtml(videoPath) + '" target="_blank" rel="noopener">Open original video</a>';
      }
      if (!media) media = '<div class="evidence-placeholder">Media missing or unavailable</div>';
      const evidenceLabel = videoPath ? (imagePath ? 'Photo + video evidence' : 'Video evidence') : (imagePath ? 'Photo evidence' : 'OCR only');
      const confidence = Number(observation.confidence);
      const hasConfidence = observation.confidence != null && observation.confidence !== '' && Number.isFinite(confidence);
      const audit = [
        ['OCR suggestion', number(observation.suggested_reading_m, 3) + ' m'],
        ['Final reading', number(readings(record)[observation.station], 3) + ' m'],
        ['Confidence', hasConfidence ? number(confidence, 1) + '%' : 'Unavailable — verify mark'],
        ['Source / model', (observation.source || 'Not recorded') + ' / ' + (observation.model_version || 'Not recorded')],
        ['Raw OCR', observation.raw_ocr_text || 'Not recorded'],
        ['Captured', observation.captured_at || 'Not recorded'],
      ];
      (observation.reviews || []).forEach(function (review) {
        audit.push(['Review', (review.action || 'Not recorded') + ' • ' + number(review.reviewed_reading_m, 3) + ' m']);
        audit.push(['Correction reason', review.correction_reason || 'Not recorded']);
        audit.push(['Verifier', review.reviewer?.name || review.reviewer_id || review.created_by || 'Not recorded']);
        audit.push(['Reviewed', review.reviewed_at || 'Not recorded']);
      });
      if (!(observation.reviews || []).length) audit.push(['Verifier', 'Not recorded']);
      return '<article class="evidence-card">' + media + '<div class="evidence-card-body"><strong>' + escapeHtml(observation.station) + '</strong><br>' + escapeHtml(evidenceLabel)
        + audit.map(field => '<div>' + escapeHtml(field[0]) + ': ' + escapeHtml(field[1]) + '</div>').join('')
        + (!hasConfidence || confidence < 80 ? '<strong>Low or unavailable confidence — review required</strong>' : '')
        + '</div></article>';
    }).join('');
  }

  async function printSelectedSurvey() {
    if (!selectedRecord) { AdminUI.notify('Select a survey before downloading a report.'); return; }
    const button = document.getElementById('printReportButton');
    if (button) { button.disabled = true; AdminUI.setBusy(button, true); }
    try {
      const auth = window.VesselSurveyAuth;
      const response = await auth.fetchWithTimeout(auth.apiBase() + '/api/v1/surveys/' + encodeURIComponent(selectedRecord.id) + '/report.pdf', {
        headers: {Accept: 'application/pdf', Authorization: 'Bearer ' + auth.token()},
      });
      if (!response.ok) {
        if (response.status === 401 || response.status === 403) auth.logout();
        const body = await response.json().catch(() => ({}));
        throw new Error(body.message || 'The report could not be generated. Retry after checking survey completeness.');
      }
      const blob = await response.blob();
      if ((await blob.slice(0, 5).text()) !== '%PDF-') throw new Error('The server did not return a valid PDF report.');
      const url = URL.createObjectURL(blob); const link = document.createElement('a');
      link.href = url; link.download = 'survey-' + selectedRecord.id.replace(/[^a-z0-9_-]/gi, '_') + '.pdf';
      link.click(); setTimeout(() => URL.revokeObjectURL(url), 1000);
    } catch (error) { AdminUI.notify(error.message); }
    finally { if (button) { AdminUI.setBusy(button, false); button.disabled = false; } }
  }

  function exportCsv() {
    const headers = ['Survey ID', 'Vessel', 'IMO', 'Date', 'Port', 'Status', 'B/L Cargo MT', 'Draft Survey Cargo MT', 'Short/Excess MT', 'Shore Scale MT'];
    const csvText = window.VesselAdminUtils.csvText;
    const rows = recordsCache.map(function (record) {
      const cargo = Number(result(record, 'cargo_mt'));
      const bl = Number(record.bl_cargo_mt);
      return [
        csvText(record.id),
        csvText(record.vessel && record.vessel.name),
        csvText(record.vessel && record.vessel.imo_number),
        csvText(record.survey_date),
        csvText(record.port),
        csvText(record.status),
        record.bl_cargo_mt,
        result(record, 'cargo_mt') != null && Number.isFinite(cargo) ? cargo : '',
        record.bl_cargo_mt != null && result(record, 'cargo_mt') != null && Number.isFinite(cargo) && Number.isFinite(bl) ? cargo - bl : '',
        record.shore_scale_cargo_mt,
      ];
    });
    const csv = [headers, ...rows].map(row => row.map(window.VesselAdminUtils.csvCell).join(',')).join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.download = 'vessel-draft-surveys.csv';
    link.click();
    URL.revokeObjectURL(url);
  }

  function updateApproveButton(record) {
    const button = document.getElementById('approveAuditButton');
    const approved = Boolean(record && record.status === 'approved');
    if (button) {
      button.disabled = !record || approved || !record.calculation_results;
      const label = button.querySelector('[data-approve-label]');
      if (label) label.textContent = approved ? 'Audit Approved' : (!record || record.calculation_results ? 'Approve Audit' : 'Calculation Required');
    }
    ['editSurveyButton', 'deleteSurveyButton', 'printReportButton'].forEach(function (id) {
      const action = document.getElementById(id);
      if (action) action.disabled = !record;
    });
  }

  async function recalculateSelectedSurvey() {
    if (!selectedRecord || selectedRecord.status === 'approved') return;
    const values = readings(selectedRecord);
    if (['FP','FS','MP','MS','AP','AS'].some(key => values[key] == null)) { AdminUI.notify('All six verified station readings are required before recalculation.'); return; }
    const inputs = result(selectedRecord, 'calculation_inputs') || (selectedRecord.payload && selectedRecord.payload.last_calculation_inputs) || {};
    await AdminUI.form('Recalculate from recorded stations', [
      {name:'density',label:'Measured water density (t/m³)',type:'number',value:inputs.density},
      {name:'deductables',label:'Total deductables (MT)',type:'number',value:Array.isArray(inputs.deductables) ? inputs.deductables.reduce((a,b)=>a+Number(b),0) : ''},
    ], async data => {
      await window.VesselSurveyAuth.request('/api/v1/surveys/' + encodeURIComponent(selectedRecord.id) + '/calculate', {method:'POST',body:JSON.stringify({readings:values,density:data.density,deductables:[data.deductables]})});
      await loadData(); AdminUI.notify('Server calculation updated from the recorded station readings.');
    });
  }

  async function approveSelectedSurvey() {
    if (!selectedRecord || selectedRecord.status === 'approved') return;
    const button = document.getElementById('approveAuditButton');
    if (button) { button.disabled = true; AdminUI.setBusy(button, true); }
    try {
      const response = await window.VesselSurveyAuth.request('/api/v1/surveys/' + encodeURIComponent(selectedRecord.id) + '/approve', { method: 'POST' });
      selectedRecord = response.survey;
      const selectedIndex = recordsCache.findIndex(function (record) { return String(record.id) === String(selectedRecord.id); });
      if (selectedIndex >= 0) recordsCache[selectedIndex] = selectedRecord;
      updateApproveButton(selectedRecord);
      renderSurveyList(recordsCache);
      const status = document.querySelector('.signed-banner span');
      if (status) status.textContent = 'Survey approved and signed off • ' + selectedRecord.id;
      await loadData();
    } catch (error) {
      if (button) button.disabled = false;
      AdminUI.notify(error.message || 'The survey could not be approved.');
    } finally { AdminUI.setBusy(button, false); updateApproveButton(selectedRecord); }
  }

  let hasLoadedData = false;
  let loadPromise = null;
  function loadData() {
    if (loadPromise) return loadPromise;
    const auth = window.VesselSurveyAuth;
    if (!auth || !auth.token()) return Promise.resolve(false);
    loadPromise = (async function () {
      try {
        const surveysRequest = document.getElementById('surveysList')
          ? auth.requestAll('/api/v1/surveys')
          : auth.request('/api/v1/surveys?per_page=100');
        const responses = await Promise.all([
          auth.request('/api/v1/admin/summary'),
          surveysRequest,
        ]);
        const records = responses[1].data || [];
        recordsCache = records;
        renderDashboard(responses[0], records);
        renderSurveyList(records);
        if (typeof window.applySurveyFilters === 'function') window.applySurveyFilters();
        hasLoadedData = true;
        auth.clearNotice('surveyDataNotice');
        return true;
      } catch (error) {
        if (error instanceof TypeError) auth.setConnectionStatus('Connection unavailable', 'offline');
        const message = hasLoadedData
          ? 'Dashboard data could not be refreshed. The previously loaded data is still shown.'
          : 'Dashboard data could not be loaded. Check the server connection and refresh the page.';
        auth.showNotice('surveyDataNotice', message);
        console.error('Could not load dashboard survey data.', error);
        return false;
      }
    }());
    loadPromise = loadPromise.finally(function () { loadPromise = null; });
    return loadPromise;
  }

  async function editSelectedFinancials() {
    if (!selectedRecord) return;
    await AdminUI.form('Edit reconciliation quantities (MT)', [
      {name: 'bl_cargo_mt', label: 'B/L cargo (MT)', type: 'number', value: selectedRecord.bl_cargo_mt},
      {name: 'shore_scale_cargo_mt', label: 'Shore scale cargo (MT)', type: 'number', value: selectedRecord.shore_scale_cargo_mt},
    ], async values => {
      try {
        await window.VesselSurveyAuth.request('/api/v1/surveys/' + encodeURIComponent(selectedRecord.id), {method: 'PUT', body: JSON.stringify(values)});
      } catch (error) {
        if (error.errors) error.message = Object.entries(error.errors).map(([field, messages]) => field + ': ' + messages.join(', ')).join('\n');
        throw error;
      }
      await loadData(); AdminUI.notify('Reconciliation quantities saved.');
    });
  }

  async function deleteSelectedSurvey() {
    if (!selectedRecord) return;
    if (!await AdminUI.confirm('Delete survey ' + selectedRecord.id + '?')) return;
    const button = document.getElementById('deleteSurveyButton');
    if (button) { button.disabled = true; AdminUI.setBusy(button, true); }
    try {
      await window.VesselSurveyAuth.request('/api/v1/surveys/' + encodeURIComponent(selectedRecord.id), {
        method: 'DELETE',
      });
      selectedRecord = null;
      await loadData();
        AdminUI.notify('Deletion completed. An audit record was retained on the server.');
    } catch (error) {
      AdminUI.notify(error.message || 'Could not delete survey.');
    } finally { AdminUI.setBusy(button, false); updateApproveButton(selectedRecord); }
  }

  let pollTimer = null;
  window.addEventListener('vessel-admin-ready', function () {
    loadData();
    if (!document.getElementById('surveysList') && !pollTimer) {
      pollTimer = window.setInterval(loadData, 15000);
    }
  });
  window.addEventListener('vessel-admin-refresh', function (event) {
    if (event.detail && typeof event.detail.waitUntil === 'function') {
      event.detail.waitUntil(loadData());
    } else {
      loadData();
    }
  });
  document.addEventListener('DOMContentLoaded', function () {
    const gallery = document.getElementById('evidenceGallery');
    if (gallery) gallery.addEventListener('error', function (event) {
      if (!['IMG','VIDEO'].includes(event.target.tagName)) return;
      const card = event.target.closest('.evidence-card');
      if (card && !card.querySelector('.media-error')) {
        const notice = document.createElement('p'); notice.className = 'media-error'; notice.setAttribute('role', 'status');
        notice.textContent = 'Evidence unavailable or unreadable. Check the server connection and original media.'; card.append(notice);
      }
    }, true);
    const button = document.getElementById('approveAuditButton');
    if (button) {
      button.addEventListener('click', approveSelectedSurvey);
      const recalculate = document.createElement('button'); recalculate.type = 'button'; recalculate.className = 'btn-secondary'; recalculate.textContent = 'Recalculate'; recalculate.id = 'recalculateSurveyButton'; recalculate.addEventListener('click', recalculateSelectedSurvey); button.before(recalculate);
    }
    const editBtn = document.getElementById('editSurveyButton');
    if (editBtn) editBtn.addEventListener('click', editSelectedFinancials);
    const deleteBtn = document.getElementById('deleteSurveyButton');
    if (deleteBtn) deleteBtn.addEventListener('click', deleteSelectedSurvey);
    const exportButton = document.getElementById('exportCsvButton');
    if (exportButton) exportButton.addEventListener('click', exportCsv);
    const printButton = document.getElementById('printReportButton');
    if (printButton) printButton.addEventListener('click', printSelectedSurvey);
  });
}());
