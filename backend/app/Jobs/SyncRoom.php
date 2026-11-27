<?php

namespace App\Jobs;

use App\Game\RoomService;
use App\Models\Room;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

/** Closes a round on time even when no client calls the API. */
class SyncRoom implements ShouldQueue
{
    use Queueable;

    public function __construct(public int $roomId) {}

    public function handle(RoomService $rooms): void
    {
        $room = Room::find($this->roomId);
        if ($room) {
            $rooms->sync($room);
        }
    }
}
