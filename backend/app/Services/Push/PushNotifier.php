<?php

namespace App\Services\Push;

use App\Models\User;

interface PushNotifier
{
    /** Sends a notification to the user's phone. Never throws. */
    public function send(User $user, string $title, string $body, array $data = []): void;
}
