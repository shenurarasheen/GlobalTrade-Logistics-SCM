<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>401 - Unauthorized</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@500;600;700&family=Inter:wght@400;500;600&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; }
        .display-font { font-family: 'Space Grotesk', sans-serif; }
    </style>
</head>
<body class="min-h-screen flex items-center justify-center bg-[#0f1115] px-4">

<div class="w-full max-w-sm text-center">

    <div class="inline-flex items-center justify-center w-16 h-16 rounded-2xl bg-amber-500/10 border border-amber-500/20 mb-6">
        <svg xmlns="http://www.w3.org/2000/svg" class="w-8 h-8 text-amber-400" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <circle cx="12" cy="8" r="5"/>
            <path d="M20 21a8 8 0 1 0-16 0"/>
            <line x1="12" y1="5" x2="12" y2="5.01"/>
        </svg>
    </div>

    <p class="display-font text-6xl font-bold text-white mb-2 tracking-tight">401</p>
    <h1 class="display-font text-xl font-semibold text-white mb-2">Unauthorized</h1>
    <p class="text-sm text-gray-400 mb-8 leading-relaxed">
        You need to sign in to access this page. Your session may have expired, or you haven't logged in yet.
    </p>

    <div class="bg-[#171a21] border border-white/10 rounded-2xl p-5 mb-6 text-left">
        <div class="flex items-center justify-between text-sm py-1.5">
            <span class="text-gray-500">Status</span>
            <span class="text-amber-400 font-medium">401 Unauthorized</span>
        </div>
        <div class="h-px bg-white/5 my-1"></div>
        <div class="flex items-center justify-between text-sm py-1.5">
            <span class="text-gray-500">Reason</span>
            <span class="text-gray-300 font-medium">Authentication required</span>
        </div>
    </div>

    <div class="flex flex-col sm:flex-row gap-3">
        <a href="/login" class="flex-1 bg-[#7c5cff] hover:bg-[#6b4cf5] text-white text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">
            Sign In
        </a>
        <a href="/" class="flex-1 bg-[#0f1115] hover:bg-white/5 border border-white/10 text-gray-300 text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]">
            Go to Home
        </a>
    </div>

    <p class="text-sm text-gray-500 mt-8">
        Need help? <a href="#" class="text-[#9b8bff] hover:text-[#7c5cff] font-medium transition">Contact support</a>
    </p>

</div>

</body>
</html>