<%@ page contentType="text/html;charset=UTF-8" language="java" isELIgnored="true" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Vendor Dashboard - Global Trade</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@500;600;700&family=Inter:wght@400;500;600&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; }
        .display-font { font-family: 'Space Grotesk', sans-serif; }
        .mono { font-family: 'JetBrains Mono', monospace; }
        ::-webkit-scrollbar { width: 8px; height: 8px; }
        ::-webkit-scrollbar-track { background: transparent; }
        ::-webkit-scrollbar-thumb { background: #2a2e38; border-radius: 999px; }
        ::-webkit-scrollbar-thumb:hover { background: #3a3f4c; }
        .tab-btn.active { color: #fff; border-color: #7c5cff; }
        .spinner { border: 2px solid rgba(255,255,255,0.25); border-top-color: #fff; border-radius: 9999px; width: 14px; height: 14px; animation: spin 0.6s linear infinite; display: inline-block; }
        @keyframes spin { to { transform: rotate(360deg); } }
    </style>
</head>
<body class="min-h-screen bg-[#0f1115]">

<!-- Top nav -->
<header class="border-b border-white/10 sticky top-0 bg-[#0f1115]/90 backdrop-blur z-30">
    <div class="max-w-7xl mx-auto px-6 py-4 flex items-center justify-between gap-4">
        <div class="flex items-center gap-3">
            <a href="/home" class="inline-flex items-center justify-center w-9 h-9 rounded-lg bg-[#7c5cff] shrink-0">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-4.5 h-4.5 text-white" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <circle cx="12" cy="12" r="10"/><line x1="2" y1="12" x2="22" y2="12"/>
                    <path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"/>
                </svg>
            </a>
            <div class="hidden sm:block">
                <p class="display-font text-sm font-semibold text-white leading-tight">Global Trade</p>
                <p class="text-xs text-gray-500 leading-tight">Vendor Portal</p>
            </div>
        </div>

        <div class="flex items-center gap-3 flex-1 justify-end">
            <select id="vendorSwitcher" class="bg-[#171a21] border border-white/10 text-gray-300 text-xs sm:text-sm rounded-lg px-3 py-2 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent max-w-[160px] sm:max-w-xs">
                <option value="">Loading vendors...</option>
            </select>
            <span id="lastUpdated" class="text-xs text-gray-500 hidden md:block"></span>
            <a href="/login" class="text-sm text-gray-400 hover:text-white transition">Sign Out</a>
        </div>
    </div>
</header>

<main class="max-w-7xl mx-auto px-6 py-8">

    <!-- KPI cards -->
    <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 mb-8">

        <div class="bg-[#171a21] border border-white/10 rounded-2xl p-5">
            <p class="text-xs text-gray-500 uppercase tracking-wide mb-3">Overall Rating</p>
            <div class="flex items-end gap-2 mb-2">
                <p id="ratingValue" class="display-font text-2xl font-semibold text-white">-</p>
                <p class="text-xs text-gray-500 mb-1">/ 5.00</p>
            </div>
            <div id="ratingStars" class="flex items-center gap-0.5"></div>
        </div>

        <div class="bg-[#171a21] border border-white/10 rounded-2xl p-5">
            <p class="text-xs text-gray-500 uppercase tracking-wide mb-3">On-Time Delivery Rate</p>
            <p id="onTimeValue" class="display-font text-2xl font-semibold text-emerald-400 mb-2">-</p>
            <div class="w-full h-1.5 bg-white/5 rounded-full overflow-hidden">
                <div id="onTimeBar" class="h-full bg-emerald-400 rounded-full transition-all" style="width:0%"></div>
            </div>
        </div>

        <div class="bg-[#171a21] border border-white/10 rounded-2xl p-5">
            <p class="text-xs text-gray-500 uppercase tracking-wide mb-3">Quality &amp; Compliance</p>
            <p id="qualityValue" class="display-font text-2xl font-semibold text-[#9b8bff] mb-2">-</p>
            <div class="w-full h-1.5 bg-white/5 rounded-full overflow-hidden">
                <div id="qualityBar" class="h-full bg-[#7c5cff] rounded-full transition-all" style="width:0%"></div>
            </div>
        </div>

        <div class="bg-[#171a21] border border-white/10 rounded-2xl p-5">
            <p class="text-xs text-gray-500 uppercase tracking-wide mb-3">Active Orders</p>
            <p id="activeOrdersValue" class="display-font text-2xl font-semibold text-amber-400">-</p>
            <p class="text-xs text-gray-500 mt-2">Created + Acknowledged</p>
        </div>

    </div>

    <!-- Tabs -->
    <div class="flex items-center gap-6 border-b border-white/10 mb-5">
        <button data-tab="orders" class="tab-btn active text-sm font-medium text-white pb-3 border-b-2 border-[#7c5cff] transition">Purchase Orders &amp; Shipments</button>
        <button data-tab="history" class="tab-btn text-sm font-medium text-gray-500 hover:text-gray-300 pb-3 border-b-2 border-transparent transition">Performance History</button>
    </div>

    <!-- Tab 1: Orders & Shipments -->
    <div id="tabOrders" class="tab-panel">
        <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 mb-5">
            <div class="relative w-full sm:w-64">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4 text-gray-500 absolute left-3 top-1/2 -translate-y-1/2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
                <input id="trackingSearchInput" type="text" placeholder="Search tracking no." class="w-full bg-[#171a21] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg pl-9 pr-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
            </div>
            <select id="statusFilterSelect" class="bg-[#171a21] border border-white/10 text-gray-300 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent w-full sm:w-auto">
                <option value="ALL">Filter by Status: All</option>
                <option value="CREATED">Created</option>
                <option value="ACKNOWLEDGED">Acknowledged</option>
                <option value="DISPATCHED">Dispatched</option>
                <option value="IN_TRANSIT">In Transit</option>
                <option value="PORT_OF_ENTRY">Port of Entry</option>
                <option value="CUSTOMS_CLEARED">Customs Cleared</option>
                <option value="CUSTOMS_HOLD">Customs Hold</option>
                <option value="DELIVERED">Delivered</option>
                <option value="DELAYED">Delayed</option>
                <option value="CANCELLED">Cancelled</option>
            </select>
        </div>

        <div class="bg-[#171a21] border border-white/10 rounded-2xl overflow-hidden">
            <div class="max-h-[460px] overflow-y-auto">
                <table class="w-full text-sm text-left border-collapse">
                    <thead class="sticky top-0 bg-[#1c2029] z-10">
                    <tr class="text-gray-400 text-xs uppercase tracking-wide">
                        <th class="px-5 py-3.5 font-medium">Shipment ID</th>
                        <th class="px-5 py-3.5 font-medium">Tracking No</th>
                        <th class="px-5 py-3.5 font-medium">Route</th>
                        <th class="px-5 py-3.5 font-medium">Est. Delivery</th>
                        <th class="px-5 py-3.5 font-medium">Status</th>
                        <th class="px-5 py-3.5 font-medium">Last Updated</th>
                        <th class="px-5 py-3.5 font-medium text-right">Actions</th>
                    </tr>
                    </thead>
                    <tbody id="ordersTableBody" class="divide-y divide-white/5"></tbody>
                </table>
            </div>
            <div id="ordersEmptyState" class="hidden text-center py-10 text-sm text-gray-500">No orders match your filters.</div>
        </div>
    </div>

    <!-- Tab 2: Performance History -->
    <div id="tabHistory" class="tab-panel hidden">
        <div class="bg-[#171a21] border border-white/10 rounded-2xl overflow-hidden">
            <div class="max-h-[460px] overflow-y-auto">
                <table class="w-full text-sm text-left border-collapse">
                    <thead class="sticky top-0 bg-[#1c2029] z-10">
                    <tr class="text-gray-400 text-xs uppercase tracking-wide">
                        <th class="px-5 py-3.5 font-medium">Evaluation ID</th>
                        <th class="px-5 py-3.5 font-medium">Evaluation Date</th>
                        <th class="px-5 py-3.5 font-medium">On-Time Delivery Rate</th>
                        <th class="px-5 py-3.5 font-medium">Quality Compliance Score</th>
                    </tr>
                    </thead>
                    <tbody id="evaluationsTableBody" class="divide-y divide-white/5"></tbody>
                </table>
            </div>
            <div id="evaluationsEmptyState" class="hidden text-center py-10 text-sm text-gray-500">No evaluation history available.</div>
        </div>
    </div>

</main>

<!-- ============ COMMERCIAL INVOICE UPLOAD MODAL ============ -->
<div id="invoiceModal" class="hidden fixed inset-0 z-50 flex items-center justify-center px-4">
    <div class="absolute inset-0 bg-black/60 backdrop-blur-sm" data-close="invoiceModal"></div>
    <div class="relative w-full max-w-md bg-[#171a21] border border-white/10 rounded-2xl p-6 sm:p-7 shadow-xl">
        <div class="flex items-center justify-between mb-5">
            <h2 class="display-font text-lg font-semibold text-white">Upload Commercial Invoice</h2>
            <button type="button" data-close="invoiceModal" class="text-gray-500 hover:text-white transition">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
            </button>
        </div>

        <form id="invoiceForm">
            <div class="mb-4 bg-[#0f1115] border border-white/10 rounded-lg px-3.5 py-2.5">
                <p class="text-xs text-gray-500">Shipment ID</p>
                <p id="invoiceShipmentIdLabel" class="text-sm text-white mono mt-0.5"></p>
                <input type="hidden" id="invoiceShipmentId" name="shipmentId">
            </div>

            <div class="mb-4">
                <label for="invoiceDocType" class="block text-sm font-medium text-gray-300 mb-1.5">Document Type</label>
                <select id="invoiceDocType" name="documentType" required class="w-full bg-[#0f1115] border border-white/10 text-white text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
                    <option value="COMMERCIAL_INVOICE" selected>Commercial Invoice</option>
                    <option value="PACKING_LIST">Packing List</option>
                    <option value="CERTIFICATE_OF_ORIGIN">Certificate of Origin</option>
                </select>
            </div>

            <div class="mb-6">
                <label for="invoiceExpiration" class="block text-sm font-medium text-gray-300 mb-1.5">Expiration Date</label>
                <input type="date" id="invoiceExpiration" name="expirationDate" required class="w-full bg-[#0f1115] border border-white/10 text-white text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent [color-scheme:dark]">
            </div>

            <div id="invoiceFormError" class="hidden mb-4 text-sm text-red-400 bg-red-500/10 border border-red-500/20 rounded-lg px-3 py-2"></div>

            <div class="flex gap-3">
                <button type="button" data-close="invoiceModal" class="flex-1 bg-[#0f1115] hover:bg-white/5 border border-white/10 text-gray-300 text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">Cancel</button>
                <button type="submit" id="invoiceSubmitBtn" class="flex-1 bg-[#7c5cff] hover:bg-[#6b4cf5] text-white text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98] flex items-center justify-center gap-2">
                    <span class="btn-label">Submit Invoice</span>
                </button>
            </div>
        </form>
    </div>
</div>

<!-- ============ DISPATCH READINESS MODAL ============ -->
<div id="dispatchModal" class="hidden fixed inset-0 z-50 flex items-center justify-center px-4">
    <div class="absolute inset-0 bg-black/60 backdrop-blur-sm" data-close="dispatchModal"></div>
    <div class="relative w-full max-w-md bg-[#171a21] border border-white/10 rounded-2xl p-6 sm:p-7 shadow-xl">
        <div class="flex items-center justify-between mb-5">
            <h2 class="display-font text-lg font-semibold text-white">Dispatch Readiness Declaration</h2>
            <button type="button" data-close="dispatchModal" class="text-gray-500 hover:text-white transition">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
            </button>
        </div>

        <form id="dispatchForm">
            <div class="mb-4 bg-[#0f1115] border border-white/10 rounded-lg px-3.5 py-2.5">
                <p class="text-xs text-gray-500">Shipment ID</p>
                <p id="dispatchShipmentIdLabel" class="text-sm text-white mono mt-0.5"></p>
                <input type="hidden" id="dispatchShipmentId" name="shipmentId">
            </div>

            <div class="mb-6">
                <label for="dispatchNotes" class="block text-sm font-medium text-gray-300 mb-1.5">Notes / Dispatch Remarks</label>
                <textarea id="dispatchNotes" name="notes" rows="4" required placeholder="e.g. Packed in 10 wooden crates, ready at Bay 3" class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent resize-none"></textarea>
            </div>

            <div id="dispatchFormError" class="hidden mb-4 text-sm text-red-400 bg-red-500/10 border border-red-500/20 rounded-lg px-3 py-2"></div>

            <div class="flex gap-3">
                <button type="button" data-close="dispatchModal" class="flex-1 bg-[#0f1115] hover:bg-white/5 border border-white/10 text-gray-300 text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">Cancel</button>
                <button type="submit" id="dispatchSubmitBtn" class="flex-1 bg-[#7c5cff] hover:bg-[#6b4cf5] text-white text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98] flex items-center justify-center gap-2">
                    <span class="btn-label">Confirm Dispatch</span>
                </button>
            </div>
        </form>
    </div>
</div>

<!-- ============ SHIPMENT DETAILS / TRACK MODAL ============ -->
<div id="detailsModal" class="hidden fixed inset-0 z-50 flex items-center justify-center px-4">
    <div class="absolute inset-0 bg-black/60 backdrop-blur-sm" data-close="detailsModal"></div>
    <div class="relative w-full max-w-md bg-[#171a21] border border-white/10 rounded-2xl p-6 sm:p-7 shadow-xl">
        <div class="flex items-center justify-between mb-5">
            <h2 class="display-font text-lg font-semibold text-white">Shipment Details</h2>
            <button type="button" data-close="detailsModal" class="text-gray-500 hover:text-white transition">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
            </button>
        </div>
        <div id="detailsBody" class="space-y-2.5"></div>
        <button type="button" data-close="detailsModal" class="w-full mt-6 bg-[#0f1115] hover:bg-white/5 border border-white/10 text-gray-300 text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">Close</button>
    </div>
</div>

<!-- Toast -->
<div id="toast" class="hidden fixed bottom-6 right-6 z-[60] max-w-sm border text-sm rounded-lg px-4 py-3 shadow-xl transition-all"></div>

<script src="http://localhost:8080/global-trade/assets/js/vendor-dashboard.js"></script>

</body>
</html>
