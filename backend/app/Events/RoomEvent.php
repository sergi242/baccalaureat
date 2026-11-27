<?php

namespace App\Events;

use Illuminate\Broadcasting\InteractsWithSockets;
use Illuminate\Broadcasting\PresenceChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcastNow;
use Illuminate\Foundation\Events\Dispatchable;

/**
 * Everything that happens in a room goes through this event on the
 * presence channel "room.{code}". Most events carry the full public room
 * snapshot so clients just replace their state.
 */
class RoomEvent implements ShouldBroadcastNow
{
    use Dispatchable, InteractsWithSockets;

    public function __construct(
        public string $code,
        public string $name,
        public array $payload,
    ) {}

    public function broadcastOn(): array
    {
        return [new PresenceChannel('room.'.$this->code)];
    }

    public function broadcastAs(): string
    {
        return $this->name;
    }

    public function broadcastWith(): array
    {
        return $this->payload;
    }
}
