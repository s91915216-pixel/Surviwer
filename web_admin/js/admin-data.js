(function () {
  const stationLabels = { FP: 'FP', FS: 'FS', MP: 'MP', MS: 'MS', AP: 'AP', AS: 'AS' };
  let selectedRecord = null;
  let recordsCache = [];

  function escapeHtml(value) {
    return String(value == null ? '' : value).replace(/[&<>"']/g, function (char) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[char];
    });
  }

  function number(value, digits) {
    if (value == null || value === '') return '—';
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
    if (!Number.isFinite(draft) || !Number.isFinite(shore) || draft <= 0 || shore <= 0) return null;
    return { mt: shore - draft, pct: ((shore - draft) / draft) * 100 };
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
      body.innerHTML = '<tr><td colspan="8" class="empty-state">No surveys have been synced yet.</td></tr>';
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
      const shortExcess = Number.isFinite(Number(cargo)) && Number(record.bl_cargo_mt) > 0
        ? Number(cargo) - Number(record.bl_cargo_mt)
        : null;
      const shortExcessText = shortExcess === null
        ? 'Not Entered'
        : (shortExcess < 0 ? number(Math.abs(shortExcess), 3) + ' MT Short' : number(shortExcess, 3) + ' MT Excess');
      const diffText = diff ? number(diff.mt, 0) + ' MT (' + (diff.pct > 0 ? '+' : '') + number(diff.pct, 2) + '%)' : '—';
      const blText = Number(record.bl_cargo_mt) > 0 ? number(record.bl_cargo_mt, 3) + ' MT' : 'Not Entered';
      const shoreText = Number(record.shore_scale_cargo_mt) > 0 ? number(record.shore_scale_cargo_mt, 3) + ' MT' : 'Not Entered';
      return '<tr data-status="' + (flagged ? 'flagged' : 'verified') + '" align="center">'
        + '<td><a href="surveys.html?survey=' + encodeURIComponent(record.id) + '" class="survey-id-tag">' + escapeHtml(record.id) + '</a></td>'
        + '<td><span class="vessel-name">' + escapeHtml(record.vessel && record.vessel.name) + '</span><span class="vessel-imo">IMO: ' + escapeHtml(record.vessel && record.vessel.imo_number) + '</span></td>'
        + '<td><div class="draft-val">' + number(calculation, 3) + ' m</div><div class="disp-sub">' + number(displacement, 3) + ' MT</div></td>'
        + '<td><div class="draft-val">B/L: ' + escapeHtml(blText) + '</div><div class="disp-sub">Survey: ' + number(cargo, 3) + ' MT</div></td>'
        + '<td><div class="draft-val">' + escapeHtml(shortExcessText) + '</div><div class="disp-sub">Target − B/L</div></td>'
        + '<td><div class="draft-val">' + escapeHtml(diffText) + '</div><div class="disp-sub">Shore: ' + escapeHtml(shoreText) + '</div></td>'
        + '<td><span class="badge ' + statusClass + '">' + escapeHtml(status) + '</span></td>'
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
        draftReadings.FP || '', draftReadings.FS || '', draftReadings.MP || '', draftReadings.MS || '', draftReadings.AP || '', draftReadings.AS || '',
        number(calculation.quarter_mean_draft_m, 3) + ' m',
        number(calculation.real_trim_m, 3) + ' m',
        number(calculation.final_displacement_mt, 3) + ' MT',
        number(calculation.cargo_mt, 3) + ' MT',
        Number(record.bl_cargo_mt || 0), Number(calculation.cargo_mt || 0), Number(record.shore_scale_cargo_mt || 0),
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
      const imagePath = String(observation.image_path || '');
      const videoPath = String(observation.video_path || '');
      const mediaLink = function (path) { return /^https?:\/\//i.test(path) || path.indexOf('/storage/') === 0; };
      let media = '';
      if (mediaLink(imagePath)) {
        media += '<a href="' + escapeHtml(imagePath) + '" target="_blank" rel="noopener"><img src="' + escapeHtml(imagePath) + '" alt="' + escapeHtml(observation.station) + ' draft photo"></a>';
      }
      if (mediaLink(videoPath)) {
        media += '<a href="' + escapeHtml(videoPath) + '" target="_blank" rel="noopener"><video controls preload="metadata" src="' + escapeHtml(videoPath) + '" aria-label="' + escapeHtml(observation.station) + ' draft video"></video></a>';
      }
      if (!media) media = '<div class="evidence-placeholder">OCR only</div>';
      const evidenceLabel = videoPath ? (imagePath ? 'Photo + video evidence' : 'Video evidence') : (imagePath ? 'Photo evidence' : 'OCR only');
      return '<article class="evidence-card">' + media + '<div class="evidence-card-body"><strong>' + escapeHtml(observation.station) + '</strong><br>Reading: ' + escapeHtml(number(observation.suggested_reading_m, 3)) + ' m<br>Confidence: ' + escapeHtml(number(observation.confidence, 1)) + '%<br>' + escapeHtml(evidenceLabel) + '</div></article>';
    }).join('');
  }

  function printSelectedSurvey() {
    if (!selectedRecord) {
      window.alert('Select a survey before generating the report.');
      return;
    }
    const record = selectedRecord;
    const calc = record.calculation_results || {};
    const draftReadings = readings(record);
    const row = function (label, value) {
      return '<tr><th>' + escapeHtml(label) + '</th><td>' + escapeHtml(value == null || value === '' ? '—' : value) + '</td></tr>';
    };
    const readingRows = ['FP', 'FS', 'MP', 'MS', 'AP', 'AS'].map(function (station) {
      return '<tr><td>' + station + '</td><td>' + escapeHtml(number(draftReadings[station], 3)) + ' m</td><td>' + (draftReadings[station] == null ? 'Auto-derived' : 'Verified') + '</td></tr>';
    }).join('');
    const evidenceRows = (record.observations || []).map(function (observation) {
      const image = observation.image_path ? '<img src="' + escapeHtml(observation.image_path) + '" alt="' + escapeHtml(observation.station) + '">' : '';
      const video = observation.video_path ? '<video controls preload="metadata" src="' + escapeHtml(observation.video_path) + '"></video>' : '';
      return '<article><h4>' + escapeHtml(observation.station) + '</h4>' + image + video + '<p>Suggested reading: ' + escapeHtml(number(observation.suggested_reading_m, 3)) + ' m · Confidence: ' + escapeHtml(number(observation.confidence, 1)) + '%</p></article>';
    }).join('');
    const reportWindow = window.open('', '_blank');
    if (!reportWindow) {
      window.alert('Please allow pop-ups to generate the report.');
      return;
    }
    reportWindow.document.write('<!doctype html><html><head><title>Draft Survey Report - ' + escapeHtml(record.id) + '</title><style>' +
      '@page{size:A4;margin:16mm}body{font-family:Arial,sans-serif;color:#102A43;font-size:11px;line-height:1.45}h1{font-size:22px;margin:0;color:#0F2747}h2{font-size:14px;border-bottom:2px solid #1D78C8;padding-bottom:5px;margin:22px 0 8px;text-transform:uppercase;letter-spacing:.05em}h3{margin:0 0 4px}p{margin:4px 0}.brand{display:flex;justify-content:space-between;align-items:flex-start;border-bottom:4px solid #0F2747;padding-bottom:12px}.brand-name{font-size:11px;letter-spacing:.16em;font-weight:bold;color:#1D78C8}.status{padding:5px 9px;border-radius:12px;background:#DCFCE7;color:#166534;font-weight:bold}.meta,.data{width:100%;border-collapse:collapse}.meta th,.meta td,.data th,.data td{border:1px solid #D9E2EC;padding:7px;text-align:left}.meta th{width:26%;background:#F0F4F8;color:#486581}.data th{background:#0F2747;color:white}.summary{display:grid;grid-template-columns:repeat(3,1fr);gap:8px}.tile{border:1px solid #D9E2EC;border-radius:6px;padding:9px;background:#F8FAFC}.tile strong{display:block;font-size:14px;color:#0F2747}.evidence{display:grid;grid-template-columns:repeat(2,1fr);gap:10px}.evidence article{border:1px solid #D9E2EC;padding:8px;border-radius:6px;break-inside:avoid}.evidence img,.evidence video{display:block;width:100%;height:115px;object-fit:cover;background:#0F2747;margin-top:5px}.sign{margin-top:34px;display:grid;grid-template-columns:1fr 1fr;gap:36px}.line{border-top:1px solid #486581;padding-top:5px;margin-top:28px}.muted{color:#627D98}@media print{button{display:none}}</style></head><body>' +
      '<div class="brand"><div><div class="brand-name">CODEALYTIX · VESSEL DRAFT SURVEY</div><h1>Draft Survey Report</h1><p class="muted">Calculation-controlled field record and evidence pack</p></div><span class="status">' + escapeHtml(record.status || 'Draft') + '</span></div>' +
      '<h2>Survey particulars</h2><table class="meta">' + row('Survey ID', record.id) + row('Vessel', record.vessel && record.vessel.name) + row('IMO', record.vessel && record.vessel.imo_number) + row('Survey date', record.survey_date) + row('Port', record.port) + row('Survey type', record.survey_type) + '</table>' +
      '<h2>Verified draft readings</h2><table class="data"><thead><tr><th>Station</th><th>Reading</th><th>Source</th></tr></thead><tbody>' + readingRows + '</tbody></table>' +
      '<h2>Hydrostatic calculation</h2><div class="summary"><div class="tile">Quarter mean draft<strong>' + escapeHtml(number(calc.quarter_mean_draft_m, 3)) + ' m</strong></div><div class="tile">Final displacement<strong>' + escapeHtml(number(calc.final_displacement_mt, 3)) + ' MT</strong></div><div class="tile">Draft survey cargo<strong>' + escapeHtml(number(calc.cargo_mt, 3)) + ' MT</strong></div></div><table class="meta">' + row('Mean forward', number(calc.mean_forward_m, 3) + ' m') + row('Mean midship', number(calc.mean_mid_m, 3) + ' m') + row('Mean aft', number(calc.mean_aft_m, 3) + ' m') + row('Real trim', number(calc.real_trim_m, 3) + ' m') + row('Hull deflection', calc.hog_sag) + row('Density correction', number(calc.density_correction_mt, 3) + ' MT') + row('Calculation version', calc.calculation_version) + '</table>' +
      '<h2>Cargo reconciliation</h2><table class="data"><thead><tr><th>Figure</th><th>Quantity</th></tr></thead><tbody>' + row('B/L cargo', number(record.bl_cargo_mt, 3) + ' MT') + row('Draft survey cargo', number(calc.cargo_mt, 3) + ' MT') + row('Short/Excess (Target - B/L)', Number.isFinite(Number(calc.cargo_mt)) && Number.isFinite(Number(record.bl_cargo_mt)) ? number(Number(calc.cargo_mt) - Number(record.bl_cargo_mt), 3) + ' MT' : 'Not entered') + row('Shore scale cargo', number(record.shore_scale_cargo_mt, 3) + ' MT') + '</tbody></table>' +
      '<h2>Captured evidence</h2><p class="muted">Each station retains its original OCR suggestion and verified reading. Photos and short videos are shown below when synced.</p><div class="evidence">' + (evidenceRows || '<p>No media evidence was synced for this survey.</p>') + '</div>' +
      '<div class="sign"><div class="line">Surveyor verification</div><div class="line">Administrator review</div></div><p class="muted">Generated from the signed survey record. This report is intended for operational review and retains the calculation version used.</p>' +
      '</body></html>');
    reportWindow.document.close();
    reportWindow.focus();
    reportWindow.print();
  }

  function exportCsv() {
    const headers = ['Survey ID', 'Vessel', 'IMO', 'Date', 'Port', 'Status', 'B/L Cargo MT', 'Draft Survey Cargo MT', 'Short/Excess MT', 'Shore Scale MT'];
    const csvText = function (value) {
      const text = String(value == null ? '' : value);
      return /^[\s]*[=+\-@]/.test(text) ? "'" + text : text;
    };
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
        Number.isFinite(cargo) ? cargo : '',
        Number.isFinite(cargo) && bl > 0 ? cargo - bl : '',
        record.shore_scale_cargo_mt,
      ];
    });
    const csv = [headers, ...rows].map(row => row.map(value => '"' + String(value == null ? '' : value).replace(/"/g, '""') + '"').join(',')).join('\n');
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
      button.disabled = !record || approved;
      const label = button.querySelector('[data-approve-label]');
      if (label) label.textContent = approved ? 'Audit Approved' : 'Approve Audit';
    }
    ['editSurveyButton', 'deleteSurveyButton', 'printReportButton'].forEach(function (id) {
      const action = document.getElementById(id);
      if (action) action.disabled = !record;
    });
  }

  async function approveSelectedSurvey() {
    if (!selectedRecord || selectedRecord.status === 'approved') return;
    const button = document.getElementById('approveAuditButton');
    if (button) button.disabled = true;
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
      window.alert(error.message || 'The survey could not be approved.');
    }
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
    const blInput = window.prompt('Enter Cargo Uplift as per B/L (MT):', selectedRecord.bl_cargo_mt ?? '');
    if (blInput === null) return;
    const shoreInput = window.prompt('Enter Cargo Figure as per Shore Scale (MT):', selectedRecord.shore_scale_cargo_mt ?? '');
    if (shoreInput === null) return;
    try {
      await window.VesselSurveyAuth.request('/api/v1/surveys/' + encodeURIComponent(selectedRecord.id), {
        method: 'PUT',
        body: JSON.stringify({
          bl_cargo_mt: blInput.trim() === '' ? null : Number(blInput),
          shore_scale_cargo_mt: shoreInput.trim() === '' ? null : Number(shoreInput),
        }),
      });
      await loadData();
    } catch (error) {
      window.alert(error.message || 'Could not update survey figures.');
    }
  }

  async function deleteSelectedSurvey() {
    if (!selectedRecord) return;
    if (!window.confirm('Delete survey ' + selectedRecord.id + '?')) return;
    try {
      await window.VesselSurveyAuth.request('/api/v1/surveys/' + encodeURIComponent(selectedRecord.id), {
        method: 'DELETE',
      });
      selectedRecord = null;
      await loadData();
    } catch (error) {
      window.alert(error.message || 'Could not delete survey.');
    }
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
    const button = document.getElementById('approveAuditButton');
    if (button) button.addEventListener('click', approveSelectedSurvey);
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
