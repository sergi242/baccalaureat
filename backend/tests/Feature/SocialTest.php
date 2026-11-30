<?php

namespace Tests\Feature;

use App\Models\GameResult;
use App\Models\Room;
use App\Models\User;
use App\Services\Push\PushNotifier;
use Illuminate\Broadcasting\BroadcastManager;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Mockery;
use Tests\TestCase;

class SocialTest extends TestCase
{
    use RefreshDatabase;

    public function test_friend_requests_and_invitations(): void
    {
        [$a, $b] = User::factory()->count(2)->create();
        Sanctum::actingAs($a);
        $this->postJson('/api/friends', ['friend_code' => $a->friend_code])->assertStatus(422);
        $this->postJson('/api/friends', ['friend_code' => strtolower($b->friend_code)])->assertCreated();
        $this->postJson('/api/friends', ['user_id' => $b->id])->assertCreated();
        $this->getJson('/api/friends')->assertJsonCount(1, 'outgoing')->assertJsonCount(0, 'friends');

        Sanctum::actingAs($b);
        $this->getJson('/api/friends')->assertJsonCount(1, 'incoming');
        $this->postJson("/api/friends/{$a->id}/accept")->assertNoContent();
        $this->getJson('/api/friends')->assertJsonPath('friends.0.id', $a->id);

        $code = $this->postJson('/api/rooms', ['category_ids' => ['animal', 'city', 'job']])->json('room.code');
        $push = Mockery::mock(PushNotifier::class);
        $push->shouldReceive('send')->once()->withArgs(fn ($user) => $user->id === $a->id);
        $this->app->instance(PushNotifier::class, $push);
        $this->postJson("/api/rooms/$code/invite", ['user_id' => $a->id])->assertNoContent();

        $stranger = User::factory()->create();
        $this->postJson("/api/rooms/$code/invite", ['user_id' => $stranger->id])->assertForbidden();

        $this->deleteJson("/api/friends/{$a->id}")->assertNoContent();
        $this->getJson('/api/friends')->assertJsonCount(0, 'friends');
    }

    public function test_leaderboards(): void
    {
        $fr = User::factory()->create(['country' => 'FR']);
        $br = User::factory()->create(['country' => 'BR']);
        $room = Room::create(['code' => 'ABCDEF', 'host_id' => $fr->id, 'settings' => [], 'used_letters' => []]);
        $room2 = Room::create(['code' => 'ABCDEG', 'host_id' => $fr->id, 'settings' => [], 'used_letters' => []]);
        $season = now()->format('Y-m');
        GameResult::create(['room_id' => $room->id, 'user_id' => $fr->id, 'score' => 80, 'rank' => 2, 'players' => 2, 'won' => false, 'season' => $season, 'country' => 'FR']);
        GameResult::create(['room_id' => $room->id, 'user_id' => $br->id, 'score' => 120, 'rank' => 1, 'players' => 2, 'won' => true, 'season' => $season, 'country' => 'BR']);
        $old = GameResult::create(['room_id' => $room2->id, 'user_id' => $fr->id, 'score' => 500, 'rank' => 1, 'players' => 2, 'won' => true, 'season' => '2020-01', 'country' => 'FR']);
        $old->forceFill(['created_at' => '2020-01-15 12:00:00'])->save();

        Sanctum::actingAs($fr);
        $this->getJson('/api/leaderboard')->assertOk()
            ->assertJsonPath('entries.0.user.id', $br->id)
            ->assertJsonPath('me.rank', 2);
        foreach (['week', 'month', 'year'] as $period) {
            $this->getJson("/api/leaderboard?period=$period")->assertOk()
                ->assertJsonPath('entries.0.user.id', $br->id)
                ->assertJsonPath('period', $period);
        }
        $this->getJson('/api/leaderboard?period=all')->assertJsonPath('entries.0.user.id', $fr->id)
            ->assertJsonPath('entries.0.points', 580);
        $this->getJson('/api/leaderboard?scope=country')->assertJsonCount(1, 'entries')
            ->assertJsonPath('entries.0.user.id', $fr->id);
        $this->getJson('/api/leaderboard?scope=friends')->assertJsonCount(1, 'entries');

        $this->getJson('/api/friends')->assertOk();
        $this->getJson('/api/rivals')->assertOk()->assertJsonPath('rivals.0.user.id', $br->id)
            ->assertJsonPath('rivals.0.games', 1)->assertJsonPath('rivals.0.losses', 1);
        Sanctum::actingAs($fr);
        $this->getJson('/api/me')->assertJsonPath('user.stats.games', 2)->assertJsonPath('user.stats.wins', 1);
    }

    public function test_channel_authorization(): void
    {
        [$a, $b] = User::factory()->count(2)->create();
        Sanctum::actingAs($a);
        $code = $this->postJson('/api/rooms', ['category_ids' => ['animal', 'city', 'job']])->json('room.code');
        // Tests run with the null broadcaster: switch to Reverb and register channels on it.
        config(['broadcasting.default' => 'reverb']);
        app(BroadcastManager::class)->forgetDrivers();
        require base_path('routes/channels.php');
        $this->postJson('/api/broadcasting/auth', ['socket_id' => '1.1', 'channel_name' => "presence-room.$code"])
            ->assertOk()->assertJsonStructure(['auth', 'channel_data']);
        Sanctum::actingAs($b);
        $this->postJson('/api/broadcasting/auth', ['socket_id' => '1.1', 'channel_name' => "presence-room.$code"])
            ->assertForbidden();
    }

    public function test_public_config_exposes_realtime_settings(): void
    {
        $this->getJson('/api/config')->assertOk()
            ->assertJsonStructure(['reverb' => ['key', 'host', 'port', 'scheme'], 'languages']);
    }
}
