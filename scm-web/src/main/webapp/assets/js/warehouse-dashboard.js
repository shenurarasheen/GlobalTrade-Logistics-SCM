// =======================================================================
// Warehouse Dashboard - Global Trade
// Backend: Jakarta EE / JAX-RS (Payara Server)
// =======================================================================

const APP_BASE = 'http://localhost:8080/global-trade';
const API_BASE = APP_BASE + '/api/warehouse';

const ENDPOINTS = {
    intake:        () => `${API_BASE}/intake`,
    inventory:     () => `${API_BASE}/inventory`,
    stockAdjust:   () => `${API_BASE}/stock/adjust`,
    dispatch:      () => `${API_BASE}/dispatch`,
    notifications: () => `${API_BASE}/stock/notifications`
};

// ---------------------------------------------------------------------
// Local mock state - fallback used whenever the live API call fails
// (e.g. no backend running yet). Remove once Payara is reachable.
// ---------------------------------------------------------------------
let inventory = [
    { id: 1, itemSku: 'SKU-ELEC-001', itemName: 'Smart Inverter 5kW',       quantityOnHand: 45, reorderThreshold: 10, warehouseLocation: 'ZONE-A-BIN-01' },
    { id: 2, itemSku: 'SKU-ELEC-002', itemName: 'Lithium Battery Pack 48V', quantityOnHand: 8,  reorderThreshold: 15, warehouseLocation: 'ZONE-A-BIN-04' },
    { id: 3, itemSku: 'SKU-MECH-010', itemName: 'Ball Bearing Set 6204',    quantityOnHand: 320, reorderThreshold: 50, warehouseLocation: 'ZONE-B-BIN-02' },
    { id: 4, itemSku: 'SKU-PACK-003', itemName: 'Corrugated Box (Large)',   quantityOnHand: 12, reorderThreshold: 25, warehouseLocation: 'ZONE-C-BIN-07' },
    { id: 5, itemSku: 'SKU-ELEC-005', itemName: 'Solar Charge Controller',  quantityOnHand: 60, reorderThreshold: 20, warehouseLocation: 'ZONE-A-BIN-02' }
];

let activeLocationFilter = '';

// ---------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------
function getZone(location) {
    if (!location) return '-';
    const parts = location.split('-BIN-');
    return parts[0] || location;
}

function isLowStock(item) {
    return item.quantityOnHand <= item.reorderThreshold;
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

// ---------------------------------------------------------------------
// API calls - each hits the documented JAX-RS endpoint, falls back to
// a local mock mutation on failure, and refreshes the UI afterward.
// ---------------------------------------------------------------------
async function fetchInventory(location) {
    try {
        const url = location ? `${ENDPOINTS.inventory()}?location=${encodeURIComponent(location)}` : ENDPOINTS.inventory();
        const res = await fetch(url, { method: 'GET', headers: { Accept: 'application/json' } });
        if (!res.ok) throw new Error('Failed to fetch inventory');
        const data = await res.json();
        if (!location) inventory = data;
        renderInventoryTable(data);
    } catch (err) {
        console.warn('fetchInventory: using local data (', err.message, ')');
        const filtered = location ? inventory.filter(i => i.warehouseLocation.toLowerCase().includes(location.toLowerCase())) : inventory;
        renderInventoryTable(filtered);
    } finally {
        renderStats();
        populateItemSelects();
    }
}

async function submitIntake(payload) {
    if (payload.isDamaged) {
        showToast('Intake rejected: item marked as damaged.', 'error');
        return;
    }
    try {
        const res = await fetch(ENDPOINTS.intake(), {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
            body: JSON.stringify(payload)
        });
        if (!res.ok) throw new Error('Failed to submit intake');
        const created = await res.json();
        const existing = inventory.find(i => i.itemSku === created.itemSku);
        if (existing) Object.assign(existing, created);
        else inventory.push(created);
        showToast('Inbound intake recorded successfully.', 'success');
    } catch (err) {
        console.warn('Error occurred while submit intake (', err.message, ')');
        showToast('Error occurred while submit intake', 'success');
    } finally {
        await fetchInventory(activeLocationFilter);
    }
}

async function adjustStock(inventoryId, adjustmentQuantity) {
    try {
        const res = await fetch(ENDPOINTS.stockAdjust(), {
            method: 'PUT',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ inventoryId: Number(inventoryId), adjustmentQuantity: Number(adjustmentQuantity) })
        });
        if (!res.ok) throw new Error('Failed to adjust stock');
        showToast('Stock level adjusted successfully.', 'success');
    } catch (err) {
        console.warn('adjustStock: applying local update (', err.message, ')');
        const item = inventory.find(i => i.id === Number(inventoryId));
        if (item) item.quantityOnHand = Math.max(0, item.quantityOnHand + Number(adjustmentQuantity));
        showToast('Stock level adjusted (offline mode).', 'success');
    } finally {
        await fetchInventory(activeLocationFilter);
    }
}

