<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@500;600;700&family=Inter:wght@400;500;600&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; }
        .display-font { font-family: 'Space Grotesk', sans-serif; }
    </style>
</head>
<body class="min-h-screen flex items-center justify-center bg-[#0f1115] px-4">

<div class="w-full max-w-sm">

    <div class="text-center mb-8">
        <div class="inline-flex items-center justify-center w-11 h-11 rounded-lg bg-[#7c5cff] mb-4">
            <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5 text-white" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <rect x="3" y="11" width="18" height="10" rx="2"/>
                <path d="M7 11V7a5 5 0 0 1 10 0v4"/>
            </svg>
        </div>
        <h1 class="display-font text-2xl font-semibold text-white">Welcome back</h1>
        <p class="text-sm text-gray-400 mt-1">Sign in to continue to your account</p>
    </div>

    <form action="<%= request.getContextPath() %>/api/auth/login?portal=${param.portal}" method="POST" class="bg-[#171a21] border border-white/10 rounded-2xl p-6 sm:p-8 shadow-xl">

        <div class="mb-4">
            <label for="username" class="block text-sm font-medium text-gray-300 mb-1.5">Username</label>
            <input
                    type="text"
                    id="username"
                    name="username"
                    required
                    autocomplete="username"
                    placeholder="Enter your username"
                    class="peer w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent invalid:[&:not(:placeholder-shown)]:border-red-500 invalid:[&:not(:placeholder-shown)]:focus:ring-red-500 transition"
            >
            <p class="hidden peer-[&:not(:placeholder-shown):invalid]:block text-xs text-red-400 mt-1.5">Username is required.</p>
        </div>

        <div class="mb-2">
            <label for="password" class="block text-sm font-medium text-gray-300 mb-1.5">Password</label>
            <input
                    type="password"
                    id="password"
                    name="password"
                    required
                    autocomplete="current-password"
                    placeholder="Enter your password"
                    class="peer w-full bg-[#0f1115] border border-white/10 text-white placeholder-gray-500 text-sm rounded-lg px-3.5 py-2.5 focus:outline-none focus:ring-2 focus:ring-[#7c5cff] focus:border-transparent invalid:[&:not(:placeholder-shown)]:border-red-500 invalid:[&:not(:placeholder-shown)]:focus:ring-red-500 transition"
            >
            <p class="hidden peer-[&:not(:placeholder-shown):invalid]:block text-xs text-red-400 mt-1.5">Password is required.</p>
        </div>

        <div class="flex items-center justify-between mb-6 mt-3">
            <label class="flex items-center gap-2 text-sm text-gray-400 select-none cursor-pointer">
                <input type="checkbox" id="remember" name="remember" class="w-3.5 h-3.5 rounded bg-[#0f1115] border-white/20 text-[#7c5cff] focus:ring-[#7c5cff] focus:ring-offset-0">
                Remember me
            </label>
            <a href="#" class="text-sm text-[#9b8bff] hover:text-[#7c5cff] transition">Forgot password?</a>
        </div>

        <button
                type="submit"
                class="w-full bg-[#7c5cff] hover:bg-[#6b4cf5] text-white text-sm font-semibold rounded-lg py-2.5 transition active:scale-[0.98]"
        >
            Sign in
        </button>

        <p class="text-center text-sm text-gray-500 mt-6">
            Don't have an account? <a href="#" class="text-[#9b8bff] hover:text-[#7c5cff] font-medium transition">Sign up</a>
        </p>

    </form>
</div>

</body>
</html>