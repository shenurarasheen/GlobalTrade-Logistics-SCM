const APP_BASE = 'http://localhost:8080/global-trade';
const API_BASE = APP_BASE + '/api/custom';

const ENDPOINTS = {
    documents:            () => `${API_BASE}/documents`,
    documentStatus:       (id) => `${API_BASE}/documents/${id}/status`,
    documentsByShipment:  (shipmentId) => `${API_BASE}/shipment/${shipmentId}/documents`,
    shipmentsPending:     () => `${API_BASE}/shipments/pending`,
    calculateDuty:        () => `${API_BASE}/calculate-duty`,
    scanExpired:          () => `${API_BASE}/scan-expired`
};

let shipments = [
    { id: 12, trackingNo: 'TRK-9A8B7C1D', vendor: 'NorthLane Logistics', origin: 'Sri Lanka', destination: 'Netherlands', status: 'PORT_OF_ENTRY', lastUpdated: '2026-08-21T08:00:00' },
    { id: 15, trackingNo: 'TRK-7B4A2E9F', vendor: 'Ceylon Freight Co.', origin: 'India', destination: 'Germany', status: 'CUSTOMS_HOLD', lastUpdated: '2026-08-21T06:45:00' },
    { id: 19, trackingNo: 'TRK-0F9E3D5A', vendor: 'Meridian Shipping', origin: 'UAE', destination: 'Sri Lanka', status: 'PORT_OF_ENTRY', lastUpdated: '2026-08-20T14:10:00' }
];

let documents = [
    { id: 101, shipmentId: 12, documentType: 'COMMERCIAL_INVOICE', clearanceStatus: 'PENDING', expirationDate: '2026-11-30' },
    { id: 102, shipmentId: 12, documentType: 'BILL_OF_LADING', clearanceStatus: 'APPROVED', expirationDate: '2026-10-15' },
    { id: 103, shipmentId: 15, documentType: 'CERTIFICATE_OF_ORIGIN', clearanceStatus: 'UNDER_REVIEW', expirationDate: '2026-09-05' },
    { id: 104, shipmentId: 15, documentType: 'CUSTOMS_DECLARATION', clearanceStatus: 'REJECTED', expirationDate: '2026-08-01' },
    { id: 105, shipmentId: 19, documentType: 'IMPORT_PERMIT', clearanceStatus: 'EXPIRED', expirationDate: '2026-07-20' }
];

let activeDocFilter = 'ALL';
let activeTab = 'shipments';

const documentTypeLabels = {
    BILL_OF_LADING:        'Bill of Lading',
    COMMERCIAL_INVOICE:    'Commercial Invoice',
    PACKING_LIST:          'Packing List',
    CERTIFICATE_OF_ORIGIN: 'Certificate of Origin',
    IMPORT_PERMIT:         'Import Permit',
    CUSTOMS_DECLARATION:   'Customs Declaration'
};

const clearanceStatusStyles = {
    PENDING:      { label: 'Pending',      badge: 'bg-amber-500/10 text-amber-400 border-amber-500/20' },
    UNDER_REVIEW: { label: 'Under Review', badge: 'bg-sky-500/10 text-sky-400 border-sky-500/20' },
    APPROVED:     { label: 'Approved',     badge: 'bg-emerald-500/10 text-emerald-400 border-emerald-500/20' },
    REJECTED:     { label: 'Rejected',     badge: 'bg-rose-500/10 text-rose-400 border-rose-500/20' },
    EXPIRED:      { label: 'Expired',      badge: 'bg-slate-500/10 text-slate-400 border-slate-500/20' }
};

const shipmentStatusStyles = {
    PORT_OF_ENTRY: { label: 'Port of Entry', badge: 'bg-cyan-500/10 text-cyan-400 border-cyan-500/20' },
    CUSTOMS_HOLD:  { label: 'Customs Hold',  badge: 'bg-orange-500/10 text-orange-400 border-orange-500/20' }
};

