<%@ page contentType="text/html;charset=UTF-8" language="java" isELIgnored="true" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Warehouse Dashboard - Global Trade</title>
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
    </style>
</head>
<body class="min-h-screen bg-[#0f1115]">

<!-- Top nav -->
<header class="border-b border-white/10 sticky top-0 bg-[#0f1115]/90 backdrop-blur z-30">
    <div class="max-w-7xl mx-auto px-6 py-4 flex items-center justify-between">
        <div class="flex items-center gap-3">
            <a href="/home" class="inline-flex items-center justify-center w-9 h-9 rounded-lg bg-[#7c5cff]">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-4.5 h-4.5 text-white" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <circle cx="12" cy="12" r="10"/><line x1="2" y1="12" x2="22" y2="12"/>
                    <path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"/>
                </svg>
            </a>
            <div>
                <p class="display-font text-sm font-semibold text-white leading-tight">Global Trade</p>
                <p class="text-xs text-gray-500 leading-tight">Warehouse Manager Dashboard</p>
            </div>
        </div>
        <div class="flex items-center gap-4">
            <button id="alertsBellBtn" class="relative text-gray-400 hover:text-white transition">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M18 8a6 6 0 10-12 0c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 01-3.46 0"/></svg>
                <span id="alertsBadge" class="hidden absolute -top-1.5 -right-1.5 bg-red-500 text-white text-[10px] font-semibold rounded-full min-w-[16px] h-4 px-1 flex items-center justify-center"></span>
            </button>
            <span id="lastUpdated" class="text-xs text-gray-500 hidden sm:block"></span>
            <a href="/login" class="text-sm text-gray-400 hover:text-white transition">Sign Out</a>
        </div>
    </div>
</header>

<main class="max-w-7xl mx-auto px-6 py-8">

    <!-- Alerts drawer -->
    <div id="alertsDrawer" class="hidden mb-6 bg-amber-500/5 border border-amber-500/20 rounded-2xl p-5">
        <div class="flex items-center justify-between mb-4">
            <div class="flex items-center gap-2">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4 text-amber-400" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/></svg>
                <h3 class="display-font text-sm font-semibold text-white">Low-Stock Reorder Alerts</h3>
            </div>
            <button data-close="alertsDrawer" class="text-gray-500 hover:text-white transition">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
            </button>
        </div>
        <div id="alertsList" class="space-y-2"></div>
    </div>

    <!-- Metrics bar -->
    <div id="statsGrid" class="grid grid-cols-2 sm:grid-cols-4 gap-4 mb-6"></div>

    <!-- Action bar -->
    <div class="flex flex-col sm:flex-row flex-wrap gap-3 mb-8">
        <button id="openIntakeModalBtn" class="inline-flex items-center justify-center gap-2 bg-[#7c5cff] hover:bg-[#6b4cf5] text-white text-sm font-semibold rounded-lg px-4 py-2.5 transition active:scale-[0.98]">
            <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg>
            Inbound Intake
        </button>
        <button id="openAdjustModalBtn" class="inline-flex items-center justify-center gap-2 bg-[#171a21] hover:bg-white/5 border border-white/10 text-gray-200 text-sm font-semibold rounded-lg px-4 py-2.5 transition active:scale-[0.98]">
            <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4 text-sky-400" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 21v-7M4 10V3M12 21v-11M12 6V3M20 21v-5M20 12V3"/><path d="M1 14h6M9 8h6M17 16h6"/></svg>
            Adjust Stock
        </button>
        <button id="openDispatchModalBtn" class="inline-flex items-center justify-center gap-2 bg-[#171a21] hover:bg-white/5 border border-white/10 text-gray-200 text-sm font-semibold rounded-lg px-4 py-2.5 transition active:scale-[0.98]">
            <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4 text-emerald-400" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M16 3h5v5M21 3l-7 7M21 14v5a2 2 0 01-2 2H5a2 2 0 01-2-2V5a2 2 0 012-2h5"/></svg>
            Dispatch Stock
        </button>
        <button id="checkAlertsBtn" class="inline-flex items-center justify-center gap-2 bg-[#171a21] hover:bg-white/5 border border-white/10 text-gray-200 text-sm font-semibold rounded-lg px-4 py-2.5 transition active:scale-[0.98]">
            <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4 text-amber-400" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M18 8a6 6 0 10-12 0c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 01-3.46 0"/></svg>
            Check Alerts
        </button>
    </div>

    <!-- Toolbar: location filter -->
    <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 mb-5">
        <h2 class="display-font text-base font-semibold text-white">Inventory</h2>
        <div class="relative w-full sm:w-64">
            <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4 text-gray-500 absolute left-3 top-1/2 -translate-y-1/2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 10c0 6-9 12-9 12s-9-6-9-12a9 9 0 1118 0z"/><circle cx="12" cy="10" r="3"/></svg>
            <input id="locationFilterInput" type="text" placeholder="Filter by location (e.g. ZONE-A)" class="w-full bg-[#171a21] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg pl-9 pr-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
        </div>
    </div>

    <!-- Data table -->
    <div class="bg-[#171a21] border border-white/10 rounded-2xl overflow-hidden">
        <div class="max-h-[440px] overflow-y-auto">
            <table class="w-full text-sm text-left border-collapse">
                <thead class="sticky top-0 bg-[#1c2029] z-10">
                <tr class="text-gray-400 text-xs uppercase tracking-wide">
                    <th class="px-5 py-3.5 font-medium">ID</th>
                    <th class="px-5 py-3.5 font-medium">SKU</th>
                    <th class="px-5 py-3.5 font-medium">Name</th>
                    <th class="px-5 py-3.5 font-medium">Location</th>
                    <th class="px-5 py-3.5 font-medium">On-Hand</th>
                    <th class="px-5 py-3.5 font-medium">Threshold</th>
                    <th class="px-5 py-3.5 font-medium">Status</th>
                    <th class="px-5 py-3.5 font-medium text-right">Actions</th>
                </tr>
                </thead>
                <tbody id="inventoryTableBody" class="divide-y divide-white/5"></tbody>
            </table>
        </div>
        <div id="inventoryEmptyState" class="hidden text-center py-10 text-sm text-gray-500">No inventory items match this filter.</div>
    </div>

