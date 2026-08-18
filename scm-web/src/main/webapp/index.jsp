<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Global Trade - Home</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@500;600;700&family=Inter:wght@400;500;600&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; }
        .display-font { font-family: 'Space Grotesk', sans-serif; }
    </style>
</head>
<body class="min-h-screen bg-[#0f1115]">

<%!
    public String getUrl(HttpServletRequest req, String portal, String role) {
        String contextPath = req.getContextPath();

        if (req.getSession(false) == null) {
            return contextPath + "/login/login.jsp?portal=" + portal;
        }

        if (req.isUserInRole(role)) {
            switch (role) {
                case "LOGISTIC_COORDINATOR":
                    return contextPath + "/dashboard/logistic/logistics-dashboard.jsp";
                case "CUSTOM_AGENT":
                    return contextPath + "/dashboard/custom/custom-dashboard.jsp";
                case "WAREHOUSE_MANAGER":
                    return contextPath + "/dashboard/warehouse/warehouse-dashboard.jsp";
                case "VENDOR":
                    return contextPath + "/dashboard/vendor/vendor-dashboard.jsp";
                default:
                    return contextPath + "/index.jsp";
            }
        }

        return contextPath + "/login/login.jsp?portal=" + portal;
    }
%>

<!-- Top nav -->
<header class="border-b border-white/10">
    <div class="max-w-6xl mx-auto px-6 py-5 flex items-center justify-between">
        <div class="flex items-center gap-3">
            <div class="inline-flex items-center justify-center w-9 h-9 rounded-lg bg-[#7c5cff]">
                <svg xmlns="http://www.w3.org/2000/svg" class="w-4.5 h-4.5 text-white" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <circle cx="12" cy="12" r="10"/>
                    <line x1="2" y1="12" x2="22" y2="12"/>
                    <path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"/>
                </svg>
            </div>
            <span class="display-font text-lg font-semibold text-white">Global Trade</span>
        </div>
        <a href="/login" class="text-sm text-gray-400 hover:text-white transition">Sign Out</a>
    </div>
</header>