function formatDisplayDate(dateStr) {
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

function formatCurrency(value) {
    const num = Number(value);
    if (isNaN(num)) return '-';
    return '$' + num.toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
}

async function fetchPendingShipments() {
    try {
        const res = await fetch(ENDPOINTS.shipmentsPending(), { method: 'GET', headers: { Accept: 'application/json' } });
        if (!res.ok) throw new Error('Failed to fetch pending shipments');
        shipments = await res.json();
    } catch (err) {
        console.warn('fetchPendingShipments: using local data (', err.message, ')');
    } finally {
        renderStats();
        renderShipmentsTable();
    }
}

async function fetchDocuments(status) {
    try {
        const url = status && status !== 'ALL' ? `${ENDPOINTS.documents()}?status=${status}` : ENDPOINTS.documents();
        const res = await fetch(url, { method: 'GET', headers: { Accept: 'application/json' } });
        if (!res.ok) throw new Error('Failed to fetch documents');
        const data = await res.json();
        if (!status || status === 'ALL') documents = data;
        renderDocumentsTable(data);
    } catch (err) {
        console.warn('fetchDocuments: using local data (', err.message, ')');
        const filtered = status && status !== 'ALL' ? documents.filter(d => d.clearanceStatus === status) : documents;
        renderDocumentsTable(filtered);
    } finally {
        renderStats();
    }
}

async function fetchDocumentsByShipment(shipmentId) {
    try {
        const res = await fetch(ENDPOINTS.documentsByShipment(shipmentId), { method: 'GET', headers: { Accept: 'application/json' } });
        if (!res.ok) throw new Error('Failed to fetch shipment documents');
        return await res.json();
    } catch (err) {
        console.warn('fetchDocumentsByShipment: using local data (', err.message, ')');
        return documents.filter(d => d.shipmentId === Number(shipmentId));
    }
}

async function uploadDocument(payload) {
    try {
        const res = await fetch(ENDPOINTS.documents(), {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
            body: JSON.stringify(payload)
        });
        if (!res.ok) throw new Error('Failed to upload document');
        const created = await res.json();
        documents.unshift(created);
        showToast('Document uploaded successfully.', 'success');
    } catch (err) {
        console.warn('Error occurred while uploading (', err.message, ')');
        showToast(err.message || 'Error occur while uploading.', 'error');
    } finally {
        await fetchDocuments(activeDocFilter);
        if (activeTab !== 'documents') switchTab('documents');
    }
}

async function updateDocumentStatus(id, status) {
    try {
        const res = await fetch(ENDPOINTS.documentStatus(parseInt(id)), {
            method: 'PUT',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ status })
        });
        if (!res.ok) throw new Error('Failed to update document status');
        showToast('Document status updated.', 'success');
    } catch (err) {
        console.warn('Failed to update document status (', err.message, ')');
        showToast('Failed to update document status.', 'error');
    } finally {
        await fetchDocuments(activeDocFilter);
    }
}

async function calculateDuty(payload) {
    try {
        const res = await fetch(ENDPOINTS.calculateDuty(), {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(payload)
        });
        if (!res.ok) throw new Error('Failed to calculate duty');
        return await res.json();
    } catch (err) {
        console.error("Error calculating duty", e);
    }
}

async function runExpirationScan() {
    const btn = document.getElementById('runScanBtn');
    const icon = document.getElementById('scanIcon');
    btn.disabled = true;
    icon.classList.add('animate-spin');
    try {
        const res = await fetch(ENDPOINTS.scanExpired(), {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' }
        });
        if (!res.ok) throw new Error('Scan request failed');
        const data = await res.json();
        showToast(data.message || 'Document expiration scan executed successfully.', 'success');
    } catch (err) {
        console.warn('Error occurred while running expiration scan. (', err.message, ')');
        showToast('Error occurred while running expiration scan.', 'fail');
    } finally {
        btn.disabled = false;
        icon.classList.remove('animate-spin');
        await fetchDocuments(activeDocFilter);
    }
}



// Rendering

