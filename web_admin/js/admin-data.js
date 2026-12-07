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
    return diff ? Math.abs(diff.pct) > 0.5 : record.status === 'rejected';
  }

  function renderDashboard(summary, records) {
    const cards = document.querySelectorAll('.kpi-number');
    if (cards[0]) cards[0].textContent = number(summary.vessels, 0);
    if (cards[1]) cards[1].textContent = number(summary.active_surveyors, 0);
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
      return;
    }
    records.forEach(function (record, index) {
      const item = document.createElement('div');
      item.className = 'survey-item' + (index === 0 ? ' active' : '');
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
      if (index === 0 && typeof window.selectSurvey === 'function') inspect(record, item);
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
      const path = String(observation.image_path || '');
      const isUrl = /^https?:\/\//i.test(path) || path.indexOf('/storage/') === 0;
      const media = isUrl
        ? '<a href="' + escapeHtml(path) + '" target="_blank" rel="noopener"><img src="' + escapeHtml(path) + '" alt="' + escapeHtml(observation.station) + ' draft evidence"></a>'
        : '<div class="evidence-placeholder">OCR only</div>';
      return '<article class="evidence-card">' + media + '<div class="evidence-card-body"><strong>' + escapeHtml(observation.station) + '</strong><br>Reading: ' + escapeHtml(number(observation.suggested_reading_m, 3)) + ' m<br>Confidence: ' + escapeHtml(number(observation.confidence, 1)) + '%</div></article>';
    }).join('');
  }

  function exportCsv() {
    const headers = ['Survey ID', 'Vessel', 'IMO', 'Date', 'Port', 'Status', 'B/L Cargo MT', 'Draft Survey Cargo MT', 'Short/Excess MT', 'Shore Scale MT'];
    const rows = recordsCache.map(function (record) {
      const cargo = Number(result(record, 'cargo_mt'));
      const bl = Number(record.bl_cargo_mt);
      return [record.id, record.vessel && record.vessel.name, record.vessel && record.vessel.imo_number, record.survey_date, record.port, record.status, record.bl_cargo_mt, Number.isFinite(cargo) ? cargo : '', Number.isFinite(cargo) && bl > 0 ? cargo - bl : '', record.shore_scale_cargo_mt];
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
    if (!button) return;
    const approved = record && record.status === 'approved';
    button.disabled = approved;
    button.textContent = approved ? 'Audit Approved' : 'Approve Audit';
  }

  async function approveSelectedSurvey() {
    if (!selectedRecord || selectedRecord.status === 'approved') return;
    const button = document.getElementById('approveAuditButton');
    if (button) button.disabled = true;
    try {
      const response = await window.VesselSurveyAuth.request('/api/v1/surveys/' + encodeURIComponent(selectedRecord.id) + '/approve', { method: 'POST' });
      selectedRecord = response.survey;
      updateApproveButton(selectedRecord);
      const status = document.querySelector('.signed-banner span');
      if (status) status.textContent = 'Survey approved and signed off • ' + selectedRecord.id;
    } catch (error) {
      if (button) button.disabled = false;
      window.alert(error.message || 'The survey could not be approved.');
    }
  }

  async function loadData() {
    const auth = window.VesselSurveyAuth;
    if (!auth || !auth.token()) return;
    try {
      const responses = await Promise.all([
        auth.request('/api/v1/admin/summary'),
        auth.request('/api/v1/surveys?per_page=100'),
      ]);
      const records = responses[1].data || [];
      recordsCache = records;
      renderDashboard(responses[0], records);
      renderSurveyList(records);
      if (typeof window.applySurveyFilters === 'function') window.applySurveyFilters();
    } catch (_) {
    }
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
    if (!pollTimer) {
      pollTimer = window.setInterval(loadData, 15000);
    }
  });
  window.addEventListener('vessel-admin-refresh', loadData);
  document.addEventListener('DOMContentLoaded', function () {
    const button = document.getElementById('approveAuditButton');
    if (button) button.addEventListener('click', approveSelectedSurvey);
    const editBtn = document.getElementById('editSurveyButton');
    if (editBtn) editBtn.addEventListener('click', editSelectedFinancials);
    const deleteBtn = document.getElementById('deleteSurveyButton');
    if (deleteBtn) deleteBtn.addEventListener('click', deleteSelectedSurvey);
    const exportButton = document.getElementById('exportCsvButton');
    if (exportButton) exportButton.addEventListener('click', exportCsv);
  });
}());