</main>

<!-- ============ INBOUND INTAKE MODAL ============ -->
<div id="intakeModal" class="hidden fixed inset-0 z-50 flex items-center justify-center px-4">
    <div class="absolute inset-0 bg-black/60 backdrop-blur-sm" data-close="intakeModal"></div>
    <div class="relative w-full max-w-md bg-[#171a21] border border-white/10 rounded-2xl p-6 sm:p-7 shadow-xl">
        <div class="flex items-center justify-between mb-5">
            <h2 class="display-font text-lg font-semibold text-white">Inbound Stock Intake</h2>
            <button type="button" data-close="intakeModal" class="text-gray-500 hover:text-white transition">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
            </button>
        </div>

        <form id="intakeForm">
            <div class="mb-4">
                <label for="intakeSku" class="block text-sm font-medium text-gray-300 mb-1.5">Item SKU</label>
                <input type="text" id="intakeSku" name="itemSku" required placeholder="e.g. SKU-ELEC-001" class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent mono">
            </div>
            <div class="mb-4">
                <label for="intakeName" class="block text-sm font-medium text-gray-300 mb-1.5">Item Name</label>
                <input type="text" id="intakeName" name="itemName" required placeholder="e.g. Smart Inverter 5kW" class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
            </div>
            <div class="grid grid-cols-2 gap-3 mb-4">
                <div>
                    <label for="intakeQty" class="block text-sm font-medium text-gray-300 mb-1.5">Received Qty</label>
                    <input type="number" id="intakeQty" name="receivedQuantity" required min="1" placeholder="25" class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
                </div>
                <div>
                    <label for="intakeThreshold" class="block text-sm font-medium text-gray-300 mb-1.5">Reorder Threshold</label>
                    <input type="number" id="intakeThreshold" name="reorderThreshold" required min="0" placeholder="10" class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
                </div>
            </div>
            <div class="mb-4">
                <label for="intakeLocation" class="block text-sm font-medium text-gray-300 mb-1.5">Warehouse Location</label>
                <input type="text" id="intakeLocation" name="warehouseLocation" required placeholder="e.g. ZONE-A-BIN-01" class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent mono">
            </div>
            <div class="mb-6">
                <label class="flex items-center gap-2 text-sm text-gray-300 select-none cursor-pointer">
                    <input type="checkbox" id="intakeDamaged" name="isDamaged" class="w-3.5 h-3.5 rounded bg-[#0f1115] border-white/20 text-red-500 focus:ring-red-500 focus:ring-offset-0">
                    Mark as damaged (will reject this intake)
                </label>
            </div>

            <div id="intakeFormError" class="hidden mb-4 text-sm text-red-400 bg-red-500/10 border border-red-500/20 rounded-lg px-3 py-2"></div>

            <div class="flex gap-3">
                <button type="button" data-close="intakeModal" class="flex-1 bg-[#0f1115] hover:bg-white/5 border border-white/10 text-gray-300 text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">Cancel</button>
                <button type="submit" class="flex-1 bg-[#7c5cff] hover:bg-[#6b4cf5] text-white text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">Submit Intake</button>
            </div>
        </form>
    </div>
</div>

