<?php

use App\Game\RoomService;
use App\Models\Room;
use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

// Safety net: closes late rounds and settles no-shows even if a queued job was lost.
Schedule::call(function () {
    Room::whereIn('status', ['waiting', 'playing'])
        ->whereIn('visibility', ['tournament', 'public'])
        ->each(fn ($room) => app(RoomService::class)->sync($room));
})->everyMinute()->name('sync-rooms')->withoutOverlapping();
