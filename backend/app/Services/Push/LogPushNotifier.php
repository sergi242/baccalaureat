<?php

namespace App\Services\Push;

use App\Models\User;
use Illuminate\Support\Facades\Log;

/** Used when Firebase is not configured. */
class LogPushNotifier implements PushNotifier
{
    public function send(User $user, string $title, string $body, array $data = []): void
    {
        Log::info('push (firebase not configured)', ['user' => $user->id, 'title' => $title]);
    }
}
