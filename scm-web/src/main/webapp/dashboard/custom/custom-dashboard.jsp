<%@ page contentType="text/html;charset=UTF-8" language="java" isELIgnored="true" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Customs Dashboard - Global Trade</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@500;600;700&family=Inter:wght@400;500;600&family=JetBrains+Mono:wght@400;500&display=swap"
          rel="stylesheet">
    <style>
        body {
            font-family: 'Inter', sans-serif;
        }

        .display-font {
            font-family: 'Space Grotesk', sans-serif;
        }

        .mono {
            font-family: 'JetBrains Mono', monospace;
        }

        ::-webkit-scrollbar {
            width: 8px;
            height: 8px;
        }

        ::-webkit-scrollbar-track {
            background: transparent;
        }

        ::-webkit-scrollbar-thumb {
            background: #2a2e38;
            border-radius: 999px;
        }

        ::-webkit-scrollbar-thumb:hover {
            background: #3a3f4c;
        }

        .tab-btn.active {
            color: #fff;
            border-color: #7c5cff;
        }
    </style>
</head>
<body class="min-h-screen bg-[#0f1115]">

<!-- Top nav -->
<header class="border-b border-white/10 sticky top-0 bg-[#0f1115]/90 backdrop-blur z-30">
    <div class="max-w-7xl mx-auto px-6 py-4 flex items-center justify-between">
        <div class="flex items-center gap-3">
            <a href="/home" class="inline-flex items-center justify-center w-9 h-9 rounded-lg bg-[#7c5cff]">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-4.5 h-4.5 text-white" viewBox="0 0 24 24" fill="none"
                     stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <circle cx="12" cy="12" r="10"/>
                    <line x1="2" y1="12" x2="22" y2="12"/>
                    <path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"/>
                </svg>
            </a>
            <div>
                <p class="display-font text-sm font-semibold text-white leading-tight">Global Trade</p>
                <p class="text-xs text-gray-500 leading-tight">Customs Agent Dashboard</p>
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

    <!-- Action buttons -->
    <div class="flex flex-col sm:flex-row gap-3 mb-8">
        <button id="openUploadModalBtn"
                class="inline-flex items-center justify-center gap-2 bg-[#7c5cff] hover:bg-[#6b4cf5] text-white text-sm font-semibold rounded-lg px-4 py-2.5 transition active:scale-[0.98]">
            <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4" viewBox="0 0 24 24" fill="none"
                 stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <line x1="12" y1="5" x2="12" y2="19"/>
                <line x1="5" y1="12" x2="19" y2="12"/>
            </svg>
            Upload Document
        </button>
        <button id="openDutyModalBtn"
                class="inline-flex items-center justify-center gap-2 bg-[#171a21] hover:bg-white/5 border border-white/10 text-gray-200 text-sm font-semibold rounded-lg px-4 py-2.5 transition active:scale-[0.98]">
            <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4 text-emerald-400" viewBox="0 0 24 24" fill="none"
                 stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <line x1="12" y1="1" x2="12" y2="23"/>
                <path d="M17 5H9.5a3.5 3.5 0 000 7h5a3.5 3.5 0 010 7H6"/>
            </svg>
            Tariff Calculator
        </button>
        <button id="runScanBtn"
                class="inline-flex items-center justify-center gap-2 bg-[#171a21] hover:bg-white/5 border border-white/10 text-gray-200 text-sm font-semibold rounded-lg px-4 py-2.5 transition active:scale-[0.98]">
            <svg xmlns="http://www.w3.org/2000/svg" id="scanIcon" class="w-4 h-4 text-amber-400" viewBox="0 0 24 24"
                 fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <polyline points="23 4 23 10 17 10"/>
                <path d="M20.49 15a9 9 0 11-2.12-9.36L23 10"/>
            </svg>
            Run Expiration Scan
        </button>
    </div>

    <!-- Tabs -->
    <div class="flex items-center gap-6 border-b border-white/10 mb-5">
        <button data-tab="shipments"
                class="tab-btn active text-sm font-medium text-white pb-3 border-b-2 border-[#7c5cff] transition">
            Customs Inspection Queue
        </button>
        <button data-tab="documents"
                class="tab-btn text-sm font-medium text-gray-500 hover:text-gray-300 pb-3 border-b-2 border-transparent transition">
            Document Management
        </button>
    </div>

    <!-- Tab 1: Shipments Pending Customs Review -->
    <div id="tabShipments" class="tab-panel">
        <div class="bg-[#171a21] border border-white/10 rounded-2xl overflow-hidden">
            <div class="max-h-[440px] overflow-y-auto">
                <table class="w-full text-sm text-left border-collapse">
                    <thead class="sticky top-0 bg-[#1c2029] z-10">
                    <tr class="text-gray-400 text-xs uppercase tracking-wide">
                        <th class="px-5 py-3.5 font-medium">Tracking No</th>
                        <th class="px-5 py-3.5 font-medium">Vendor / Shipper</th>
                        <th class="px-5 py-3.5 font-medium">Origin</th>
                        <th class="px-5 py-3.5 font-medium">Destination</th>
                        <th class="px-5 py-3.5 font-medium">Status</th>
                        <th class="px-5 py-3.5 font-medium">Last Updated</th>
                        <th class="px-5 py-3.5 font-medium text-right">Actions</th>
                    </tr>
                    </thead>
                    <tbody id="shipmentsTableBody" class="divide-y divide-white/5"></tbody>
                </table>
            </div>
            <div id="shipmentsEmptyState" class="hidden text-center py-10 text-sm text-gray-500">No shipments pending
                customs review.
            </div>
        </div>
    </div>

    <!-- Tab 2: Document Registry -->
    <div id="tabDocuments" class="tab-panel hidden">
        <div class="flex flex-wrap items-center gap-2 mb-4">
            <span class="text-xs text-gray-500 uppercase tracking-wide mr-1">Filter:</span>
            <button data-status-filter="ALL"
                    class="doc-filter-btn active-filter text-xs font-medium px-3 py-1.5 rounded-full border border-[#7c5cff]/40 bg-[#7c5cff]/10 text-[#9b8bff] transition">
                All
            </button>
            <button data-status-filter="PENDING"
                    class="doc-filter-btn text-xs font-medium px-3 py-1.5 rounded-full border border-white/10 text-gray-400 hover:text-white transition">
                Pending
            </button>
            <button data-status-filter="UNDER_REVIEW"
                    class="doc-filter-btn text-xs font-medium px-3 py-1.5 rounded-full border border-white/10 text-gray-400 hover:text-white transition">
                Under Review
            </button>
            <button data-status-filter="APPROVED"
                    class="doc-filter-btn text-xs font-medium px-3 py-1.5 rounded-full border border-white/10 text-gray-400 hover:text-white transition">
                Approved
            </button>
            <button data-status-filter="REJECTED"
                    class="doc-filter-btn text-xs font-medium px-3 py-1.5 rounded-full border border-white/10 text-gray-400 hover:text-white transition">
                Rejected
            </button>
            <button data-status-filter="EXPIRED"
                    class="doc-filter-btn text-xs font-medium px-3 py-1.5 rounded-full border border-white/10 text-gray-400 hover:text-white transition">
                Expired
            </button>
        </div>

        <div class="bg-[#171a21] border border-white/10 rounded-2xl overflow-hidden">
            <div class="max-h-[440px] overflow-y-auto">
                <table class="w-full text-sm text-left border-collapse">
                    <thead class="sticky top-0 bg-[#1c2029] z-10">
                    <tr class="text-gray-400 text-xs uppercase tracking-wide">
                        <th class="px-5 py-3.5 font-medium">Doc ID</th>
                        <th class="px-5 py-3.5 font-medium">Shipment ID</th>
                        <th class="px-5 py-3.5 font-medium">Document Type</th>
                        <th class="px-5 py-3.5 font-medium">Expiration Date</th>
                        <th class="px-5 py-3.5 font-medium">Clearance Status</th>
                        <th class="px-5 py-3.5 font-medium text-right">Actions</th>
                    </tr>
                    </thead>
                    <tbody id="documentsTableBody" class="divide-y divide-white/5"></tbody>
                </table>
            </div>
            <div id="documentsEmptyState" class="hidden text-center py-10 text-sm text-gray-500">No documents match this
                filter.
            </div>
        </div>
    </div>