async function dispatchStock(inventoryId, dispatchQuantity, shipmentId) {
    try {
        const res = await fetch(ENDPOINTS.dispatch(), {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                inventoryId: Number(inventoryId),
                dispatchQuantity: Number(dispatchQuantity),
                shipmentId: shipmentId ? Number(shipmentId) : null
            })
        });
        if (!res.ok) throw new Error('Failed to dispatch stock');
        showToast('Stock dispatched successfully.', 'success');
    } catch (err) {
        console.warn('dispatchStock: applying local update (', err.message, ')');
        const item = inventory.find(i => i.id === Number(inventoryId));
        if (item) {
            if (item.quantityOnHand < Number(dispatchQuantity)) {
                showToast('Dispatch quantity exceeds available stock.', 'error');
                return;
            }
            item.quantityOnHand -= Number(dispatchQuantity);
        }
        showToast('Stock dispatched (offline mode).', 'success');
    } finally {
        await fetchInventory(activeLocationFilter);
    }
}

async function fetchNotifications() {
    try {
        const res = await fetch(ENDPOINTS.notifications(), { method: 'GET', headers: { Accept: 'application/json' } });
        if (!res.ok) throw new Error('Failed to fetch notifications');
        return await res.json();
    } catch (err) {
        console.warn('fetchNotifications: using local data (', err.message, ')');
        const map = {};
        inventory.filter(isLowStock).forEach(i => {
            map[i.id] = {
                id: i.id,
                sku: i.itemSku,
                itemName: i.itemName,
                quantityOnHand: i.quantityOnHand,
                deficit: Math.max(0, i.reorderThreshold - i.quantityOnHand)
            };
        });
        return map;
    }
}

