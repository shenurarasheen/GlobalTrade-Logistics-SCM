const API_BASE = '/global-trade/api/vendor';

const ENDPOINTS = {
    orders:          () => `${API_BASE}/orders`,
    acknowledge:     (id) => `${API_BASE}/orders/${id}/acknowledge`,
    uploadInvoice:   () => `${API_BASE}/invoices/upload`,
    markReady:       (id) => `${API_BASE}/orders/${id}/ready`,
    evaluations:     () => `${API_BASE}/evaluations`,
    allVendors:      () => `${API_BASE}/all`
};

let shipments = [
    {
        id: 101, trackingNo: 'TRK-2026-8801', originCountry: 'CN', destinationCountry: 'LK',
        estimateDelivery: '2026-09-15T00:00:00Z', lastUpdated: '2026-08-27T10:30:00Z',
        shipmentStatus: { id: 1, name: 'CREATED' },
        vendor: { id: 1, companyName: 'Apex Components Ltd', countryCode: 'CN', ratingScore: 4.85, contactEmail: 'vendor@apex.com' }
    },
    {
        id: 104, trackingNo: 'TRK-2026-8804', originCountry: 'IN', destinationCountry: 'DE',
        estimateDelivery: '2026-09-05T00:00:00Z', lastUpdated: '2026-08-26T14:10:00Z',
        shipmentStatus: { id: 2, name: 'ACKNOWLEDGED' },
        vendor: { id: 1, companyName: 'Apex Components Ltd', countryCode: 'CN', ratingScore: 4.85, contactEmail: 'vendor@apex.com' }
    },
    {
        id: 107, trackingNo: 'TRK-2026-8807', originCountry: 'MY', destinationCountry: 'JP',
        estimateDelivery: '2026-08-30T00:00:00Z', lastUpdated: '2026-08-25T09:00:00Z',
        shipmentStatus: { id: 3, name: 'DISPATCHED' },
        vendor: { id: 2, companyName: 'Meridian Shipping Co.', countryCode: 'SG', ratingScore: 4.42, contactEmail: 'vendor@meridian.com' }
    },
    {
        id: 110, trackingNo: 'TRK-2026-8810', originCountry: 'AE', destinationCountry: 'LK',
        estimateDelivery: '2026-08-18T00:00:00Z', lastUpdated: '2026-08-24T20:10:00Z',
        shipmentStatus: { id: 6, name: 'CUSTOMS_HOLD' },
        vendor: { id: 2, companyName: 'Meridian Shipping Co.', countryCode: 'SG', ratingScore: 4.42, contactEmail: 'vendor@meridian.com' }
    },
    {
        id: 113, trackingNo: 'TRK-2026-8813', originCountry: 'CN', destinationCountry: 'GB',
        estimateDelivery: '2026-08-14T00:00:00Z', lastUpdated: '2026-08-14T09:15:00Z',
        shipmentStatus: { id: 7, name: 'DELIVERED' },
        vendor: { id: 1, companyName: 'Apex Components Ltd', countryCode: 'CN', ratingScore: 4.85, contactEmail: 'vendor@apex.com' }
    }
];

let evaluations = [
    { id: 12, vendorId: 1, companyName: 'Apex Components Ltd', onTimeDeliveryRate: 96.50, qualityComplianceScore: 98.00, evaluatedAt: '2026-08-01T08:00:00Z' },
    { id: 9,  vendorId: 1, companyName: 'Apex Components Ltd', onTimeDeliveryRate: 93.10, qualityComplianceScore: 95.40, evaluatedAt: '2026-05-01T08:00:00Z' },
    { id: 14, vendorId: 2, companyName: 'Meridian Shipping Co.', onTimeDeliveryRate: 88.20, qualityComplianceScore: 91.00, evaluatedAt: '2026-07-15T08:00:00Z' }
];

let vendors = [
    { vendorId: 1, companyName: 'Apex Components Ltd', countryCode: 'CN' },
    { vendorId: 2, companyName: 'Meridian Shipping Co.', countryCode: 'SG' }
];

let activeTab = 'orders';
let activeStatusFilter = 'ALL';
let activeSearch = '';
let selectedVendorId = '';