</main>

<!-- ============ UPLOAD DOCUMENT MODAL ============ -->
<div id="uploadModal" class="hidden fixed inset-0 z-50 flex items-center justify-center px-4">
    <div class="absolute inset-0 bg-black/60 backdrop-blur-sm" data-close="uploadModal"></div>
    <div class="relative w-full max-w-md bg-[#171a21] border border-white/10 rounded-2xl p-6 sm:p-7 shadow-xl">
        <div class="flex items-center justify-between mb-5">
            <h2 class="display-font text-lg font-semibold text-white">Upload Customs Document</h2>
            <button type="button" data-close="uploadModal" class="text-gray-500 hover:text-white transition">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none"
                     stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <line x1="18" y1="6" x2="6" y2="18"/>
                    <line x1="6" y1="6" x2="18" y2="18"/>
                </svg>
            </button>
        </div>

        <form id="uploadDocumentForm">
            <div class="mb-4">
                <label for="uploadShipmentId" class="block text-sm font-medium text-gray-300 mb-1.5">Shipment ID</label>
                <input type="number" id="uploadShipmentId" name="shipmentId" required min="1" placeholder="e.g. 12"
                       class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
            </div>

            <div class="mb-4">
                <label for="uploadDocumentType" class="block text-sm font-medium text-gray-300 mb-1.5">Document
                    Type</label>
                <select id="uploadDocumentType" name="documentType" required
                        class="w-full bg-[#0f1115] border border-white/10 text-white text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
                    <option value="" disabled selected>Select document type</option>
                    <option value="BILL_OF_LADING">Bill of Lading</option>
                    <option value="COMMERCIAL_INVOICE">Commercial Invoice</option>
                    <option value="PACKING_LIST">Packing List</option>
                    <option value="CERTIFICATE_OF_ORIGIN">Certificate of Origin</option>
                    <option value="IMPORT_PERMIT">Import Permit</option>
                    <option value="CUSTOMS_DECLARATION">Customs Declaration</option>
                </select>
            </div>

            <div class="mb-6">
                <label for="uploadExpirationDate" class="block text-sm font-medium text-gray-300 mb-1.5">Expiration
                    Date</label>
                <input type="date" id="uploadExpirationDate" name="expirationDate" required
                       class="w-full bg-[#0f1115] border border-white/10 text-white text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent [color-scheme:dark]">
            </div>

            <div id="uploadFormError"
                 class="hidden mb-4 text-sm text-red-400 bg-red-500/10 border border-red-500/20 rounded-lg px-3 py-2"></div>

            <div class="flex gap-3">
                <button type="button" data-close="uploadModal"
                        class="flex-1 bg-[#0f1115] hover:bg-white/5 border border-white/10 text-gray-300 text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">
                    Cancel
                </button>
                <button type="submit"
                        class="flex-1 bg-[#7c5cff] hover:bg-[#6b4cf5] text-white text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">
                    Upload
                </button>
            </div>
        </form>
    </div>
