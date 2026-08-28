const baseUrl = "http://localhost:8080/global-trade";

window.onload = () => {
    fetchAllVendors();
    loadShipments();
    loadShipmentStatuses();
}

let shipmentsMap = new Map();

function openModal(id) {
    document.getElementById(id).classList.remove('hidden');
}

function closeModal(id) {
    document.getElementById(id).classList.add('hidden');
}

document.addEventListener('keydown', e => {
    if (e.key === 'Escape') {
        ['createModal', 'statusModal', 'routeModal', 'logModal'].forEach(closeModal);
    }
});

document.querySelectorAll('[data-close]').forEach(el => {
    el.addEventListener('click', () => closeModal(el.getAttribute('data-close')));
});

const fetchAllVendors = async () => {
    try {
        const res = await fetch(baseUrl + "/api/vendor/all", {
            method: "GET",
            headers: {
                "Content-Type": "application/json"
            },
            credentials: "same-origin"
        });
        if (!res.ok) {
            throw new Error(`Failed to load vendors: ${res.status} ${res.statusText}`);
        }

        const vendors = await res.json();
        const vendorSelect = document.getElementById("vendorSelect");
        if (!vendorSelect) return;

        vendorSelect.innerHTML = '<option value="" disabled selected>Select a vendor</option>';

        if (vendors.length === 0) {
            vendorSelect.innerHTML += '<option value="" disabled>No vendors found</option>';
            return;
        }

        vendors.forEach(vendor => {
            const option = document.createElement('option');
            option.value = vendor.vendorId || vendor.companyName;
            option.textContent = `${vendor.companyName} - ${vendor.countryCode}`;
            vendorSelect.appendChild(option)
        });
    } catch (e) {
        console.error("Error fetching vendors: " + e)
    }
}

document.getElementById('createShipmentForm').addEventListener('submit', async function (e) {
    e.preventDefault();

    const payload = {
        vendorId: document.getElementById('vendorSelect').value,
        originCountry: document.getElementById('originCountry').value,
        destinationCountry: document.getElementById('destinationCountry').value,
        estimateDelivery: document.getElementById('estimateDelivery').value
    };

    const res = await fetch(`${baseUrl}/api/shipment/create`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify(payload)
    });
    if (!res.ok) {
        throw new Error(`Failed to create the shipment: ${res.status} ${res.statusText}`);
    }
    const shipment = await res.json();
    if (!shipment) return;

    showToast('Shipment created Successfully');

    shipmentsMap.set(shipment.id, shipment);
    renderStats();
    renderTable();

    closeModal('createModal');
});


// load shipments
const loadShipments = async () => {
    try {
        const res = await fetch(`${baseUrl}/api/shipment/tracking`, {
            method: "GET",
            headers: {
                "Content-Type": "application/json"
            },
            credentials: "same-origin"
        });
        if (!res.ok) {
            throw new Error(`Failed to load shipments: ${res.status} ${res.statusText}`);
        }
        const shipments = await res.json();
        if (!shipments) return;

        shipmentsMap.clear();
        shipments.forEach(shipment => shipmentsMap.set(shipment.id, shipment));

        renderStats();
        renderTable();
    } catch (e) {
        throw new Error('Error occurred while loading shipments: ', e);
    }
}

const statusStyles = {
    CREATED: {label: 'Created', badge: 'bg-gray-500/10 text-gray-300 border-gray-500/20'},
    DISPATCHED: {label: 'Dispatched', badge: 'bg-sky-500/10 text-sky-400 border-sky-500/20'},
    IN_TRANSIT: {label: 'In Transit', badge: 'bg-[#7c5cff]/10 text-[#9b8bff] border-[#7c5cff]/20'},
    PORT_OF_ENTRY: {label: 'Port of Entry', badge: 'bg-cyan-500/10 text-cyan-400 border-cyan-500/20'},
    CUSTOMS_CLEARED: {label: 'Customs Cleared', badge: 'bg-teal-500/10 text-teal-400 border-teal-500/20'},
    CUSTOMS_HOLD: {label: 'Customs Hold', badge: 'bg-orange-500/10 text-orange-400 border-orange-500/20'},
    DELIVERED: {label: 'Delivered', badge: 'bg-emerald-500/10 text-emerald-400 border-emerald-500/20'},
    DELAYED: {label: 'Delayed', badge: 'bg-red-500/10 text-red-400 border-red-500/20'},
    CANCELLED: {label: 'Cancelled', badge: 'bg-slate-500/10 text-slate-400 border-slate-500/20'},
    ACKNOWLEDGED: {label: 'Acknowledged', badge: 'bg-indigo-500/10 text-indigo-400 border-indigo-500/20'},
};


