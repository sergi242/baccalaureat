<?php

use App\Models\Room;
use App\Models\Tournament;
use Illuminate\Support\Facades\Broadcast;

Broadcast::channel('user.{id}', fn ($user, $id) => (int) $user->id === (int) $id);

// Presence channel: members see who is connected in the room.
Broadcast::channel('room.{code}', function ($user, string $code) {
    $room = Room::where('code', $code)->first();

    return $room && $room->hasPlayer($user) ? $user->card() : false;
});

Broadcast::channel('tournament.{code}', function ($user, string $code) {
    $t = Tournament::where('code', $code)->first();

    return $t && $t->hasPlayer($user);
});
