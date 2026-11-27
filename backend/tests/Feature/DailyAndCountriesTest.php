<?php

namespace Tests\Feature;

use App\Game\Text;
use App\Http\Controllers\Api\DailyController;
use App\Models\GameResult;
use App\Models\Room;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DailyAndCountriesTest extends TestCase
{
    use RefreshDatabase;

    public function test_daily_challenge_is_the_same_for_everyone_and_played_once(): void
    {
        $fr = User::factory()->create(['country' => 'FR', 'language' => 'fr']);
        $en = User::factory()->create(['country' => 'GB', 'language' => 'en']);

        Sanctum::actingAs($fr);
        $d1 = $this->getJson('/api/daily')->assertOk()->assertJsonPath('attempt', null)->json();
        Sanctum::actingAs($en);
        $d2 = $this->getJson('/api/daily')->json();
        $this->assertSame($d1['letter'], $d2['letter']);
        $this->assertSame(array_column($d1['categories'], 'id'), array_column($d2['categories'], 'id'));
        $this->assertSame('Country', collect($d2['categories'])->firstWhere('id', 'country')['name'] ?? 'Country');

        $c = DailyController::challenge(today());
        $words = json_decode(file_get_contents(resource_path('dict/fr.json')), true)['categories'];
        $answers = [];
        foreach ($c['category_ids'] as $cat) {
            $list = $words[$cat]['words'] ?? json_decode(file_get_contents(resource_path('dict/common.json')), true)['categories'][$cat]['words'];
            $answers[$cat] = collect($list)->first(fn ($w) => Text::firstLetter($w) === $c['letter']) ?? '';
        }

        Sanctum::actingAs($fr);
        $this->postJson('/api/daily/submit', ['answers' => $answers])->assertStatus(409)->assertJsonPath('message', 'not_started');
        $this->postJson('/api/daily/start')->assertOk();
        $this->travel(30)->seconds();
        $res = $this->postJson('/api/daily/submit', ['answers' => $answers])->assertOk();
        $valid = $res->json('attempt.valid');
        $this->assertGreaterThan(0, $valid);
        $this->assertSame($valid * 10 + 60, $res->json('attempt.score'));
        $this->assertSame(1, $res->json('attempt.rank'));
        $this->postJson('/api/daily/start')->assertStatus(409);
        $this->postJson('/api/daily/submit', ['answers' => $answers])->assertStatus(409);

        Sanctum::actingAs($en);
        $this->postJson('/api/daily/start');
        $this->travel(200)->seconds(); // too late for a speed bonus
        $this->postJson('/api/daily/submit', ['answers' => []])->assertJsonPath('attempt.score', 0);

        $this->getJson('/api/daily/leaderboard')->assertJsonPath('entries.0.user.id', $fr->id)->assertJsonCount(2, 'entries');
        $this->getJson('/api/daily/leaderboard?scope=country')->assertJsonCount(1, 'entries')->assertJsonPath('entries.0.user.id', $en->id);
        $this->getJson('/api/daily/leaderboard?scope=countries')->assertJsonPath('entries.0.country', 'FR')->assertJsonCount(2, 'entries');
    }

    public function test_countries_leaderboard(): void
    {
        $users = [
            User::factory()->create(['country' => 'FR']),
            User::factory()->create(['country' => 'FR']),
            User::factory()->create(['country' => 'BR']),
        ];
        $room = Room::create(['code' => 'ZZZZZZ', 'host_id' => $users[0]->id, 'settings' => [], 'used_letters' => []]);
        foreach ([[0, 50, true], [1, 40, false], [2, 70, false]] as [$i, $score, $won]) {
            GameResult::create(['room_id' => $room->id, 'user_id' => $users[$i]->id, 'score' => $score, 'rank' => 1, 'players' => 3,
                'won' => $won, 'season' => now()->format('Y-m'), 'country' => $users[$i]->country]);
        }
        Sanctum::actingAs($users[2]);
        $this->getJson('/api/leaderboard?scope=countries')->assertOk()
            ->assertJsonPath('entries.0.country', 'FR')
            ->assertJsonPath('entries.0.points', 90)
            ->assertJsonPath('entries.0.players', 2)
            ->assertJsonPath('entries.1.country', 'BR')
            ->assertJsonPath('me.rank', 2);
    }
}
