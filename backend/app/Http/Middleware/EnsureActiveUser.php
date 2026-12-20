<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureActiveUser
{
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();
        if (! $user?->is_active) {
            return response()->json([
                'message' => 'Your account is inactive.',
            ], 403);
        }
        if ($user->role === 'surveyor' && $user->approval_status !== 'approved') {
            return response()->json(['message' => 'Surveyor approval is required. Contact an administrator.'], 403);
        }

        if (! $user->last_active_at || $user->last_active_at->lt(now()->subMinute())) {
            $user->forceFill(['last_active_at' => now()])->saveQuietly();
        }

        return $next($request);
    }
}
