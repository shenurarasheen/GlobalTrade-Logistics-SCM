<%@ page import="lk.jiat.ee.dto.VendorDTO" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" isELIgnored="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Logistics Dashboard - Global Trade</title>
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
                <p class="display-font text-md font-semibold text-white leading-tight">Global Trade</p>
                <p class="text-xs text-gray-500 leading-tight">Logistics Coordinator Dashboard</p>
            </div>
        </div>
        <div class="flex items-center gap-4">
            <span id="lastUpdated" class="text-xs text-gray-500 hidden sm:block"></span>
            <a href="/login" class="text-sm text-gray-400 hover:text-white transition">Sign Out</a>
        </div>
    </div>
</header>

<main class="max-w-7xl mx-auto px-6 py-8">

    <!-- Stats cards -->
    <div id="statsGrid" class="grid grid-cols-2 sm:grid-cols-4 gap-4 mb-6"></div>

    <!-- Toolbar -->
    <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 mb-5">
        <button id="openCreateModalBtn" class="inline-flex items-center justify-center gap-2 bg-[#7c5cff] hover:bg-[#6b4cf5] text-white text-sm font-semibold rounded-lg px-4 py-2.5 transition active:scale-[0.98] w-full sm:w-auto">
            <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg>
            Create New Shipment
        </button>

        <div class="flex flex-col sm:flex-row gap-3 w-full sm:w-auto">
            <select id="statusFilter" class="bg-[#171a21] border border-white/10 text-gray-300 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
                <option value="ALL">Filter by Status: All</option>
                <option value="CREATED">Created</option>
                <option value="IN_TRANSIT">In Transit</option>
                <option value="AT_CUSTOMS">At Customs</option>
                <option value="DELAYED">Delayed</option>
                <option value="DELIVERED">Delivered</option>
            </select>
            <div class="relative">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4 text-gray-500 absolute left-3 top-1/2 -translate-y-1/2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
                <input id="searchInput" type="text" placeholder="Search tracking no." class="bg-[#171a21] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg pl-9 pr-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent w-full sm:w-56">
            </div>
        </div>
    </div>

    <!-- Table -->
    <div class="bg-[#171a21] border border-white/10 rounded-2xl overflow-hidden">
        <div class="max-h-[420px] overflow-y-auto">
            <table class="w-full text-sm text-left border-collapse">
                <thead class="sticky top-0 bg-[#1c2029] z-10">
                <tr class="text-gray-400 text-xs uppercase tracking-wide">
                    <th class="px-5 py-3.5 font-medium">Tracking No</th>
                    <th class="px-5 py-3.5 font-medium">Vendor</th>
                    <th class="px-5 py-3.5 font-medium">Origin</th>
                    <th class="px-5 py-3.5 font-medium">Destination</th>
                    <th class="px-5 py-3.5 font-medium">Status</th>
                    <th class="px-5 py-3.5 font-medium">Est. Delivery</th>
                    <th class="px-5 py-3.5 font-medium text-right">Actions</th>
                </tr>
                </thead>
                <tbody id="shipmentTableBody" class="divide-y divide-white/5"></tbody>
            </table>
        </div>
        <div id="emptyState" class="hidden text-center py-10 text-sm text-gray-500">No shipments match your filters.</div>
    </div>

    <p class="text-xs text-gray-600 mt-4">Click any row to view its audit timeline.</p>

</main>

<!-- ============ CREATE SHIPMENT MODAL ============ -->
<div id="createModal" class="hidden fixed inset-0 z-50 flex items-center justify-center px-4">
    <div class="absolute inset-0 bg-black/60 backdrop-blur-sm" data-close="createModal"></div>
    <div class="relative w-full max-w-md bg-[#171a21] border border-white/10 rounded-2xl p-6 sm:p-7 shadow-xl">
        <div class="flex items-center justify-between mb-5">
            <h2 class="display-font text-lg font-semibold text-white">Create New Shipment</h2>
            <button type="button" data-close="createModal" class="text-gray-500 hover:text-white transition">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
            </button>
        </div>

        <form method="post" action="<%= request.getContextPath() %>/api/shipment/create" id="createShipmentForm" onclick="openModal('createShipmentForm')">
            <div class="mb-4">
                <label for="vendorSelect" class="block text-sm font-medium text-gray-300 mb-1.5">Vendor</label>
                <select id="vendorSelect" name="vendor" required class="w-full bg-[#0f1115] border border-white/10 text-white text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
                    <%--load vendors here--%>
                </select>
            </div>

            <div class="mb-4">
                <label for="originInput" class="block text-sm font-medium text-gray-300 mb-1.5">Origin Country</label>
                <input type="text" id="originCountry" name="originCountry" required placeholder="e.g. Sri Lanka" class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
            </div>

            <div class="mb-4">
                <label for="destinationInput" class="block text-sm font-medium text-gray-300 mb-1.5">Destination Country</label>
                <input type="text" id="destinationCountry" name="destinationCountry" required placeholder="e.g. Netherlands" class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
            </div>

            <div class="mb-6">
                <label for="etaInput" class="block text-sm font-medium text-gray-300 mb-1.5">Estimated Delivery Date</label>
                <input type="date" id="estimateDelivery" name="eta" required class="w-full bg-[#0f1115] border border-white/10 text-white text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent [color-scheme:dark]">
            </div>

            <div id="createFormError" class="hidden mb-4 text-sm text-red-400 bg-red-500/10 border border-red-500/20 rounded-lg px-3 py-2"></div>

            <div class="flex gap-3">
                <button type="button" data-close="createModal" class="flex-1 bg-[#0f1115] hover:bg-white/5 border border-white/10 text-gray-300 text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">Cancel</button>
                <button id="create-shipment-btn" type="submit" class="flex-1 bg-[#7c5cff] hover:bg-[#6b4cf5] text-white text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">Create Shipment</button>
            </div>
        </form>
    </div>