function renderStats() {
    const pendingInspections = shipments.length;
    const activeDocs = documents.filter(d => d.clearanceStatus !== 'EXPIRED').length;
    const pendingApprovals = documents.filter(d => d.clearanceStatus === 'PENDING' || d.clearanceStatus === 'UNDER_REVIEW').length;
    const expiredCount = documents.filter(d => d.clearanceStatus === 'EXPIRED').length;

    const cards = [
        { label: 'Pending Inspections', value: pendingInspections, color: 'text-cyan-400', icon: 'M9 12l2 2 4-4M21 12a9 9 0 11-9-9c1.5 0 2.9.37 4.14 1.02' },
        { label: 'Active Documents',    value: activeDocs,         color: 'text-white',       icon: 'M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8z M14 2v6h6' },
        { label: 'Pending Approvals',   value: pendingApprovals,   color: 'text-amber-400',   icon: 'M12 8v4l3 3M12 21a9 9 0 100-18 9 9 0 000 18z' },
        { label: 'Expired Documents',   value: expiredCount,       color: 'text-red-400',     icon: 'M18 6L6 18M6 6l12 12' }
    ];

    document.getElementById('statsGrid').innerHTML = cards.map(c => `
    <div class="bg-[#171a21] border border-white/10 rounded-2xl p-5">
      <div class="flex items-center justify-between mb-3">
        <p class="text-xs text-gray-500 uppercase tracking-wide">${c.label}</p>
        <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4 ${c.color}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="${c.icon}"/></svg>
      </div>
      <p class="display-font text-2xl font-semibold ${c.color}">${c.value}</p>
    </div>
  `).join('');
}

function renderShipmentsTable() {
    const tbody = document.getElementById('shipmentsTableBody');
    const emptyState = document.getElementById('shipmentsEmptyState');

    if (shipments.length === 0) {
        tbody.innerHTML = '';
        emptyState.classList.remove('hidden');
        return;
    }
    emptyState.classList.add('hidden');

    tbody.innerHTML = shipments.map(s => {
        const st = shipmentStatusStyles[s.shipmentStatus.name] || { label: s.shipmentStatus.name, badge: 'bg-gray-500/10 text-gray-300 border-gray-500/20' };
        return `
      <tr class="hover:bg-white/[0.03] transition">
        <td class="px-5 py-4 mono text-white text-sm">${s.trackingNo}</td>
        <td class="px-5 py-4 text-gray-300 text-sm">${s.vendor.companyName}</td>
        <td class="px-5 py-4 text-gray-300 text-sm">${s.originCountry}</td>
        <td class="px-5 py-4 text-gray-300 text-sm">${s.destinationCountry}</td>
        <td class="px-5 py-4">
          <span class="inline-flex items-center text-xs font-medium px-2.5 py-1 rounded-full border ${st.badge}">${st.label}</span>
        </td>
        <td class="px-5 py-4 text-gray-300 text-sm">${formatDisplayDate(s.lastUpdated)}</td>
        <td class="px-5 py-4">
          <div class="flex items-center justify-end gap-2">
            <button data-action="view-docs" data-id="${s.id}" data-tracking="${s.trackingNo}" class="text-xs text-gray-400 hover:text-[#9b8bff] border border-white/10 hover:border-[#7c5cff]/40 rounded-md px-2.5 py-1.5 transition">View Documents</button>
            <button data-action="calc-duty" data-id="${s.id}" class="text-xs text-gray-400 hover:text-emerald-400 border border-white/10 hover:border-emerald-500/40 rounded-md px-2.5 py-1.5 transition">Calculate Duty</button>
          </div>
        </td>
      </tr>
    `;
    }).join('');
}

function renderDocumentsTable(list) {
    const tbody = document.getElementById('documentsTableBody');
    const emptyState = document.getElementById('documentsEmptyState');
    const data = list || documents;

    if (data.length === 0) {
        tbody.innerHTML = '';
        emptyState.classList.remove('hidden');
        return;
    }
    emptyState.classList.add('hidden');

    tbody.innerHTML = data.map(d => {
        const st = clearanceStatusStyles[d.clearanceStatus] || clearanceStatusStyles.PENDING;
        return `
      <tr class="hover:bg-white/[0.03] transition">
        <td class="px-5 py-4 mono text-white text-sm">#${d.id}</td>
        <td class="px-5 py-4 mono text-gray-300 text-sm">${d.shipment.trackingNo}</td>
        <td class="px-5 py-4 text-gray-300 text-sm">${documentTypeLabels[d.documentType] || d.documentType}</td>
        <td class="px-5 py-4 text-gray-300 text-sm">${formatDisplayDate(d.expirationDate)}</td>
        <td class="px-5 py-4">
          <span class="inline-flex items-center text-xs font-medium px-2.5 py-1 rounded-full border ${st.badge}">${st.label}</span>
        </td>
        <td class="px-5 py-4 text-right">
          <button data-action="update-status" data-id="${d.id}" data-status="${d.clearanceStatus}" class="text-xs text-gray-400 hover:text-[#9b8bff] border border-white/10 hover:border-[#7c5cff]/40 rounded-md px-2.5 py-1.5 transition">Update Status</button>
        </td>
      </tr>
    `;
    }).join('');
}