<!-- Main -->
<main class="max-w-6xl mx-auto px-6 py-16">

    <div class="text-center mb-14">
        <h1 class="display-font text-3xl sm:text-4xl font-semibold text-white mb-3">Welcome to Global Trade</h1>
        <p class="text-sm sm:text-base text-gray-400 max-w-xl mx-auto">Choose a portal below to get started with managing your logistics, clearance, inventory, and vendor operations.</p>
    </div>

    <div class="grid grid-cols-1 sm:grid-cols-2 gap-5">

        <!-- Logistic Dashboard - logistics -->
        <a href="<%= getUrl(request, "logistics", "LOGISTIC_COORDINATOR") %>" class="group bg-[#171a21] border border-white/10 rounded-2xl p-6 hover:border-[#7c5cff]/50 hover:bg-[#1a1e27] transition">
            <div class="flex items-start justify-between">
                <div class="inline-flex items-center justify-center w-12 h-12 rounded-xl bg-[#7c5cff]/10 border border-[#7c5cff]/20 mb-5">
                    <svg xmlns="http://www.w3.org/2000/svg" class="w-6 h-6 text-[#9b8bff]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="1" y="3" width="15" height="13" rx="1"/>
                        <path d="M16 8h4l3 3v5h-7V8z"/>
                        <circle cx="5.5" cy="18.5" r="2.5"/>
                        <circle cx="18.5" cy="18.5" r="2.5"/>
                    </svg>
                </div>
                <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4 text-gray-600 group-hover:text-[#9b8bff] group-hover:translate-x-1 transition" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <line x1="5" y1="12" x2="19" y2="12"/>
                    <polyline points="12 5 19 12 12 19"/>
                </svg>
            </div>
            <h2 class="display-font text-lg font-semibold text-white mb-1.5">Logistic Dashboard</h2>
            <p class="text-sm text-gray-400 leading-relaxed">Track shipments, monitor routes, and manage delivery schedules in real time.</p>
        </a>

        <!-- Custom Clearance - custom -->
        <a href="<%= getUrl(request, "custom", "CUSTOM_AGENT") %>" class="group bg-[#171a21] border border-white/10 rounded-2xl p-6 hover:border-[#7c5cff]/50 hover:bg-[#1a1e27] transition">
            <div class="flex items-start justify-between">
                <div class="inline-flex items-center justify-center w-12 h-12 rounded-xl bg-emerald-500/10 border border-emerald-500/20 mb-5">
                    <svg xmlns="http://www.w3.org/2000/svg" class="w-6 h-6 text-emerald-400" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M9 12l2 2 4-4"/>
                        <path d="M21 12c0 4.97-4.03 9-9 9s-9-4.03-9-9 4.03-9 9-9c1.5 0 2.9.37 4.14 1.02"/>
                        <path d="M17 3l4 4-4 4"/>
                    </svg>
                </div>
                <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4 text-gray-600 group-hover:text-emerald-400 group-hover:translate-x-1 transition" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <line x1="5" y1="12" x2="19" y2="12"/>
                    <polyline points="12 5 19 12 12 19"/>
                </svg>
            </div>
            <h2 class="display-font text-lg font-semibold text-white mb-1.5">Custom Clearance</h2>
            <p class="text-sm text-gray-400 leading-relaxed">Submit documentation, track clearance status, and manage duty payments.</p>
        </a>

        <!-- Warehouse Inventory - warehouse -->
        <a href="<%= getUrl(request, "warehouse", "WAREHOUSE_MANAGER") %>" class="group bg-[#171a21] border border-white/10 rounded-2xl p-6 hover:border-[#7c5cff]/50 hover:bg-[#1a1e27] transition">
            <div class="flex items-start justify-between">
                <div class="inline-flex items-center justify-center w-12 h-12 rounded-xl bg-amber-500/10 border border-amber-500/20 mb-5">
                    <svg xmlns="http://www.w3.org/2000/svg" class="w-6 h-6 text-amber-400" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M21 8L12 3 3 8l9 5 9-5z"/>
                        <path d="M3 8v8l9 5 9-5V8"/>
                        <path d="M12 13v8"/>
                    </svg>
                </div>
                <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4 text-gray-600 group-hover:text-amber-400 group-hover:translate-x-1 transition" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <line x1="5" y1="12" x2="19" y2="12"/>
                    <polyline points="12 5 19 12 12 19"/>
                </svg>
            </div>
            <h2 class="display-font text-lg font-semibold text-white mb-1.5">Warehouse Inventory</h2>
            <p class="text-sm text-gray-400 leading-relaxed">View stock levels, manage storage locations, and process inbound/outbound goods.</p>
        </a>

        <!-- Vendor Portal - vendor -->
        <a href="<%= getUrl(request, "vendor", "VENDOR") %>" class="group bg-[#171a21] border border-white/10 rounded-2xl p-6 hover:border-[#7c5cff]/50 hover:bg-[#1a1e27] transition">
            <div class="flex items-start justify-between">
                <div class="inline-flex items-center justify-center w-12 h-12 rounded-xl bg-rose-500/10 border border-rose-500/20 mb-5">
                    <svg xmlns="http://www.w3.org/2000/svg" class="w-6 h-6 text-rose-400" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/>
                        <circle cx="9" cy="7" r="4"/>
                        <path d="M22 21v-2a4 4 0 0 0-3-3.87"/>
                        <path d="M16 3.13a4 4 0 0 1 0 7.75"/>
                    </svg>
                </div>
                <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4 text-gray-600 group-hover:text-rose-400 group-hover:translate-x-1 transition" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <line x1="5" y1="12" x2="19" y2="12"/>
                    <polyline points="12 5 19 12 12 19"/>
                </svg>
            </div>
            <h2 class="display-font text-lg font-semibold text-white mb-1.5">Vendor Portal</h2>
            <p class="text-sm text-gray-400 leading-relaxed">Manage vendor profiles, purchase orders, and communication in one place.</p>
        </a>

    </div>

</main>

<footer class="border-t border-white/10 mt-10">
    <div class="max-w-6xl mx-auto px-6 py-6 text-center text-xs text-gray-500">
        &copy; 2026 Global Trade. All rights reserved.
    </div>
</footer>

</body>
</html>