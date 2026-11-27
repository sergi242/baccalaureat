<?php

namespace Tests\Feature;

use App\Game\Dictionary;
use App\Game\RoomService;
use App\Game\Text;
use App\Game\TournamentService;
use App\Models\User;
use Illuminate\Broadcasting\BroadcastManager;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Queue;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class TournamentTest extends TestCase
{
    use RefreshDatabase;

    private const CATS = ['animal', 'country', 'city'];

    protected function setUp(): void
    {
        parent::setUp();
        Queue::fake(); // delayed jobs would run at once on the sync driver
        Dictionary::flush();
    }

    private function as(User $u): static
    {
        Sanctum::actingAs($u);

        return $this;
    }

    /** Users with decreasing xp: index 0 is seed 1. */
    private function players(int $n): array
    {
        return collect(range(0, $n - 1))->map(fn ($i) => User::factory()->create(['xp' => 1000 - $i * 100]))->all();
    }

    private function tournament(array $users, int $max = 8): string
    {
        $code = $this->as($users[0])->postJson('/api/tournaments', [
            'name' => 'Cup', 'category_ids' => self::CATS, 'round_seconds' => 30, 'max_players' => $max,
        ])->assertCreated()->json('tournament.code');
        foreach (array_slice($users, 1) as $u) {
            $this->as($u)->postJson("/api/tournaments/$code/join")->assertOk();
        }

        return $code;
    }

    private function snap(string $code, User $as): array
    {
        return $this->as($as)->getJson("/api/tournaments/$code")->assertOk()->json('tournament');
    }

    private function match(array $snap, int $round, int $slot): array
    {
        return collect($snap['matches'])->first(fn ($m) => $m['round'] === $round && $m['slot'] === $slot);
    }

    private function word(string $cat, string $letter): string
    {
        $fr = json_decode(file_get_contents(resource_path('dict/fr.json')), true)['categories'];
        $common = json_decode(file_get_contents(resource_path('dict/common.json')), true)['categories'];
        $words = ($fr[$cat] ?? $common[$cat])['words'];
        foreach ($words as $w) {
            if (Text::firstLetter($w) === $letter) {
                return $w;
            }
        }

        return $letter.'zzz';
    }

    private function grid(string $letter): array
    {
        return collect(self::CATS)->mapWithKeys(fn ($c) => [$c => $this->word($c, $letter)])->all();
    }

    /** Both players open the room; $winner scores, $loser sends nothing. Plays until the room ends. */
    private function playMatch(string $roomCode, User $winner, User $loser): void
    {
        $this->as($winner)->postJson("/api/rooms/$roomCode/join")->assertOk();
        $this->as($loser)->postJson("/api/rooms/$roomCode/join")->assertOk();
        for ($i = 0; $i < 6; $i++) {
            $room = $this->as($winner)->getJson("/api/rooms/$roomCode")->json('room');
            if ($room['status'] === 'finished') {
                return;
            }
            $letter = $room['round']['letter'];
            $this->travel(RoomService::DRAW_SECONDS + 1)->seconds();
            $this->as($winner)->postJson("/api/rooms/$roomCode/stop", ['answers' => $this->grid($letter)])->assertOk();
            $this->as($loser)->postJson("/api/rooms/$roomCode/answers", ['answers' => []])->assertOk();
            $this->travel(RoomService::TOURNAMENT_REVIEW_SECONDS + 1)->seconds();
        }
        $this->as($winner)->getJson("/api/rooms/$roomCode"); // last sync
    }

    // --------------------------------------------------------------------------

    public function test_seed_order_puts_best_seeds_far_apart(): void
    {
        $this->assertSame([1, 4, 2, 3], TournamentService::seedOrder(4));
        $this->assertSame([1, 8, 4, 5, 2, 7, 3, 6], TournamentService::seedOrder(8));
        $this->assertCount(16, array_unique(TournamentService::seedOrder(16)));
    }

    public function test_registration_rules(): void
    {
        [$a, $b, $c] = $this->players(3);
        $code = $this->as($a)->postJson('/api/tournaments', ['category_ids' => self::CATS, 'max_players' => 4])
            ->assertCreated()->json('tournament.code');
        $this->as($a)->postJson("/api/tournaments/$code/start")->assertStatus(422)->assertJsonPath('message', 'need_three_players');
        $this->as($b)->postJson("/api/tournaments/$code/join")->assertOk();
        $this->as($c)->postJson("/api/tournaments/$code/join")->assertOk();
        $this->as($b)->postJson("/api/tournaments/$code/start")->assertForbidden();
        $this->as($a)->postJson('/api/tournaments', ['category_ids' => ['animal'], 'max_players' => 4])->assertStatus(422);
        $this->as($a)->postJson('/api/tournaments', ['category_ids' => self::CATS, 'max_players' => 2])->assertStatus(422);

        // A player can leave before the start, the host role is handed over.
        $this->as($a)->postJson("/api/tournaments/$code/leave")->assertNoContent();
        $this->assertSame($b->id, $this->snap($code, $b)['host_id']);
        $this->as($a)->postJson("/api/tournaments/$code/join")->assertOk();
        $this->as($b)->postJson("/api/tournaments/$code/start")->assertOk()->assertJsonPath('tournament.status', 'running');
        $this->as(User::factory()->create())->postJson("/api/tournaments/$code/join")->assertStatus(409);
        $this->as($a)->getJson('/api/tournaments')->assertJsonPath('tournaments.0.code', $code);
    }

    public function test_auto_start_when_full(): void
    {
        $users = $this->players(4);
        $code = $this->tournament($users, 4);
        $s = $this->snap($code, $users[0]);
        $this->assertSame('running', $s['status']);
        $this->assertSame(4, $s['size']);
        $this->assertSame(2, $s['rounds']);
        $this->assertSame(3, count($s['matches'])); // 2 semi-finals + final
    }

    public function test_byes_go_to_top_seeds_and_cascade(): void
    {
        $users = $this->players(5);
        $code = $this->tournament($users);
        $this->as($users[0])->postJson("/api/tournaments/$code/start")->assertOk();
        $s = $this->snap($code, $users[0]);
        $this->assertSame(8, $s['size']);

        // 1 v bye, 4 v 5 (real), 2 v bye, 3 v bye.
        $m0 = $this->match($s, 1, 0);
        $this->assertSame(['done', 'bye', $users[0]->id], [$m0['status'], $m0['result'], $m0['winner_id']]);
        $this->assertSame('ready', $this->match($s, 1, 1)['status']);
        $this->assertSame('bye', $this->match($s, 1, 2)['result']);
        $this->assertSame('bye', $this->match($s, 1, 3)['result']);
        // Seeds 2 and 3 are both known: their quarter-final... semi-final room exists already.
        $semi = $this->match($s, 2, 1);
        $this->assertSame('ready', $semi['status']);
        $this->assertNotNull($semi['room_code']);
        $this->assertEqualsCanonicalizing([$users[1]->id, $users[2]->id], [$semi['player1_id'], $semi['player2_id']]);
        // The other semi-final waits for the 4 v 5 winner.
        $this->assertSame('pending', $this->match($s, 2, 0)['status']);
        $this->assertSame($users[0]->id, $this->match($s, 2, 0)['player1_id']);
    }

    public function test_full_bracket_to_the_champion(): void
    {
        $users = $this->players(3); // size 4: seed 1 has a bye, 2 v 3 is played
        $code = $this->tournament($users);
        $this->as($users[0])->postJson("/api/tournaments/$code/start")->assertOk();
        $s = $this->snap($code, $users[0]);
        $this->assertSame('bye', $this->match($s, 1, 0)['result']);
        $semi = $this->match($s, 1, 1);
        $this->assertEqualsCanonicalizing([$users[1]->id, $users[2]->id], [$semi['player1_id'], $semi['player2_id']]);

        // Seed 3 beats seed 2 (upset).
        $this->playMatch($semi['room_code'], $users[2], $users[1]);
        $s = $this->snap($code, $users[0]);
        $semi = $this->match($s, 1, 1);
        $this->assertSame(['done', $users[2]->id, 'normal'], [$semi['status'], $semi['winner_id'], $semi['result']]);
        $this->assertSame(1, collect($s['players'])->firstWhere('id', $users[1]->id)['eliminated_round']);

        $final = $this->match($s, 2, 0);
        $this->assertSame('ready', $final['status']);
        $this->assertEqualsCanonicalizing([$users[0]->id, $users[2]->id], [$final['player1_id'], $final['player2_id']]);
        $this->playMatch($final['room_code'], $users[0], $users[2]);

        $s = $this->snap($code, $users[0]);
        $this->assertSame('finished', $s['status']);
        $this->assertSame($users[0]->id, $s['champion_id']);
        $this->assertSame(2, collect($s['players'])->firstWhere('id', $users[2]->id)['eliminated_round']);
    }

    public function test_leaving_a_running_match_is_a_forfeit(): void
    {
        $users = $this->players(3);
        $code = $this->tournament($users);
        $this->as($users[0])->postJson("/api/tournaments/$code/start");
        $semi = $this->match($this->snap($code, $users[0]), 1, 1);
        $room = $semi['room_code'];
        $this->as($users[1])->postJson("/api/rooms/$room/join")->assertOk();
        $this->as($users[2])->postJson("/api/rooms/$room/join")->assertOk();

        // Seed 2 leads, then quits: the player who stays still goes through.
        $letter = $this->as($users[1])->getJson("/api/rooms/$room")->json('room.round.letter');
        $this->travel(5)->seconds();
        $this->as($users[1])->postJson("/api/rooms/$room/stop", ['answers' => $this->grid($letter)])->assertOk();
        $this->as($users[2])->postJson("/api/rooms/$room/answers", ['answers' => []]);
        $this->as($users[1])->postJson("/api/tournaments/$code/leave")->assertNoContent();

        $m = $this->match($this->snap($code, $users[2]), 1, 1);
        $this->assertSame(['done', $users[2]->id, 'forfeit'], [$m['status'], $m['winner_id'], $m['result']]);
    }

    public function test_no_show_walkover_and_seed_tiebreak(): void
    {
        $users = $this->players(4);
        $code = $this->tournament($users, 4);
        $s = $this->snap($code, $users[0]);
        // 1 v 4 and 2 v 3. Only seed 4 shows up in the first; nobody in the second.
        $a = $this->match($s, 1, 0);
        $b = $this->match($s, 1, 1);
        $this->as($users[3])->postJson("/api/rooms/{$a['room_code']}/join")->assertOk();

        $this->travel(TournamentService::READY_SECONDS - 5)->seconds();
        $this->assertSame('ready', $this->match($this->snap($code, $users[0]), 1, 0)['status']); // not yet
        $this->travel(10)->seconds();
        $s = $this->snap($code, $users[0]);
        $a = $this->match($s, 1, 0);
        $b = $this->match($s, 1, 1);
        $this->assertSame(['done', $users[3]->id, 'walkover'], [$a['status'], $a['winner_id'], $a['result']]);
        $this->assertSame(['done', $users[1]->id, 'walkover'], [$b['status'], $b['winner_id'], $b['result']]); // better seed
        $this->assertSame('ready', $this->match($s, 2, 0)['status']);

        // A late player cannot open a settled match.
        $this->as($users[0])->postJson("/api/rooms/{$a['room_code']}/join")->assertStatus(409);
    }

    public function test_tied_match_goes_to_sudden_death_then_to_the_better_seed(): void
    {
        $users = $this->players(4);
        $code = $this->tournament($users, 4);
        $semi = $this->match($this->snap($code, $users[0]), 1, 1); // seeds 2 v 3
        $room = $semi['room_code'];
        $this->as($users[1])->postJson("/api/rooms/$room/join")->assertOk();
        $this->as($users[2])->postJson("/api/rooms/$room/join")->assertOk();

        $sawSuddenDeath = false;
        for ($i = 0; $i < 7; $i++) {
            $r = $this->as($users[1])->getJson("/api/rooms/$room")->json('room');
            if ($r['status'] === 'finished') {
                break;
            }
            $sawSuddenDeath = $sawSuddenDeath || $r['sudden_death'];
            $this->assertSame('Cup', $r['tournament']['name']);
            $this->travel(5)->seconds();
            $junk = ['animal' => '#', 'country' => '#', 'city' => '#']; // never valid
            $this->as($users[1])->postJson("/api/rooms/$room/stop", ['answers' => $junk])->assertOk();
            $this->as($users[2])->postJson("/api/rooms/$room/answers", ['answers' => $junk]);
            $this->travel(RoomService::TOURNAMENT_REVIEW_SECONDS + 1)->seconds();
        }
        $this->assertTrue($sawSuddenDeath);
        $r = $this->as($users[1])->getJson("/api/rooms/$room")->json('room');
        $this->assertSame('finished', $r['status']);
        $this->assertSame(5, $r['current_round']); // 3 + 2 sudden death rounds
        $m = $this->match($this->snap($code, $users[0]), 1, 1);
        $this->assertSame(['tiebreak', $users[1]->id], [$m['result'], $m['winner_id']]); // seed 2 beats seed 3
    }

    public function test_match_rooms_are_closed_and_automatic(): void
    {
        $users = $this->players(4);
        $code = $this->tournament($users, 4);
        $room = $this->match($this->snap($code, $users[0]), 1, 1)['room_code'];
        $stranger = User::factory()->create();
        $this->as($stranger)->postJson("/api/rooms/$room/join")->assertStatus(403)->assertJsonPath('message', 'not_in_tournament_match');
        $this->as($users[1])->postJson("/api/rooms/$room/join")->assertOk();
        $this->as($users[2])->postJson("/api/rooms/$room/join")->assertOk();
        // Players cannot steer the match: it starts and advances by itself.
        $this->as($users[1])->postJson("/api/rooms/$room/start")->assertStatus(409);
        $this->as($users[1])->postJson("/api/rooms/$room/next")->assertStatus(409);
        $this->as($users[1])->patchJson("/api/rooms/$room/settings", ['rounds' => 1])->assertStatus(409);
        $this->assertSame('playing', $this->as($users[1])->getJson("/api/rooms/$room")->json('room.status'));
        // No contests in a 1 v 1: the dictionary decides.
        $letter = $this->as($users[1])->getJson("/api/rooms/$room")->json('room.round.letter');
        $this->travel(5)->seconds();
        $this->as($users[1])->postJson("/api/rooms/$room/stop", ['answers' => ['animal' => $letter.'qqq', 'country' => 'x', 'city' => 'y']]);
        $r = $this->as($users[2])->postJson("/api/rooms/$room/answers", ['answers' => []])->json('room');
        $id = $r['results']['answers'][$users[1]->id]['animal']['id'];
        $this->as($users[1])->postJson("/api/answers/$id/contest")->assertStatus(409);
        // The match does not appear in the public matchmaking.
        $this->as($stranger)->postJson('/api/matchmaking', ['language' => 'fr'])->assertOk();
        $this->assertNotSame($room, $this->as($stranger)->postJson('/api/matchmaking', ['language' => 'fr'])->json('room.code'));
    }

    public function test_channel_is_for_registered_players_only(): void
    {
        $users = $this->players(3);
        $code = $this->tournament($users);
        config(['broadcasting.default' => 'reverb']);
        app(BroadcastManager::class)->forgetDrivers();
        require base_path('routes/channels.php');
        $this->as($users[1])->postJson('/api/broadcasting/auth', ['socket_id' => '1.1', 'channel_name' => "private-tournament.$code"])->assertOk();
        $this->as(User::factory()->create())->postJson('/api/broadcasting/auth', ['socket_id' => '1.1', 'channel_name' => "private-tournament.$code"])->assertForbidden();
    }
}