const statusStyles = {
    CREATED:          { label: 'Created',          badge: 'bg-gray-500/10 text-gray-300 border-gray-500/20' },
    ACKNOWLEDGED:     { label: 'Acknowledged',      badge: 'bg-sky-500/10 text-sky-400 border-sky-500/20' },
    DISPATCHED:       { label: 'Dispatched',        badge: 'bg-cyan-500/10 text-cyan-400 border-cyan-500/20' },
    IN_TRANSIT:       { label: 'In Transit',        badge: 'bg-[#7c5cff]/10 text-[#9b8bff] border-[#7c5cff]/20' },
    PORT_OF_ENTRY:    { label: 'Port of Entry',      badge: 'bg-cyan-500/10 text-cyan-400 border-cyan-500/20' },
    CUSTOMS_CLEARED:  { label: 'Customs Cleared',    badge: 'bg-teal-500/10 text-teal-400 border-teal-500/20' },
    CUSTOMS_HOLD:     { label: 'Customs Hold',       badge: 'bg-orange-500/10 text-orange-400 border-orange-500/20' },
    DELIVERED:        { label: 'Delivered',          badge: 'bg-emerald-500/10 text-emerald-400 border-emerald-500/20' },
    DELAYED:          { label: 'Delayed',            badge: 'bg-red-500/10 text-red-400 border-red-500/20' },
    CANCELLED:        { label: 'Cancelled',          badge: 'bg-slate-500/10 text-slate-400 border-slate-500/20' }
};

function pad(n) { return String(n).padStart(2, '0'); }

function showToast(message, type) {
    const toast = document.getElementById('toast');
    const styles = {
        success: 'border-emerald-500/30 text-emerald-300 bg-[#171a21]',
        error:   'border-red-500/30 text-red-300 bg-[#171a21]',
        warning: 'border-amber-500/30 text-amber-300 bg-[#171a21]'
    };
    toast.className = 'fixed bottom-6 right-6 z-[60] max-w-sm border text-sm rounded-lg px-4 py-3 shadow-xl transition-all ' + (styles[type] || styles.success);
    toast.textContent = message;
    toast.classList.remove('hidden');
    clearTimeout(showToast._t);
    showToast._t = setTimeout(() => toast.classList.add('hidden'), 3500);
}

async function handleApiResponse(res, successMessage) {
    if (res.status === 200 || res.status === 201) {
        showToast(successMessage, 'success');
        return true;
    }
    let payload = null;
    try { payload = await res.json(); } catch (e) { /* no body */ }
    if (res.status === 403) {
        showToast('Access Denied: Principal does not match vendor.', 'error');
    } else if (res.status === 400) {
        showToast((payload && payload.message) || 'Order is not in the expected state.', 'warning');
    } else if (res.status >= 500) {
        showToast('Server error. Please try again shortly.', 'error');
    } else {
        showToast('Request failed (' + res.status + ').', 'error');
    }
    return false;
}

function setButtonLoading(btn, isLoading, loadingText) {
    if (!btn) return;
    if (isLoading) {
        btn.dataset.originalHtml = btn.innerHTML;
        btn.disabled = true;
        btn.innerHTML = `<span class="spinner"></span><span>${loadingText || 'Working...'}</span>`;
    } else {
        btn.disabled = false;
        if (btn.dataset.originalHtml) btn.innerHTML = btn.dataset.originalHtml;
    }
}


// API calls
async function fetchOrders() {
    try {
        const res = await fetch(ENDPOINTS.orders(), { method: 'GET', headers: { Accept: 'application/json' } });
        if (!res.ok) throw new Error('Failed to fetch orders');
        shipments = await res.json();
    } catch (err) {
        console.warn('fetchOrders: using local data (', err.message, ')');
    } finally {
        renderKpis();
        renderOrdersTable();
    }
}

async function fetchEvaluations() {
    try {
        const res = await fetch(ENDPOINTS.evaluations(), { method: 'GET', headers: { Accept: 'application/json' } });
        if (!res.ok) throw new Error('Failed to fetch evaluations');
        evaluations = await res.json();
    } catch (err) {
        console.warn('fetchEvaluations: using local data (', err.message, ')');
    } finally {
        renderKpis();
        renderEvaluationsTable();
    }
}

async function fetchAllVendors() {
    try {
        const res = await fetch(ENDPOINTS.allVendors(), { method: 'GET', headers: { Accept: 'application/json' } });
        if (!res.ok) throw new Error('Failed to fetch vendors');
        vendors = await res.json();
    } catch (err) {
        console.warn('fetchAllVendors: using local data (', err.message, ')');
    } finally {
        populateVendorSwitcher();
    }
}