<!-- ============ ADJUST STOCK MODAL ============ -->
<div id="adjustModal" class="hidden fixed inset-0 z-50 flex items-center justify-center px-4">
    <div class="absolute inset-0 bg-black/60 backdrop-blur-sm" data-close="adjustModal"></div>
    <div class="relative w-full max-w-sm bg-[#171a21] border border-white/10 rounded-2xl p-6 sm:p-7 shadow-xl">
        <div class="flex items-center justify-between mb-5">
            <h2 class="display-font text-lg font-semibold text-white">Adjust Stock Level</h2>
            <button type="button" data-close="adjustModal" class="text-gray-500 hover:text-white transition">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
            </button>
        </div>
        <form id="adjustForm">
            <input type="hidden" id="adjustInventoryId" name="inventoryId">

            <div class="mb-4">
                <label for="adjustItemSelect" class="block text-sm font-medium text-gray-300 mb-1.5">Select Item</label>
                <select id="adjustItemSelect" required class="w-full bg-[#0f1115] border border-white/10 text-white text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
                    <option value="" disabled selected>Select an inventory item</option>
                </select>
            </div>

            <div id="adjustItemDetails" class="hidden mb-4 bg-[#0f1115] border border-white/10 rounded-lg px-3.5 py-3 space-y-1">
                <div class="flex items-center justify-between text-sm"><span class="text-gray-500">Current On-Hand</span><span id="adjustCurrentQty" class="text-white font-medium mono"></span></div>
                <div class="flex items-center justify-between text-sm"><span class="text-gray-500">Location</span><span id="adjustCurrentLocation" class="text-white font-medium mono"></span></div>
            </div>

            <div class="mb-6">
                <label for="adjustQuantity" class="block text-sm font-medium text-gray-300 mb-1.5">Adjustment Quantity</label>
                <input type="number" id="adjustQuantity" name="adjustmentQuantity" required placeholder="e.g. -5 or 10" class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
                <p class="text-xs text-gray-500 mt-1.5">Use a positive number to add stock, negative to deduct.</p>
            </div>

            <div id="adjustFormError" class="hidden mb-4 text-sm text-red-400 bg-red-500/10 border border-red-500/20 rounded-lg px-3 py-2"></div>

            <div class="flex gap-3">
                <button type="button" data-close="adjustModal" class="flex-1 bg-[#0f1115] hover:bg-white/5 border border-white/10 text-gray-300 text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">Cancel</button>
                <button type="submit" class="flex-1 bg-[#7c5cff] hover:bg-[#6b4cf5] text-white text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">Save Adjustment</button>
            </div>
        </form>
    </div>
</div>

<!-- ============ DISPATCH STOCK MODAL ============ -->
<div id="dispatchModal" class="hidden fixed inset-0 z-50 flex items-center justify-center px-4">
    <div class="absolute inset-0 bg-black/60 backdrop-blur-sm" data-close="dispatchModal"></div>
    <div class="relative w-full max-w-sm bg-[#171a21] border border-white/10 rounded-2xl p-6 sm:p-7 shadow-xl">
        <div class="flex items-center justify-between mb-5">
            <h2 class="display-font text-lg font-semibold text-white">Dispatch Stock</h2>
            <button type="button" data-close="dispatchModal" class="text-gray-500 hover:text-white transition">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
            </button>
        </div>
        <form id="dispatchForm">
            <input type="hidden" id="dispatchInventoryId" name="inventoryId">

            <div class="mb-4">
                <label for="dispatchItemSelect" class="block text-sm font-medium text-gray-300 mb-1.5">Select Item</label>
                <select id="dispatchItemSelect" required class="w-full bg-[#0f1115] border border-white/10 text-white text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
                    <option value="" disabled selected>Select an inventory item</option>
                </select>
            </div>

            <div id="dispatchItemDetails" class="hidden mb-4 bg-[#0f1115] border border-white/10 rounded-lg px-3.5 py-3 space-y-1">
                <div class="flex items-center justify-between text-sm"><span class="text-gray-500">Available On-Hand</span><span id="dispatchAvailableQty" class="text-white font-medium mono"></span></div>
                <div class="flex items-center justify-between text-sm"><span class="text-gray-500">Location</span><span id="dispatchCurrentLocation" class="text-white font-medium mono"></span></div>
            </div>

            <div class="mb-4">
                <label for="dispatchQuantity" class="block text-sm font-medium text-gray-300 mb-1.5">Dispatch Quantity</label>
                <input type="number" id="dispatchQuantity" name="dispatchQuantity" required min="1" placeholder="e.g. 10" class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
            </div>

            <div class="mb-6">
                <label for="dispatchShipmentId" class="block text-sm font-medium text-gray-300 mb-1.5">Shipment ID <span class="text-gray-500 font-normal">(optional)</span></label>
                <input type="number" id="dispatchShipmentId" name="shipmentId" min="1" placeholder="e.g. 101" class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
            </div>

            <div id="dispatchFormError" class="hidden mb-4 text-sm text-red-400 bg-red-500/10 border border-red-500/20 rounded-lg px-3 py-2"></div>

            <div class="flex gap-3">
                <button type="button" data-close="dispatchModal" class="flex-1 bg-[#0f1115] hover:bg-white/5 border border-white/10 text-gray-300 text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">Cancel</button>
                <button type="submit" class="flex-1 bg-[#7c5cff] hover:bg-[#6b4cf5] text-white text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">Confirm Dispatch</button>
            </div>
        </form>
    </div>
</div>

<!-- Toast -->
<div id="toast" class="hidden fixed bottom-6 right-6 z-[60] max-w-sm bg-[#171a21] border border-white/10 text-sm rounded-lg px-4 py-3 shadow-xl transition-all"></div>

<script src="http://localhost:8080/global-trade/assets/js/warehouse-dashboard.js"></script>

</body>
</html>
