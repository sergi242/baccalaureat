<?php

use App\Game\Dictionary;
use App\Http\Controllers\Api\AnswerController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DailyController;
use App\Http\Controllers\Api\DirectMessageController;
use App\Http\Controllers\Api\FriendController;
use App\Http\Controllers\Api\LeaderboardController;
use App\Http\Controllers\Api\RoomController;
use App\Http\Controllers\Api\SocialAuthController;
use App\Http\Controllers\Api\TournamentController;
use Illuminate\Support\Facades\Route;

Route::middleware('throttle:auth')->group(function () {
    Route::post('auth/guest', [AuthController::class, 'guest']);
    Route::post('auth/login', [AuthController::class, 'login']);
    Route::post('auth/signup', [AuthController::class, 'signup']);
});

// Sign in with Google / Facebook / Apple / Discord (see SocialAuthController).
Route::get('auth/providers', [SocialAuthController::class, 'providers']);
Route::post('auth/social/{provider}/start', [SocialAuthController::class, 'start'])->middleware('throttle:auth');
Route::match(['get', 'post'], 'auth/social/{provider}/callback', [SocialAuthController::class, 'callback']);
Route::post('auth/social/exchange', [SocialAuthController::class, 'exchange'])->middleware('throttle:auth');

// Everything the app needs to open the realtime connection.
Route::get('config', fn () => [
    'reverb' => [
        'key' => config('reverb.apps.apps.0.key'),
        'host' => config('reverb.apps.apps.0.options.host'),
        'port' => (int) config('reverb.apps.apps.0.options.port'),
        'scheme' => config('reverb.apps.apps.0.options.scheme'),
    ],
    'languages' => Dictionary::LANGUAGES,
    // Servers that help phones reach each other for the voice chat. Add a
    // TURN server (TURN_URL / TURN_USER / TURN_PASS) for the hard networks.
    'ice' => array_values(array_filter([
        ['urls' => ['stun:stun.l.google.com:19302', 'stun:stun1.l.google.com:19302']],
        env('TURN_URL') ? [
            'urls' => [env('TURN_URL')],
            'username' => env('TURN_USER'),
            'credential' => env('TURN_PASS'),
        ] : null,
    ])),
]);

Route::get('categories/{language}', fn (string $language) => [
    'categories' => Dictionary::for($language)->categories(),
])->whereIn('language', Dictionary::LANGUAGES);

Route::get('users/{user}/photo', [AuthController::class, 'showPhoto']);

Route::middleware('auth:sanctum')->group(function () {
    Route::get('me', [AuthController::class, 'show']);
    Route::patch('me', [AuthController::class, 'update']);
    Route::post('auth/register', [AuthController::class, 'register']);
    Route::post('auth/logout', [AuthController::class, 'logout']);

    Route::post('rooms', [RoomController::class, 'store']);
    Route::post('matchmaking', [RoomController::class, 'matchmaking']);
    Route::get('rooms/{room}', [RoomController::class, 'show']);
    Route::post('rooms/{room}/join', [RoomController::class, 'join']);
    Route::patch('rooms/{room}/settings', [RoomController::class, 'settings']);
    Route::post('rooms/{room}/start', [RoomController::class, 'start']);
    Route::post('rooms/{room}/stop', [RoomController::class, 'stop']);
    Route::post('rooms/{room}/answers', [RoomController::class, 'submit']);
    Route::post('rooms/{room}/next', [RoomController::class, 'next']);
    Route::post('rooms/{room}/leave', [RoomController::class, 'leave']);
    Route::post('rooms/{room}/messages', [RoomController::class, 'message']);
    Route::post('rooms/{room}/invite', [RoomController::class, 'invite']);

    Route::post('answers/{answer}/contest', [AnswerController::class, 'contest']);
    Route::post('answers/{answer}/vote', [AnswerController::class, 'vote']);



    Route::get('rivals', [FriendController::class, 'rivals']);
    // A real account (not a guest) is needed for everything social.
    Route::middleware('account')->group(function () {
        Route::post('me/photo', [AuthController::class, 'photo']);
        Route::delete('me/photo', [AuthController::class, 'removePhoto']);
        Route::post('rooms/{room}/voice', [RoomController::class, 'voice'])->middleware('throttle:900,1');
        Route::get('friends', [FriendController::class, 'index']);
        Route::post('friends', [FriendController::class, 'store']);
        Route::post('friends/{user}/accept', [FriendController::class, 'accept']);
        Route::delete('friends/{user}', [FriendController::class, 'destroy']);
        Route::get('users/search', [DirectMessageController::class, 'search'])->middleware('throttle:60,1');
        Route::get('messages', [DirectMessageController::class, 'index']);
        Route::get('messages/audio/{message}', [DirectMessageController::class, 'audio']);
        Route::get('messages/{user}', [DirectMessageController::class, 'show']);
        Route::post('messages/{user}', [DirectMessageController::class, 'store'])->middleware('throttle:30,1');
    });

    Route::get('leaderboard', [LeaderboardController::class, 'index']);

    Route::get('tournaments', [TournamentController::class, 'index']);
    Route::post('tournaments', [TournamentController::class, 'store']);
    Route::get('tournaments/{tournament}', [TournamentController::class, 'show']);
    Route::post('tournaments/{tournament}/join', [TournamentController::class, 'join']);
    Route::post('tournaments/{tournament}/leave', [TournamentController::class, 'leave']);
    Route::post('tournaments/{tournament}/start', [TournamentController::class, 'start']);

    Route::get('daily', [DailyController::class, 'show']);
    Route::post('daily/start', [DailyController::class, 'start']);
    Route::post('daily/submit', [DailyController::class, 'submit']);
    Route::get('daily/leaderboard', [DailyController::class, 'leaderboard']);
});