// Stat cards
function renderStats() {
    const all = [...shipmentsMap.values()];

    const active = all.filter(s => !['DELIVERED', 'CANCELLED'].includes(s.shipmentStatus.name)).length;
    const inTransit = all.filter(s => s.shipmentStatus.name === 'IN_TRANSIT').length;
    const atCustoms = all.filter(s => ['PORT_OF_ENTRY', 'CUSTOMS_CLEARED', 'CUSTOMS_HOLD'].includes(s.shipmentStatus.name)).length;
    const delayed = all.filter(s => s.shipmentStatus.name === 'DELAYED').length;

    const cards = [
        {label: 'Active', value: active, color: 'text-white', icon: 'M13 2L3 14h9l-1 8 10-12h-9l1-8z'},
        {label: 'In Transit', value: inTransit, color: 'text-[#9b8bff]', icon: 'M1 3h15v13H1zM16 8h4l3 3v5h-7V8zM5.5 21.5a2.5 2.5 0 100-5 2.5 2.5 0 000 5zM18.5 21.5a2.5 2.5 0 100-5 2.5 2.5 0 000 5z'},
        {label: 'At Customs', value: atCustoms, color: 'text-amber-400', icon: 'M9 12l2 2 4-4M21 12a9 9 0 11-9-9c1.5 0 2.9.37 4.14 1.02'},
        {label: 'Delayed (ETA)', value: delayed, color: 'text-red-400', icon: 'M12 8v4l3 3M12 21a9 9 0 100-18 9 9 0 000 18z'}
    ];

    const statsGrid = document.getElementById('statsGrid');
    if (!statsGrid) return;

    statsGrid.innerHTML = cards.map(c => `
      <div class="bg-[#171a21] border border-white/10 rounded-2xl p-5">
        <div class="flex items-center justify-between mb-3">
          <p class="text-xs text-gray-500 uppercase tracking-wide">${c.label}</p>
          <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4 ${c.color}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="${c.icon}"/></svg>
        </div>
        <p class="display-font text-2xl font-semibold ${c.color}">${c.value}</p>
      </div>
    `).join('');
}

const loadShipmentsToTable = (shipment) => {
    const tableBody = document.getElementById('shipmentTableBody');
    const status = statusStyles[shipment.shipmentStatus.name] || statusStyles.CREATED;
    tableBody.innerHTML += `
        <tr class="hover:bg-white/[0.03] cursor-pointer transition" data-row-id="${shipment.id}">
          <td class="px-5 py-4 mono text-white text-sm">${shipment.trackingNo}</td>
          <td class="px-5 py-4 text-gray-300 text-sm">${shipment.vendor.companyName}</td>
          <td class="px-5 py-4 text-gray-300 text-sm">${shipment.originCountry}</td>
          <td class="px-5 py-4 text-gray-300 text-sm">${shipment.destinationCountry}</td>
          <td class="px-5 py-4">
            <span class="inline-flex items-center text-xs font-medium px-2.5 py-1 rounded-full border ${status.badge}">${status.label}</span>
          </td>
          <td class="px-5 py-4 text-gray-300 text-sm">${formatDate(shipment.estimateDelivery)}</td>
          <td class="px-5 py-4">
            <div class="flex items-center justify-end gap-2">
              <button id="update-status-btn" data-action="status" data-id="${shipment.id}" class="text-xs text-gray-400 hover:text-[#9b8bff] border border-white/10 hover:border-[#7c5cff]/40 rounded-md px-2.5 py-1.5 transition" onclick="openModal('statusModal')">Update Status</button>
              <button id="update-route-btn" data-action="route" data-id="${shipment.id}" class="text-xs text-gray-400 hover:text-[#9b8bff] border border-white/10 hover:border-[#7c5cff]/40 rounded-md px-2.5 py-1.5 transition" onclick="openModal('routeModal')">Update Route</button>
            </div>
          </td>
        </tr>
      `
}

let selectedShipment;
document.getElementById('shipmentTableBody').onclick = (e) => {
    const actionBtn = e.target.closest('[data-action]');
    if (actionBtn) {
        const id = actionBtn.getAttribute('data-id');
        const shipment = shipmentsMap.get(parseInt(id));
        selectedShipment = shipment;
        const action = actionBtn.getAttribute('data-action');

        if (action === 'status') {
            document.getElementById('statusShipmentId').value = id;
            document.getElementById('statusTrackingLabel').textContent = shipment.trackingNo;
            document.getElementById('statusSelect').value = shipment.status;
            //openModal('statusModal');
        } else if (action === 'route') {
            document.getElementById('routeShipmentId').value = id;
            document.getElementById('routeTrackingLabel').textContent = shipment.trackingNo;
            document.getElementById('routeDestinationInput').value = shipment.destinationCountry;
            document.getElementById('routeEtaInput').value = shipment.estimateDelivery;
            //openModal('routeModal');
        }
        return;
    }

    // const row = e.target.closest('[data-row-id]');
    // if (row) {
    //     const id = row.getAttribute('data-row-id');
    //     document.getElementById('logTrackingLabel').textContent = id;
    //     document.getElementById('logTimeline').innerHTML = '<p class="text-sm text-gray-500">Loading...</p>';
    //     openModal('logModal');
    //     const logs = await fetchAuditLog(id);
    //     document.getElementById('logTimeline').innerHTML = logs.map(l => `
    //     <div class="flex gap-3">
    //       <div class="flex flex-col items-center pt-1">
    //         <span class="w-2 h-2 rounded-full bg-[#7c5cff]"></span>
    //         <span class="w-px flex-1 bg-white/10"></span>
    //       </div>
    //       <div class="pb-1">
    //         <p class="text-sm text-white font-medium">${l.event.replace(/_/g, ' ')}</p>
    //         <p class="text-xs text-gray-500 mono mt-0.5">${l.time}</p>
    //         <p class="text-xs text-gray-400 mt-0.5">${l.location}</p>
    //       </div>
    //     </div>
    //   `).join('');
    // }
}