function showToast(message, type) {
    const toast = document.getElementById('toast');
    const styles = {
        success: 'border-emerald-500/30 text-emerald-300 bg-[#171a21]',
        error:   'border-red-500/30 text-red-300 bg-[#171a21]'
    };
    toast.className = 'fixed bottom-6 right-6 z-[60] max-w-sm border text-sm rounded-lg px-4 py-3 shadow-xl transition-all ' + (styles[type] || styles.success);
    toast.textContent = message;
    toast.classList.remove('hidden');
    clearTimeout(showToast._t);
    showToast._t = setTimeout(() => toast.classList.add('hidden'), 3000);
}




// Tabs

function switchTab(tab) {
    activeTab = tab;
    document.querySelectorAll('.tab-btn').forEach(btn => {
        btn.classList.toggle('active', btn.getAttribute('data-tab') === tab);
        btn.classList.toggle('text-white', btn.getAttribute('data-tab') === tab);
        btn.classList.toggle('border-[#7c5cff]', btn.getAttribute('data-tab') === tab);
        btn.classList.toggle('text-gray-500', btn.getAttribute('data-tab') !== tab);
        btn.classList.toggle('border-transparent', btn.getAttribute('data-tab') !== tab);
    });
    document.getElementById('tabShipments').classList.toggle('hidden', tab !== 'shipments');
    document.getElementById('tabDocuments').classList.toggle('hidden', tab !== 'documents');
}

document.querySelectorAll('.tab-btn').forEach(btn => {
    btn.addEventListener('click', () => switchTab(btn.getAttribute('data-tab')));
});


// Document status filter bar

document.querySelectorAll('.doc-filter-btn').forEach(btn => {
    btn.addEventListener('click', () => {
        activeDocFilter = btn.getAttribute('data-status-filter');
        document.querySelectorAll('.doc-filter-btn').forEach(b => {
            const isActive = b === btn;
            b.classList.toggle('border-[#7c5cff]/40', isActive);
            b.classList.toggle('bg-[#7c5cff]/10', isActive);
            b.classList.toggle('text-[#9b8bff]', isActive);
            b.classList.toggle('border-white/10', !isActive);
            b.classList.toggle('text-gray-400', !isActive);
        });
        fetchDocuments(activeDocFilter);
    });
});




// Modal open/close

function openModal(id) { document.getElementById(id).classList.remove('hidden'); }
function closeModal(id) { document.getElementById(id).classList.add('hidden'); }

document.querySelectorAll('[data-close]').forEach(el => {
    el.addEventListener('click', () => closeModal(el.getAttribute('data-close')));
});
document.addEventListener('keydown', e => {
    if (e.key === 'Escape') {
        ['uploadModal', 'statusModal', 'dutyModal', 'docsViewerModal'].forEach(closeModal);
    }
});




// Upload Document modal

document.getElementById('openUploadModalBtn').addEventListener('click', () => {
    document.getElementById('uploadDocumentForm').reset();
    document.getElementById('uploadFormError').classList.add('hidden');
    openModal('uploadModal');
});

document.getElementById('uploadDocumentForm').addEventListener('submit', async e => {
    e.preventDefault();
    const form = e.target;
    const shipmentId = form.shipmentId.value;
    const documentType = form.documentType.value;
    const expirationDate = form.expirationDate.value;

    if (!shipmentId || !documentType || !expirationDate) {
        const err = document.getElementById('uploadFormError');
        err.textContent = 'Please fill in all required fields.';
        err.classList.remove('hidden');
        return;
    }

    closeModal('uploadModal');
    await uploadDocument({ shipmentId: Number(shipmentId), documentType, expirationDate });
});



// Update Status modal

document.getElementById('updateStatusForm').addEventListener('submit', async e => {
    e.preventDefault();
    const id = document.getElementById('statusDocId').value;
    const status = document.getElementById('statusNewSelect').value;
    closeModal('statusModal');
    await updateDocumentStatus(id, status);
});