// ---------------------------------------------------------------------
// Rendering
// ---------------------------------------------------------------------
function renderStats() {
    const totalSkuCount = inventory.length;
    const totalUnits = inventory.reduce((sum, i) => sum + i.quantityOnHand, 0);
    const lowStockCount = inventory.filter(isLowStock).length;
    const activeZones = new Set(inventory.map(i => getZone(i.warehouseLocation))).size;

    const cards = [
        { label: 'Total SKU Count',     value: totalSkuCount, color: 'text-white',      icon: 'M20 7L12 3 4 7M20 7v10l-8 4m8-14L12 11m0 0L4 7m8 4v10' },
        { label: 'Total In-Stock Units',value: totalUnits.toLocaleString(), color: 'text-[#9b8bff]', icon: 'M21 8V5a2 2 0 00-2-2H5a2 2 0 00-2 2v3m18 0v11a2 2 0 01-2 2H5a2 2 0 01-2-2V8m18 0H3' },
        { label: 'Low-Stock Count',     value: lowStockCount, color: 'text-amber-400',  icon: 'M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0zM12 9v4M12 17h.01' },
        { label: 'Active Zones',        value: activeZones,   color: 'text-emerald-400', icon: 'M3 21h18M5 21V7l7-4 7 4v14M9 21v-6h6v6' }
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

function renderInventoryTable(list) {
    const data = list || inventory;
    const tbody = document.getElementById('inventoryTableBody');
    const emptyState = document.getElementById('inventoryEmptyState');

    if (data.length === 0) {
        tbody.innerHTML = '';
        emptyState.classList.remove('hidden');
        return;
    }
    emptyState.classList.add('hidden');

    tbody.innerHTML = data.map(i => {
        const low = isLowStock(i);
        const statusBadge = low
            ? 'bg-amber-500/10 text-amber-400 border-amber-500/20'
            : 'bg-emerald-500/10 text-emerald-400 border-emerald-500/20';
        const statusLabel = low ? 'Low Stock' : 'In Stock';
        return `
      <tr class="hover:bg-white/[0.03] transition">
        <td class="px-5 py-4 mono text-gray-400 text-sm">#${i.id}</td>
        <td class="px-5 py-4 mono text-white text-sm">${i.itemSku}</td>
        <td class="px-5 py-4 text-gray-300 text-sm">${i.itemName}</td>
        <td class="px-5 py-4 mono text-gray-300 text-sm">${i.warehouseLocation}</td>
        <td class="px-5 py-4 text-gray-300 text-sm">${i.quantityOnHand}</td>
        <td class="px-5 py-4 text-gray-500 text-sm">${i.reorderThreshold}</td>
        <td class="px-5 py-4">
          <span class="inline-flex items-center text-xs font-medium px-2.5 py-1 rounded-full border ${statusBadge}">${statusLabel}</span>
        </td>
        <td class="px-5 py-4">
          <div class="flex items-center justify-end gap-2">
            <button data-action="adjust" data-id="${i.id}" class="text-xs text-gray-400 hover:text-[#9b8bff] border border-white/10 hover:border-[#7c5cff]/40 rounded-md px-2.5 py-1.5 transition">Adjust</button>
            <button data-action="dispatch" data-id="${i.id}" class="text-xs text-gray-400 hover:text-emerald-400 border border-white/10 hover:border-emerald-500/40 rounded-md px-2.5 py-1.5 transition">Dispatch</button>
          </div>
        </td>
      </tr>
    `;
    }).join('');
}

function populateItemSelects() {
    const options = '<option value="" disabled selected>Select an inventory item</option>' +
        inventory.map(i => `<option value="${i.id}">${i.itemSku} &middot; ${i.itemName}</option>`).join('');
    document.getElementById('adjustItemSelect').innerHTML = options;
    document.getElementById('dispatchItemSelect').innerHTML = options;
}

function renderAlerts(notificationsMap) {
    const entries = Object.values(notificationsMap || {});
    const badge = document.getElementById('alertsBadge');

    if (entries.length === 0) {
        badge.classList.add('hidden');
    } else {
        badge.textContent = entries.length;
        badge.classList.remove('hidden');
    }

    document.getElementById('alertsList').innerHTML = entries.length
        ? entries.map(n => `
        <div class="flex items-center justify-between bg-[#0f1115] border border-white/10 rounded-lg px-4 py-3">
          <div>
            <p class="text-sm text-white font-medium">${n.itemName}</p>
            <p class="text-xs text-gray-500 mt-0.5 mono">${n.sku} &middot; On-hand: ${n.quantityOnHand}</p>
          </div>
          <span class="inline-flex items-center text-xs font-medium px-2.5 py-1 rounded-full border bg-amber-500/10 text-amber-400 border-amber-500/20">Deficit: ${n.deficit}</span>
        </div>
      `).join('')
        : '<p class="text-sm text-gray-500">No low-stock items at this time.</p>';
}

// ---------------------------------------------------------------------
// Modal open/close
// ---------------------------------------------------------------------
function openModal(id) { document.getElementById(id).classList.remove('hidden'); }
function closeModal(id) { document.getElementById(id).classList.add('hidden'); }

document.querySelectorAll('[data-close]').forEach(el => {
    el.addEventListener('click', () => {
        const target = el.getAttribute('data-close');
        if (target === 'alertsDrawer') document.getElementById('alertsDrawer').classList.add('hidden');
        else closeModal(target);
    });
});
document.addEventListener('keydown', e => {
    if (e.key === 'Escape') {
        ['intakeModal', 'adjustModal', 'dispatchModal'].forEach(closeModal);
    }
});

// ---------------------------------------------------------------------
// Location filter
// ---------------------------------------------------------------------
let filterDebounce;
document.getElementById('locationFilterInput').addEventListener('input', e => {
    clearTimeout(filterDebounce);
    activeLocationFilter = e.target.value.trim();
    filterDebounce = setTimeout(() => fetchInventory(activeLocationFilter), 300);
});

// ---------------------------------------------------------------------
// Intake modal
// ---------------------------------------------------------------------
document.getElementById('openIntakeModalBtn').addEventListener('click', () => {
    document.getElementById('intakeForm').reset();
    document.getElementById('intakeFormError').classList.add('hidden');
    openModal('intakeModal');
});

document.getElementById('intakeForm').addEventListener('submit', async e => {
    e.preventDefault();
    const form = e.target;
    const itemSku = form.itemSku.value.trim();
    const itemName = form.itemName.value.trim();
    const receivedQuantity = form.receivedQuantity.value;
    const reorderThreshold = form.reorderThreshold.value;
    const warehouseLocation = form.warehouseLocation.value.trim();
    const isDamaged = form.isDamaged.checked;
    const errEl = document.getElementById('intakeFormError');

    if (!itemSku || !itemName || !receivedQuantity || !reorderThreshold || !warehouseLocation) {
        errEl.textContent = 'Please fill in all required fields.';
        errEl.classList.remove('hidden');
        return;
    }
    errEl.classList.add('hidden');

    closeModal('intakeModal');
    await submitIntake({
        itemSku, itemName,
        receivedQuantity: Number(receivedQuantity),
        reorderThreshold: Number(reorderThreshold),
        warehouseLocation,
        isDamaged
    });
});

// ---------------------------------------------------------------------
// Adjust modal
// ---------------------------------------------------------------------
function fillAdjustDetails(id) {
    const item = inventory.find(i => i.id === Number(id));
    if (!item) return;
    document.getElementById('adjustInventoryId').value = item.id;
    document.getElementById('adjustCurrentQty').textContent = item.quantityOnHand;
    document.getElementById('adjustCurrentLocation').textContent = item.warehouseLocation;
    document.getElementById('adjustItemDetails').classList.remove('hidden');
}

document.getElementById('openAdjustModalBtn').addEventListener('click', () => {
    document.getElementById('adjustForm').reset();
    document.getElementById('adjustFormError').classList.add('hidden');
    document.getElementById('adjustItemDetails').classList.add('hidden');
    populateItemSelects();
    openModal('adjustModal');
});

document.getElementById('adjustItemSelect').addEventListener('change', e => fillAdjustDetails(e.target.value));

document.getElementById('adjustForm').addEventListener('submit', async e => {
    e.preventDefault();
    const inventoryId = document.getElementById('adjustInventoryId').value || document.getElementById('adjustItemSelect').value;
    const adjustmentQuantity = document.getElementById('adjustQuantity').value;
    const errEl = document.getElementById('adjustFormError');

    if (!inventoryId || adjustmentQuantity === '') {
        errEl.textContent = 'Please select an item and enter an adjustment quantity.';
        errEl.classList.remove('hidden');
        return;
    }
    errEl.classList.add('hidden');

    closeModal('adjustModal');
    await adjustStock(inventoryId, adjustmentQuantity);
});

// ---------------------------------------------------------------------
// Dispatch modal
// ---------------------------------------------------------------------
function fillDispatchDetails(id) {
    const item = inventory.find(i => i.id === Number(id));
    if (!item) return;
    document.getElementById('dispatchInventoryId').value = item.id;
    document.getElementById('dispatchAvailableQty').textContent = item.quantityOnHand;
    document.getElementById('dispatchCurrentLocation').textContent = item.warehouseLocation;
    document.getElementById('dispatchItemDetails').classList.remove('hidden');
}

document.getElementById('openDispatchModalBtn').addEventListener('click', () => {
    document.getElementById('dispatchForm').reset();
    document.getElementById('dispatchFormError').classList.add('hidden');
    document.getElementById('dispatchItemDetails').classList.add('hidden');
    populateItemSelects();
    openModal('dispatchModal');
});

document.getElementById('dispatchItemSelect').addEventListener('change', e => fillDispatchDetails(e.target.value));

document.getElementById('dispatchForm').addEventListener('submit', async e => {
    e.preventDefault();
    const inventoryId = document.getElementById('dispatchInventoryId').value || document.getElementById('dispatchItemSelect').value;
    const dispatchQuantity = document.getElementById('dispatchQuantity').value;
    const shipmentId = document.getElementById('dispatchShipmentId').value;
    const errEl = document.getElementById('dispatchFormError');

    if (!inventoryId || !dispatchQuantity) {
        errEl.textContent = 'Please select an item and enter a dispatch quantity.';
        errEl.classList.remove('hidden');
        return;
    }
    errEl.classList.add('hidden');

    closeModal('dispatchModal');
    await dispatchStock(inventoryId, dispatchQuantity, shipmentId);
});

// ---------------------------------------------------------------------
// Table row actions: Adjust / Dispatch shortcuts
// ---------------------------------------------------------------------
document.getElementById('inventoryTableBody').addEventListener('click', e => {
    const btn = e.target.closest('[data-action]');
    if (!btn) return;
    const id = btn.getAttribute('data-id');
    const action = btn.getAttribute('data-action');

    populateItemSelects();

    if (action === 'adjust') {
        document.getElementById('adjustForm').reset();
        document.getElementById('adjustFormError').classList.add('hidden');
        document.getElementById('adjustItemSelect').value = id;
        fillAdjustDetails(id);
        openModal('adjustModal');
    } else if (action === 'dispatch') {
        document.getElementById('dispatchForm').reset();
        document.getElementById('dispatchFormError').classList.add('hidden');
        document.getElementById('dispatchItemSelect').value = id;
        fillDispatchDetails(id);
        openModal('dispatchModal');
    }
});

// ---------------------------------------------------------------------
// Alerts: bell + Check Alerts button
// ---------------------------------------------------------------------
async function loadAndShowAlerts() {
    const data = await fetchNotifications();
    renderAlerts(data);
    document.getElementById('alertsDrawer').classList.remove('hidden');
}

document.getElementById('checkAlertsBtn').addEventListener('click', loadAndShowAlerts);
document.getElementById('alertsBellBtn').addEventListener('click', loadAndShowAlerts);

// ---------------------------------------------------------------------
// Initial load
// ---------------------------------------------------------------------
(async function init() {
    await fetchInventory('');
    const notifications = await fetchNotifications();
    renderAlerts(notifications);
    document.getElementById('lastUpdated').textContent = 'Updated ' + new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
})();