</div>

<!-- ============ UPDATE STATUS MODAL ============ -->
<div id="statusModal" class="hidden fixed inset-0 z-50 flex items-center justify-center px-4">
    <div class="absolute inset-0 bg-black/60 backdrop-blur-sm" data-close="statusModal"></div>
    <div class="relative w-full max-w-sm bg-[#171a21] border border-white/10 rounded-2xl p-6 sm:p-7 shadow-xl">
        <div class="flex items-center justify-between mb-5">
            <h2 class="display-font text-lg font-semibold text-white">Update Status</h2>
            <button type="button" data-close="statusModal" class="text-gray-500 hover:text-white transition" onclick="closeModal('statusModal')">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
            </button>
        </div>
        <form id="updateStatusForm">
            <input type="hidden" id="statusShipmentId" name="id">
            <p class="text-sm text-gray-400 mb-4">Tracking No: <span id="statusTrackingLabel" class="text-white mono"></span></p>
            <div class="mb-4">
                <label for="statusSelect" class="block text-sm font-medium text-gray-300 mb-1.5">Shipment Status</label>
                <select id="statusSelect" name="status" required class="w-full bg-[#0f1115] border border-white/10 text-white text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
                    <%--load shipment statuses here--%>
                </select>
            </div>
            <div class="mb-6">
                <label for="currentLocationInput" class="block text-sm font-medium text-gray-300 mb-1.5">Current Location</label>
                <input type="text" id="currentLocationInput" name="location" required class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
            </div>
            <div class="flex gap-3">
                <button type="button" data-close="statusModal" class="flex-1 bg-[#0f1115] hover:bg-white/5 border border-white/10 text-gray-300 text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">Cancel</button>
                <button type="submit" id="status-submit-btn" class="flex-1 bg-[#7c5cff] hover:bg-[#6b4cf5] text-white text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">Save Status</button>
            </div>
        </form>
    </div>
</div>

<!-- ============ UPDATE ROUTE MODAL ============ -->
<div id="routeModal" class="hidden fixed inset-0 z-50 flex items-center justify-center px-4">
    <div class="absolute inset-0 bg-black/60 backdrop-blur-sm" data-close="routeModal"></div>
    <div class="relative w-full max-w-sm bg-[#171a21] border border-white/10 rounded-2xl p-6 sm:p-7 shadow-xl">
        <div class="flex items-center justify-between mb-5">
            <h2 class="display-font text-lg font-semibold text-white">Update Route</h2>
            <button type="button" data-close="routeModal" class="text-gray-500 hover:text-white transition" onclick="closeModal('routeModal')">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
            </button>
        </div>
        <form id="updateRouteForm">
            <input type="hidden" id="routeShipmentId" name="id">
            <p class="text-sm text-gray-400 mb-4">Tracking No: <span id="routeTrackingLabel" class="text-white mono"></span></p>
            <div class="mb-4">
                <label for="routeDestinationInput" class="block text-sm font-medium text-gray-300 mb-1.5">Destination Country</label>
                <input type="text" id="routeDestinationInput" name="destination" required class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
            </div>
            <div class="mb-4">
                <label for="routeCurrentLocationInput" class="block text-sm font-medium text-gray-300 mb-1.5">Current Location</label>
                <input type="text" id="routeCurrentLocationInput" name="location" required class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
            </div>
            <div class="mb-6">
                <label for="routeEtaInput" class="block text-sm font-medium text-gray-300 mb-1.5">Estimated Delivery Date</label>
                <input type="date" id="routeEtaInput" name="eta" required class="w-full bg-[#0f1115] border border-white/10 text-white text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent [color-scheme:dark]">
            </div>
            <div class="flex gap-3">
                <button type="button" data-close="routeModal" class="flex-1 bg-[#0f1115] hover:bg-white/5 border border-white/10 text-gray-300 text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">Cancel</button>
                <button type="submit" class="flex-1 bg-[#7c5cff] hover:bg-[#6b4cf5] text-white text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">Save Route</button>
            </div>
        </form>
    </div>
</div>

<!-- ============ AUDIT LOG MODAL ============ -->
<div id="logModal" class="hidden fixed inset-0 z-50 flex items-center justify-center px-4">
    <div class="absolute inset-0 bg-black/60 backdrop-blur-sm" data-close="logModal"></div>
    <div class="relative w-full max-w-md bg-[#171a21] border border-white/10 rounded-2xl p-6 sm:p-7 shadow-xl">
        <div class="flex items-center justify-between mb-5">
            <div>
                <h2 class="display-font text-lg font-semibold text-white">Audit Timeline</h2>
                <p id="logTrackingLabel" class="text-xs text-gray-500 mono mt-0.5"></p>
            </div>
            <button type="button" data-close="logModal" class="text-gray-500 hover:text-white transition">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
            </button>
        </div>
        <div id="logTimeline" class="space-y-4 max-h-80 overflow-y-auto pr-1"></div>
        <button type="button" data-close="logModal" class="w-full mt-6 bg-[#0f1115] hover:bg-white/5 border border-white/10 text-gray-300 text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">Close</button>
    </div>
</div>

<!-- Toast -->
<div id="toast" class="hidden fixed bottom-6 right-6 z-[60] bg-[#171a21] border border-white/10 text-sm text-white rounded-lg px-4 py-3 shadow-xl"></div>

<script src="http://localhost:8080/global-trade/assets/js/logistic-dashboard.js"></script>

</body>
</html>