</div>

<!-- ============ UPDATE STATUS MODAL ============ -->
<div id="statusModal" class="hidden fixed inset-0 z-50 flex items-center justify-center px-4">
    <div class="absolute inset-0 bg-black/60 backdrop-blur-sm" data-close="statusModal"></div>
    <div class="relative w-full max-w-sm bg-[#171a21] border border-white/10 rounded-2xl p-6 sm:p-7 shadow-xl">
        <div class="flex items-center justify-between mb-5">
            <h2 class="display-font text-lg font-semibold text-white">Update Document Status</h2>
            <button type="button" data-close="statusModal" class="text-gray-500 hover:text-white transition">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none"
                     stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <line x1="18" y1="6" x2="6" y2="18"/>
                    <line x1="6" y1="6" x2="18" y2="18"/>
                </svg>
            </button>
        </div>
        <form id="updateStatusForm">
            <input type="hidden" id="statusDocId" name="id">
            <div class="mb-4 bg-[#0f1115] border border-white/10 rounded-lg px-3.5 py-2.5">
                <p class="text-xs text-gray-500">Document ID</p>
                <p id="statusDocIdLabel" class="text-sm text-white mono mt-0.5"></p>
            </div>
            <div class="mb-4 bg-[#0f1115] border border-white/10 rounded-lg px-3.5 py-2.5">
                <p class="text-xs text-gray-500">Current Status</p>
                <p id="statusCurrentLabel" class="text-sm text-white mt-0.5"></p>
            </div>
            <div class="mb-6">
                <label for="statusNewSelect" class="block text-sm font-medium text-gray-300 mb-1.5">New Status</label>
                <select id="statusNewSelect" name="status" required
                        class="w-full bg-[#0f1115] border border-white/10 text-white text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
                    <option value="PENDING">Pending</option>
                    <option value="UNDER_REVIEW">Under Review</option>
                    <option value="APPROVED">Approved</option>
                    <option value="REJECTED">Rejected</option>
                    <option value="EXPIRED">Expired</option>
                </select>
            </div>
            <div class="flex gap-3">
                <button type="button" data-close="statusModal"
                        class="flex-1 bg-[#0f1115] hover:bg-white/5 border border-white/10 text-gray-300 text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">
                    Cancel
                </button>
                <button type="submit"
                        class="flex-1 bg-[#7c5cff] hover:bg-[#6b4cf5] text-white text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">
                    Save Status
                </button>
            </div>
        </form>
    </div>
</div>