const loadShipmentStatuses = async () => {
    try {
        const res = await fetch(baseUrl + "/api/shipment/status/all", {
            method: "GET",
            headers: {
                "Content-Type": "application/json"
            },
            credentials: "same-origin"
        });
        if (!res.ok) {
            throw new Error(`Failed to load vendors: ${res.status} ${res.statusText}`);
        }

        const shipmentStatuses = await res.json();
        const statusSelect = document.getElementById("statusSelect");
        if (!statusSelect) return;

        statusSelect.innerHTML = '<option value="" disabled selected>Select a shipment status</option>';

        if (shipmentStatuses.length === 0) {
            shipmentStatuses.innerHTML += '<option value="" disabled>No shipment status found</option>';
            return;
        }

        shipmentStatuses.forEach(shipment => {
            const option = document.createElement('option');
            option.value = shipment.id;
            option.textContent = shipment.name;
            statusSelect.appendChild(option)
        });
    } catch (e) {
        console.error("Error fetching vendors: " + e)
    }
}

document.getElementById('updateStatusForm').addEventListener('submit', async (e) => {
    e.preventDefault();
    if (!selectedShipment) return;

    const payload = {
        shipmentStatusId: document.getElementById('statusSelect').value,
        location: document.getElementById('currentLocationInput').value
    }

    try {
        const shipmentId = parseInt(selectedShipment.id);
        const res = await fetch(`${baseUrl}/api/shipment/${shipmentId}/status`, {
            method: "PUT",
            headers: {
                "Content-Type": "application/json"
            },
            body: JSON.stringify(payload)
        });
        if (!res.ok) {
            throw new Error(`Failed to update shipment status: ${res.status} ${res.statusText}`);
        }
        const updatedShipment = await res.json();
        if (!updatedShipment) return;

        closeModal('statusModal')

        showToast('Shipment status updated Successfully');
        loadShipments();

    } catch (e) {
        throw new Error('Error occurred while updating the status', e);
    }
});


document.getElementById('updateRouteForm').addEventListener('submit', async (e) => {
    e.preventDefault();
    if (!selectedShipment) return;

    const payload = {
        destinationCountry: document.getElementById('routeDestinationInput').value,
        estimateDelivery: document.getElementById('routeEtaInput').value,
        currentLocation: document.getElementById('routeCurrentLocationInput').value
    }

    try {
        const shipmentId = parseInt(selectedShipment.id);
        const res = await fetch(`${baseUrl}/api/shipment/${shipmentId}/route`, {
            method: "PUT",
            headers: {
                "Content-Type": "application/json"
            },
            body: JSON.stringify(payload)
        });
        if (!res.ok) {
            showToast(`Failed to update the route`);
            throw new Error(`Failed to update the route: ${res.status} ${res.statusText}`);
        }
        const updatedShipment = await res.json();
        if (!updatedShipment) return;
        closeModal('routeModal');
        showToast('Route updated successfully!');
        loadShipments();
    } catch (e) {
        showToast('Failed to update route');
        throw new Error('Error occurred while updating the route. ', e);
    }
})

const clearTableRows = () => {
    const tableBody = document.getElementById('shipmentTableBody');
    tableBody.innerHTML = '';
}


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

function showToast(message) {
    const toast = document.getElementById('toast');
    toast.textContent = message;
    toast.classList.remove('hidden');
    clearTimeout(showToast._t);
    showToast._t = setTimeout(() => toast.classList.add('hidden'), 2500);
}

// ---------------------------------------------------------------------
// Filtering: status select + tracking-no search input
// ---------------------------------------------------------------------
let activeFilters = {
    status: 'ALL',
    search: ''
}

document.getElementById('statusFilter').addEventListener('change', e => {
    activeFilters.status = e.target.value;
    renderTable();
});

document.getElementById('searchInput').addEventListener('input', e => {
    activeFilters.search = e.target.value.trim().toLowerCase();
    renderTable();
});

function getFilteredShipments() {
    return [...shipmentsMap.values()].filter(s => {
        const matchesStatus = activeFilters.status === 'ALL' || s.shipmentStatus.name === activeFilters.status;
        const matchesSearch = !activeFilters.search || s.trackingNo.toLowerCase().includes(activeFilters.search);
        return matchesStatus && matchesSearch;
    });
}

function renderTable() {
    const filtered = getFilteredShipments();
    const emptyState = document.getElementById('emptyState');

    clearTableRows();

    if (filtered.length === 0) {
        if (emptyState) emptyState.classList.remove('hidden');
        return;
    }
    if (emptyState) emptyState.classList.add('hidden');

    filtered.forEach(shipment => loadShipmentsToTable(shipment));
}