// Duty Calculator modal

document.getElementById('openDutyModalBtn').addEventListener('click', () => {
    document.getElementById('dutyCalculatorForm').reset();
    document.getElementById('dutyFormError').classList.add('hidden');
    document.getElementById('dutyResult').classList.add('hidden');
    openModal('dutyModal');
});

document.getElementById('dutyCalculatorForm').addEventListener('submit', async e => {
    e.preventDefault();
    const form = e.target;
    const shipmentId = form.shipmentId.value;
    const hsCode = form.hsCode.value.trim();
    const declaredValue = form.declaredValue.value;
    const errEl = document.getElementById('dutyFormError');

    if (!shipmentId || !hsCode || !declaredValue) {
        errEl.textContent = 'Please fill in all required fields.';
        errEl.classList.remove('hidden');
        return;
    }
    errEl.classList.add('hidden');

    const result = await calculateDuty({ shipmentId: Number(shipmentId), hsCode, declaredValue: Number(declaredValue) });

    document.getElementById('dutyRateOut').textContent = result.dutyRate;
    document.getElementById('dutyAmountOut').textContent = formatCurrency(result.dutyAmount);
    document.getElementById('vatAmountOut').textContent = formatCurrency(result.vatAmount);
    document.getElementById('totalPayableOut').textContent = formatCurrency(result.totalDutiesPayable);
    document.getElementById('dutyResult').classList.remove('hidden');
});



// Run Expiration Scan

document.getElementById('runScanBtn').addEventListener('click', runExpirationScan);



// Shipments table actions: View Documents / Calculate Duty

document.getElementById('shipmentsTableBody').addEventListener('click', async e => {
    const btn = e.target.closest('[data-action]');
    if (!btn) return;
    const action = btn.getAttribute('data-action');
    const id = btn.getAttribute('data-id');

    if (action === 'view-docs') {
        document.getElementById('docsViewerShipmentLabel').textContent = `${btn.getAttribute('data-tracking')} (Shipment #${id})`;
        document.getElementById('docsViewerBody').innerHTML = '<p class="text-sm text-gray-500">Loading...</p>';
        openModal('docsViewerModal');
        const docs = await fetchDocumentsByShipment(id);
        document.getElementById('docsViewerBody').innerHTML = docs.length ? docs.map(d => {
            const st = clearanceStatusStyles[d.clearanceStatus] || clearanceStatusStyles.PENDING;
            return `
        <div class="flex items-center justify-between bg-[#0f1115] border border-white/10 rounded-lg px-4 py-3">
          <div>
            <p class="text-sm text-white font-medium">${documentTypeLabels[d.documentType] || d.documentType}</p>
            <p class="text-xs text-gray-500 mt-0.5">Expires ${formatDisplayDate(d.expirationDate)} &middot; Doc #${d.id}</p>
          </div>
          <span class="inline-flex items-center text-xs font-medium px-2.5 py-1 rounded-full border ${st.badge}">${st.label}</span>
        </div>
      `;
        }).join('') : '<p class="text-sm text-gray-500">No documents found for this shipment.</p>';

    } else if (action === 'calc-duty') {
        document.getElementById('dutyCalculatorForm').reset();
        document.getElementById('dutyFormError').classList.add('hidden');
        document.getElementById('dutyResult').classList.add('hidden');
        document.getElementById('dutyShipmentId').value = id;
        openModal('dutyModal');
    }
});



// Documents table actions: Update Status

document.getElementById('documentsTableBody').addEventListener('click', e => {
    const btn = e.target.closest('[data-action="update-status"]');
    if (!btn) return;
    const id = btn.getAttribute('data-id');
    const currentStatus = btn.getAttribute('data-status');
    const st = clearanceStatusStyles[currentStatus] || clearanceStatusStyles.PENDING;

    document.getElementById('statusDocId').value = id;
    document.getElementById('statusDocIdLabel').textContent = '#' + id;
    document.getElementById('statusCurrentLabel').textContent = st.label;
    document.getElementById('statusNewSelect').value = currentStatus;
    openModal('statusModal');
});



// Initial load

(async function init() {
    await fetchPendingShipments();
    await fetchDocuments('ALL');
    document.getElementById('lastUpdated').textContent = 'Updated ' + new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
})();