async function acknowledgeOrder(id, btn) {
    setButtonLoading(btn, true, 'Acknowledging...');
    try {
        const res = await fetch(ENDPOINTS.acknowledge(id), { method: 'POST', headers: { Accept: 'application/json' } });
        const ok = await handleApiResponse(res, 'Order acknowledged successfully.');
        if (ok) {
            const updated = await res.json();
            const s = shipments.find(x => x.id === Number(id));
            if (s) s.shipmentStatus = updated.shipmentStatus;
        }
    } catch (err) {
        console.warn('acknowledgeOrder: applying local update (', err.message, ')');
        const s = shipments.find(x => x.id === Number(id));
        if (s) s.shipmentStatus = { id: 2, name: 'ACKNOWLEDGED' };
        showToast('Order acknowledged successfully (offline mode).', 'success');
    } finally {
        setButtonLoading(btn, false);
        renderKpis();
        renderOrdersTable();
    }
}

async function uploadInvoice(payload, btn) {
    setButtonLoading(btn, true, 'Uploading...');
    try {
        const res = await fetch(ENDPOINTS.uploadInvoice(), {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
            body: JSON.stringify(payload)
        });
        await handleApiResponse(res, 'Invoice uploaded successfully.');
    } catch (err) {
        console.warn('uploadInvoice: simulating success (', err.message, ')');
        showToast('Invoice uploaded (offline mode).', 'success');
    } finally {
        setButtonLoading(btn, false);
        closeModal('invoiceModal');
    }
}

async function markReadyForPickup(id, notes, btn) {
    setButtonLoading(btn, true, 'Confirming...');
    try {
        const res = await fetch(ENDPOINTS.markReady(id), {
            method: 'PUT',
            headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
            body: JSON.stringify({ shipmentId: Number(id), notes })
        });
        const ok = await handleApiResponse(res, 'Shipment marked ready for pickup.');
        if (ok) {
            const updated = await res.json();
            const s = shipments.find(x => x.id === Number(id));
            if (s) s.shipmentStatus = updated.shipmentStatus;
        }
    } catch (err) {
        console.warn('markReadyForPickup: applying local update (', err.message, ')');
        const s = shipments.find(x => x.id === Number(id));
        if (s) s.shipmentStatus = { id: 3, name: 'DISPATCHED' };
        showToast('Shipment marked ready for pickup (offline mode).', 'success');
    } finally {
        setButtonLoading(btn, false);
        closeModal('dispatchModal');
        renderKpis();
        renderOrdersTable();
    }
}


// KPI rendering
function renderStars(score) {
    const full = Math.floor(score);
    const hasHalf = score - full >= 0.5;
    let html = '';
    for (let i = 0; i < 5; i++) {
        if (i < full) {
            html += starSvg('text-amber-400', 1);
        } else if (i === full && hasHalf) {
            html += starSvg('text-amber-400', 0.5);
        } else {
            html += starSvg('text-gray-700', 0);
        }
    }
    return html;
}

function starSvg(colorClass, fillLevel) {
    const fillId = 'starGrad';
    if (fillLevel === 0.5) {
        return `<svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4 ${colorClass}" viewBox="0 0 24 24">
      <defs><linearGradient id="halfstar"><stop offset="50%" stop-color="currentColor"/><stop offset="50%" stop-color="transparent"/></linearGradient></defs>
      <path fill="url(#halfstar)" stroke="currentColor" stroke-width="1.2" d="M12 2l3.09 6.26L22 9.27l-5 4.87L18.18 21 12 17.77 5.82 21 7 14.14 2 9.27l6.91-1.01L12 2z"/>
    </svg>`;
    }
    return `<svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4 ${colorClass}" viewBox="0 0 24 24" fill="${fillLevel ? 'currentColor' : 'none'}" stroke="currentColor" stroke-width="1.2">
    <path d="M12 2l3.09 6.26L22 9.27l-5 4.87L18.18 21 12 17.77 5.82 21 7 14.14 2 9.27l6.91-1.01L12 2z"/>
  </svg>`;
}

function getLatestEvaluation() {
    const pool = selectedVendorId ? evaluations.filter(e => String(e.vendorId) === String(selectedVendorId)) : evaluations;
    if (pool.length === 0) return null;
    return [...pool].sort((a, b) => new Date(b.evaluatedAt) - new Date(a.evaluatedAt))[0];
}