<!-- ============ TARIFF & DUTY CALCULATOR MODAL ============ -->
<div id="dutyModal" class="hidden fixed inset-0 z-50 flex items-center justify-center px-4">
    <div class="absolute inset-0 bg-black/60 backdrop-blur-sm" data-close="dutyModal"></div>
    <div class="relative w-full max-w-md bg-[#171a21] border border-white/10 rounded-2xl p-6 sm:p-7 shadow-xl">
        <div class="flex items-center justify-between mb-5">
            <h2 class="display-font text-lg font-semibold text-white">Tariff &amp; Duty Calculator</h2>
            <button type="button" data-close="dutyModal" class="text-gray-500 hover:text-white transition">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none"
                     stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <line x1="18" y1="6" x2="6" y2="18"/>
                    <line x1="6" y1="6" x2="18" y2="18"/>
                </svg>
            </button>
        </div>

        <form id="dutyCalculatorForm">
            <div class="mb-4">
                <label for="dutyShipmentId" class="block text-sm font-medium text-gray-300 mb-1.5">Shipment ID</label>
                <input type="number" id="dutyShipmentId" name="shipmentId" required min="1" placeholder="e.g. 12"
                       class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
            </div>
            <div class="mb-4">
                <label for="dutyHsCode" class="block text-sm font-medium text-gray-300 mb-1.5">HS Code</label>
                <input type="text" id="dutyHsCode" name="hsCode" required placeholder="e.g. 8471.30"
                       class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent mono">
            </div>
            <div class="mb-5">
                <label for="dutyDeclaredValue" class="block text-sm font-medium text-gray-300 mb-1.5">Declared Value
                    (USD)</label>
                <input type="number" id="dutyDeclaredValue" name="declaredValue" required min="0" step="0.01"
                       placeholder="e.g. 25000.00"
                       class="w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent">
            </div>

            <div id="dutyFormError"
                 class="hidden mb-4 text-sm text-red-400 bg-red-500/10 border border-red-500/20 rounded-lg px-3 py-2"></div>

            <div id="dutyResult" class="hidden mb-5 bg-[#0f1115] border border-white/10 rounded-xl p-4 space-y-2.5">
                <div class="flex items-center justify-between text-sm"><span class="text-gray-500">Duty Rate</span><span
                        id="dutyRateOut" class="text-white font-medium"></span></div>
                <div class="h-px bg-white/5"></div>
                <div class="flex items-center justify-between text-sm"><span
                        class="text-gray-500">Duty Amount</span><span id="dutyAmountOut"
                                                                      class="text-white font-medium"></span></div>
                <div class="h-px bg-white/5"></div>
                <div class="flex items-center justify-between text-sm"><span
                        class="text-gray-500">VAT Amount</span><span id="vatAmountOut"
                                                                     class="text-white font-medium"></span></div>
                <div class="h-px bg-white/5"></div>
                <div class="flex items-center justify-between text-sm"><span class="text-gray-300 font-medium">Total Payable</span><span
                        id="totalPayableOut" class="text-emerald-400 font-semibold"></span></div>
            </div>

            <div class="flex gap-3">
                <button type="button" data-close="dutyModal"
                        class="flex-1 bg-[#0f1115] hover:bg-white/5 border border-white/10 text-gray-300 text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">
                    Close
                </button>
                <button type="submit"
                        class="flex-1 bg-[#7c5cff] hover:bg-[#6b4cf5] text-white text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">
                    Calculate
                </button>
            </div>
        </form>
    </div>
</div>

<!-- ============ SHIPMENT DOCUMENTS VIEWER MODAL ============ -->
<div id="docsViewerModal" class="hidden fixed inset-0 z-50 flex items-center justify-center px-4">
    <div class="absolute inset-0 bg-black/60 backdrop-blur-sm" data-close="docsViewerModal"></div>
    <div class="relative w-full max-w-lg bg-[#171a21] border border-white/10 rounded-2xl p-6 sm:p-7 shadow-xl">
        <div class="flex items-center justify-between mb-5">
            <div>
                <h2 class="display-font text-lg font-semibold text-white">Shipment Documents</h2>
                <p id="docsViewerShipmentLabel" class="text-xs text-gray-500 mono mt-0.5"></p>
            </div>
            <button type="button" data-close="docsViewerModal" class="text-gray-500 hover:text-white transition">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none"
                     stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <line x1="18" y1="6" x2="6" y2="18"/>
                    <line x1="6" y1="6" x2="18" y2="18"/>
                </svg>
            </button>
        </div>
        <div id="docsViewerBody" class="max-h-80 overflow-y-auto space-y-3"></div>
        <button type="button" data-close="docsViewerModal"
                class="w-full mt-6 bg-[#0f1115] hover:bg-white/5 border border-white/10 text-gray-300 text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">
            Close
        </button>
    </div>
</div>

<!-- Toast -->
<div id="toast"
     class="hidden fixed bottom-6 right-6 z-[60] max-w-sm bg-[#171a21] border border-white/10 text-sm rounded-lg px-4 py-3 shadow-xl transition-all"></div>

<script src="http://localhost:8080/global-trade/assets/js/customs-dashboard.js"></script>

</body>
</html>
