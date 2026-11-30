<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

/**
 * Guests (a nickname and nothing else) can play, but messages, voice chat,
 * friends and pictures need a real account (email or a social login).
 */
class RequireAccount
{
    public function handle(Request $request, Closure $next)
    {
        abort_unless($request->user()?->isRegistered(), 403, 'account_required');

        return $next($request);
    }
}