function getVendorRating() {
    const pool = selectedVendorId ? shipments.filter(s => String(s.vendor.id) === String(selectedVendorId)) : shipments;
    if (pool.length === 0) return null;
    return pool[0].vendor.ratingScore;
}

function renderKpis() {
    const rating = getVendorRating();
    document.getElementById('ratingValue').textContent = rating != null ? rating.toFixed(2) : '-';
    document.getElementById('ratingStars').innerHTML = rating != null ? renderStars(rating) : '';

    const latestEval = getLatestEvaluation();
    const onTime = latestEval ? latestEval.onTimeDeliveryRate : null;
    const quality = latestEval ? latestEval.qualityComplianceScore : null;

    document.getElementById('onTimeValue').textContent = onTime != null ? onTime.toFixed(2) + '%' : '-';
    document.getElementById('onTimeBar').style.width = (onTime || 0) + '%';

    document.getElementById('qualityValue').textContent = quality != null ? quality.toFixed(2) + '%' : '-';
    document.getElementById('qualityBar').style.width = (quality || 0) + '%';

    const pool = selectedVendorId ? shipments.filter(s => String(s.vendor.id) === String(selectedVendorId)) : shipments;
    const activeCount = pool.filter(s => s.shipmentStatus.name === 'CREATED' || s.shipmentStatus.name === 'ACKNOWLEDGED').length;
    document.getElementById('activeOrdersValue').textContent = activeCount;
}

// Orders table rendering
function getFilteredOrders() {
    return shipments.filter(s => {
        const matchesVendor = !selectedVendorId || String(s.vendor.id) === String(selectedVendorId);
        const matchesStatus = activeStatusFilter === 'ALL' || s.shipmentStatus.name === activeStatusFilter;
        const matchesSearch = !activeSearch || s.trackingNo.toLowerCase().includes(activeSearch.toLowerCase());
        return matchesVendor && matchesStatus && matchesSearch;
    });
}

function actionButtonsFor(shipment) {
    const status = shipment.shipmentStatus.name;
    if (status === 'CREATED') {
        return `<button data-action="acknowledge" data-id="${shipment.id}" class="text-xs text-gray-400 hover:text-[#9b8bff] border border-white/10 hover:border-[#7c5cff]/40 rounded-md px-2.5 py-1.5 transition">Acknowledge Order</button>`;
    }
    if (status === 'ACKNOWLEDGED') {
        return `
      <button data-action="upload-invoice" data-id="${shipment.id}" class="text-xs text-gray-400 hover:text-[#9b8bff] border border-white/10 hover:border-[#7c5cff]/40 rounded-md px-2.5 py-1.5 transition">Upload Invoice</button>
      <button data-action="mark-ready" data-id="${shipment.id}" class="text-xs text-gray-400 hover:text-emerald-400 border border-white/10 hover:border-emerald-500/40 rounded-md px-2.5 py-1.5 transition">Mark Ready</button>
    `;
    }
    return `<button data-action="view-details" data-id="${shipment.id}" class="text-xs text-gray-400 hover:text-cyan-400 border border-white/10 hover:border-cyan-500/40 rounded-md px-2.5 py-1.5 transition">Track</button>`;
}

function renderOrdersTable() {
    const filtered = getFilteredOrders();
    const tbody = document.getElementById('ordersTableBody');
    const emptyState = document.getElementById('ordersEmptyState');

    if (filtered.length === 0) {
        tbody.innerHTML = '';
        emptyState.classList.remove('hidden');
        return;
    }
    emptyState.classList.add('hidden');

    tbody.innerHTML = filtered.map(s => {
        const st = statusStyles[s.shipmentStatus.name] || { label: s.shipmentStatus.name, badge: 'bg-gray-500/10 text-gray-300 border-gray-500/20' };
        return `
      <tr class="hover:bg-white/[0.03] transition">
        <td class="px-5 py-4 mono text-gray-400 text-sm">#${s.id}</td>
        <td class="px-5 py-4 mono text-white text-sm">${s.trackingNo}</td>
        <td class="px-5 py-4 text-gray-300 text-sm">${s.originCountry} &rarr; ${s.destinationCountry}</td>
        <td class="px-5 py-4 text-gray-300 text-sm">${formatDate(s.estimateDelivery)}</td>
        <td class="px-5 py-4">
          <span class="inline-flex items-center text-xs font-medium px-2.5 py-1 rounded-full border ${st.badge}">${st.label}</span>
        </td>
        <td class="px-5 py-4 text-gray-400 text-sm">${formatDate(s.lastUpdated)}</td>
        <td class="px-5 py-4">
          <div class="flex items-center justify-end gap-2 flex-wrap">${actionButtonsFor(s)}</div>
        </td>
      </tr>
    `;
    }).join('');
}


// Evaluations table rendering
function renderEvaluationsTable() {
    const pool = selectedVendorId ? evaluations.filter(e => String(e.vendorId) === String(selectedVendorId)) : evaluations;
    const tbody = document.getElementById('evaluationsTableBody');
    const emptyState = document.getElementById('evaluationsEmptyState');

    if (pool.length === 0) {
        tbody.innerHTML = '';
        emptyState.classList.remove('hidden');
        return;
    }
    emptyState.classList.add('hidden');

    const sorted = [...pool].sort((a, b) => new Date(b.evaluatedAt) - new Date(a.evaluatedAt));

    tbody.innerHTML = sorted.map(e => `
    <tr class="hover:bg-white/[0.03] transition">
      <td class="px-5 py-4 mono text-gray-400 text-sm">#${e.id}</td>
      <td class="px-5 py-4 text-gray-300 text-sm">${formatDate(e.evaluatedAt)}</td>
      <td class="px-5 py-4 text-emerald-400 text-sm font-medium">${e.onTimeDeliveryRate.toFixed(2)}%</td>
      <td class="px-5 py-4 text-[#9b8bff] text-sm font-medium">${e.qualityComplianceScore.toFixed(2)}%</td>
    </tr>
  `).join('');
}

// Vendor switcher
function populateVendorSwitcher() {
    const select = document.getElementById('vendorSwitcher');
    select.innerHTML = '<option value="">All Vendors</option>' +
        vendors.map(v => `<option value="${v.vendorId}">${v.companyName} (${v.countryCode})</option>`).join('');
}

document.getElementById('vendorSwitcher').addEventListener('change', e => {
    selectedVendorId = e.target.value;
    renderKpis();
    renderOrdersTable();
    renderEvaluationsTable();
});


// Tabs
function switchTab(tab) {
    activeTab = tab;
    document.querySelectorAll('.tab-btn').forEach(btn => {
        const isActive = btn.getAttribute('data-tab') === tab;
        btn.classList.toggle('text-white', isActive);
        btn.classList.toggle('border-[#7c5cff]', isActive);
        btn.classList.toggle('text-gray-500', !isActive);
        btn.classList.toggle('border-transparent', !isActive);
    });
    document.getElementById('tabOrders').classList.toggle('hidden', tab !== 'orders');
    document.getElementById('tabHistory').classList.toggle('hidden', tab !== 'history');
}

document.querySelectorAll('.tab-btn').forEach(btn => {
    btn.addEventListener('click', () => switchTab(btn.getAttribute('data-tab')));
});

// Search + status filter
document.getElementById('trackingSearchInput').addEventListener('input', e => {
    activeSearch = e.target.value.trim();
    renderOrdersTable();
});

document.getElementById('statusFilterSelect').addEventListener('change', e => {
    activeStatusFilter = e.target.value;
    renderOrdersTable();
});


// Modal open/close
function openModal(id) { document.getElementById(id).classList.remove('hidden'); }
function closeModal(id) { document.getElementById(id).classList.add('hidden'); }

document.querySelectorAll('[data-close]').forEach(el => {
    el.addEventListener('click', () => closeModal(el.getAttribute('data-close')));
});
document.addEventListener('keydown', e => {
    if (e.key === 'Escape') {
        ['invoiceModal', 'dispatchModal', 'detailsModal'].forEach(closeModal);
    }
});


// Table row actions
document.getElementById('ordersTableBody').addEventListener('click', e => {
    const btn = e.target.closest('[data-action]');
    if (!btn) return;
    const action = btn.getAttribute('data-action');
    const id = btn.getAttribute('data-id');
    const shipment = shipments.find(s => s.id === Number(id));

    if (action === 'acknowledge') {
        acknowledgeOrder(id, btn);

    } else if (action === 'upload-invoice') {
        document.getElementById('invoiceForm').reset();
        document.getElementById('invoiceFormError').classList.add('hidden');
        document.getElementById('invoiceShipmentId').value = id;
        document.getElementById('invoiceShipmentIdLabel').textContent = '#' + id + ' (' + shipment.trackingNo + ')';
        document.getElementById('invoiceDocType').value = 'COMMERCIAL_INVOICE';
        openModal('invoiceModal');

    } else if (action === 'mark-ready') {
        document.getElementById('dispatchForm').reset();
        document.getElementById('dispatchFormError').classList.add('hidden');
        document.getElementById('dispatchShipmentId').value = id;
        document.getElementById('dispatchShipmentIdLabel').textContent = '#' + id + ' (' + shipment.trackingNo + ')';
        openModal('dispatchModal');

    } else if (action === 'view-details') {
        const st = statusStyles[shipment.shipmentStatus.name] || { label: shipment.shipmentStatus.name, badge: '' };
        document.getElementById('detailsBody').innerHTML = `
      <div class="flex items-center justify-between text-sm bg-[#0f1115] border border-white/10 rounded-lg px-4 py-3"><span class="text-gray-500">Tracking No</span><span class="text-white mono">${shipment.trackingNo}</span></div>
      <div class="flex items-center justify-between text-sm bg-[#0f1115] border border-white/10 rounded-lg px-4 py-3"><span class="text-gray-500">Route</span><span class="text-white">${shipment.originCountry} &rarr; ${shipment.destinationCountry}</span></div>
      <div class="flex items-center justify-between text-sm bg-[#0f1115] border border-white/10 rounded-lg px-4 py-3"><span class="text-gray-500">Status</span><span class="inline-flex items-center text-xs font-medium px-2.5 py-1 rounded-full border ${st.badge}">${st.label}</span></div>
      <div class="flex items-center justify-between text-sm bg-[#0f1115] border border-white/10 rounded-lg px-4 py-3"><span class="text-gray-500">Est. Delivery</span><span class="text-white">${formatDate(shipment.estimateDelivery)}</span></div>
      <div class="flex items-center justify-between text-sm bg-[#0f1115] border border-white/10 rounded-lg px-4 py-3"><span class="text-gray-500">Last Updated</span><span class="text-white">${formatDate(shipment.lastUpdated)}</span></div>
      <div class="flex items-center justify-between text-sm bg-[#0f1115] border border-white/10 rounded-lg px-4 py-3"><span class="text-gray-500">Vendor</span><span class="text-white">${shipment.vendor.companyName}</span></div>
    `;
        openModal('detailsModal');
    }
});


// Invoice form submit
document.getElementById('invoiceForm').addEventListener('submit', async e => {
    e.preventDefault();
    const shipmentId = document.getElementById('invoiceShipmentId').value;
    const documentType = document.getElementById('invoiceDocType').value;
    const expirationDate = document.getElementById('invoiceExpiration').value;
    const errEl = document.getElementById('invoiceFormError');
    const btn = document.getElementById('invoiceSubmitBtn');

    if (!expirationDate) {
        errEl.textContent = 'Please select an expiration date.';
        errEl.classList.remove('hidden');
        return;
    }
    errEl.classList.add('hidden');

    await uploadInvoice({ shipmentId: Number(shipmentId), documentType, expirationDate }, btn);
});


// Dispatch form submit
document.getElementById('dispatchForm').addEventListener('submit', async e => {
    e.preventDefault();
    const shipmentId = document.getElementById('dispatchShipmentId').value;
    const notes = document.getElementById('dispatchNotes').value.trim();
    const errEl = document.getElementById('dispatchFormError');
    const btn = document.getElementById('dispatchSubmitBtn');

    if (!notes) {
        errEl.textContent = 'Please enter dispatch remarks.';
        errEl.classList.remove('hidden');
        return;
    }
    errEl.classList.add('hidden');

    await markReadyForPickup(shipmentId, notes, btn);
});


// Initial load
(async function init() {
    await fetchAllVendors();
    await fetchOrders();
    await fetchEvaluations();
    document.getElementById('lastUpdated').textContent = 'Updated ' + new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
})();


function formatDate(dateStr) {
    if (!dateStr) return 'N/A';

    const cleanStr = dateStr.replace(/\[.*\]$/, '');
    const date = new Date(cleanStr);

    if (isNaN(date.getTime())) return dateStr;

    return date.toLocaleDateString('en-US', {
        timeZone: 'UTC',
        month: 'short',
        day: '2-digit',
        year: 'numeric'
    });
}