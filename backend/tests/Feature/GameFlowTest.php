<?php

namespace Tests\Feature;

use App\Game\Dictionary;
use App\Game\RoomService;
use App\Game\Text;
use App\Models\Answer;
use App\Models\LearnedWord;
use App\Models\Room;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Queue;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class GameFlowTest extends TestCase
{
    use RefreshDatabase;

    private const CATS = ['animal', 'country', 'fruit'];

    protected function setUp(): void
    {
        parent::setUp();
        Queue::fake();
        Dictionary::flush();
    }

    private function as(User $u): static
    {
        Sanctum::actingAs($u);

        return $this;
    }

    /** A valid word of the category for the letter, from the dictionary. */
    private function word(string $cat, string $letter): string
    {
        $words = json_decode(file_get_contents(resource_path('dict/fr.json')), true)['categories'][$cat]['words'];
        foreach ($words as $w) {
            if (Text::firstLetter($w) === $letter) {
                return $w;
            }
        }

        return $letter.'zzz';
    }

    private function grid(string $letter, ?string $fruit = null): array
    {
        $g = [];
        foreach (self::CATS as $c) {
            $g[$c] = $this->word($c, $letter);
        }
        if ($fruit !== null) {
            $g['fruit'] = $fruit;
        }

        return $g;
    }

    private function room(string $code): array
    {
        return $this->getJson("/api/rooms/$code")->assertOk()->json('room');
    }

    public function test_guest_signup_and_profile(): void
    {
        $res = $this->postJson('/api/auth/guest', ['name' => 'Léa', 'avatar' => 'p03', 'country' => 'fr', 'language' => 'fr'])
            ->assertCreated();
        $token = $res->json('token');
        $this->assertSame('FR', $res->json('user.country'));
        $this->assertSame(6, strlen($res->json('user.friend_code')));

        $this->withToken($token)->patchJson('/api/me', ['name' => 'Léa B'])->assertOk()
            ->assertJsonPath('user.name', 'Léa B');
        $this->withToken($token)->postJson('/api/auth/register', ['email' => 'lea@example.com', 'password' => 'secret123'])
            ->assertJsonPath('user.has_account', true);
        $this->postJson('/api/auth/login', ['email' => 'lea@example.com', 'password' => 'secret123'])
            ->assertOk()->assertJsonStructure(['token']);
    }

    public function test_full_two_player_game(): void
    {
        [$host, $guest] = User::factory()->count(2)->create();

        $code = $this->as($host)->postJson('/api/rooms', [
            'category_ids' => ['animal', 'country'],
            'custom_categories' => ['Fruit perso'],
            'rounds' => 2,
            'round_seconds' => 60,
        ])->assertCreated()->json('room.code');
        // Custom categories are appended to the grid.
        $this->assertSame(['animal', 'country', 'custom:Fruit perso'], $this->room($code)['settings']['category_ids']);

        $this->as($host)->postJson("/api/rooms/$code/start")->assertStatus(422)->assertJsonPath('message', 'need_two_players');
        $this->as($guest)->postJson("/api/rooms/$code/join")->assertOk();
        $this->as($guest)->postJson("/api/rooms/$code/start")->assertForbidden();
        $room = $this->as($host)->postJson("/api/rooms/$code/start")->assertOk()->json('room');
        $this->assertSame('playing', $room['status']);
        $letter = $room['round']['letter'];

        // STOP before the letter animation is over is refused.
        $grid = ['animal' => $this->word('animal', $letter), 'country' => $this->word('country', $letter), 'custom:Fruit perso' => $letter.'ouf'];
        $this->as($host)->postJson("/api/rooms/$code/stop", ['answers' => $grid])->assertStatus(409);
        $this->travel(RoomService::DRAW_SECONDS + 1)->seconds();
        $this->as($host)->postJson("/api/rooms/$code/stop", ['answers' => ['animal' => 'x']])->assertStatus(422);
        $this->as($host)->postJson("/api/rooms/$code/stop", ['answers' => $grid])->assertOk()
            ->assertJsonPath('room.round.status', 'collecting')
            ->assertJsonPath('room.round.stopped_by', $host->id);

        // The other player sends answers: round is scored at once.
        $room = $this->as($guest)->postJson("/api/rooms/$code/answers", ['answers' => ['animal' => $grid['animal']]])
            ->assertOk()->json('room');
        $this->assertSame('review', $room['round']['status']);
        $mine = $room['results']['answers'][$host->id];
        $this->assertSame('shared', $mine['animal']['status']);
        $this->assertSame(5, $mine['animal']['points']);
        $this->assertSame('unique', $mine['country']['status']);
        $this->assertSame('unknown', $mine['custom:Fruit perso']['status']);

        // Contest + vote by the other player: accepted, points added.
        $answerId = $mine['custom:Fruit perso']['id'];
        $this->as($guest)->postJson("/api/answers/$answerId/contest")->assertForbidden();
        $this->as($host)->postJson("/api/answers/$answerId/contest")->assertNoContent();
        $this->as($host)->postJson("/api/answers/$answerId/vote", ['accept' => true])->assertForbidden();
        $this->as($guest)->postJson("/api/answers/$answerId/vote", ['accept' => true])->assertNoContent();
        $room = $this->room($code);
        $this->assertSame('accepted', $room['results']['answers'][$host->id]['custom:Fruit perso']['contest']);
        $this->assertSame(25, collect($room['players'])->firstWhere('id', $host->id)['score']);
        // Custom category words are not added to the shared dictionary.
        $this->assertSame(0, LearnedWord::count());

        // Round 2, nobody stops: timer runs out, then the server closes it alone.
        $this->as($guest)->postJson("/api/rooms/$code/next")->assertForbidden();
        $room = $this->as($host)->postJson("/api/rooms/$code/next")->assertOk()->json('room');
        $this->assertSame(2, $room['round']['number']);
        $this->assertNotSame($letter, $room['round']['letter']);
        $this->as($host)->postJson("/api/rooms/$code/answers", ['answers' => []])->assertStatus(409);
        $this->travel(RoomService::DRAW_SECONDS + 60 + RoomService::GRACE_SECONDS + 1)->seconds();
        $this->assertSame('review', $this->room($code)['round']['status']);

        $room = $this->as($host)->postJson("/api/rooms/$code/next")->assertOk()->json('room');
        $this->assertSame('finished', $room['status']);
        $this->assertSame($host->id, $room['ranking'][0]['user_id']);
        $this->assertSame(1, $room['ranking'][0]['rank']);
        $this->assertGreaterThan(0, $host->fresh()->xp);
        $this->assertDatabaseHas('game_results', ['user_id' => $host->id, 'won' => true, 'season' => now()->format('Y-m')]);
    }

    public function test_contest_on_builtin_category_teaches_the_dictionary(): void
    {
        [$a, $b, $c] = User::factory()->count(3)->create();
        $code = $this->as($a)->postJson('/api/rooms', ['category_ids' => self::CATS])->json('room.code');
        $this->as($b)->postJson("/api/rooms/$code/join");
        $this->as($c)->postJson("/api/rooms/$code/join");
        $letter = $this->as($a)->postJson("/api/rooms/$code/start")->json('room.round.letter');
        $this->travel(5)->seconds();
        $invented = $letter.'oubidouxx';
        $this->as($a)->postJson("/api/rooms/$code/stop", ['answers' => $this->grid($letter, $invented)]);
        $this->as($b)->postJson("/api/rooms/$code/answers", ['answers' => []]);
        $room = $this->as($c)->postJson("/api/rooms/$code/answers", ['answers' => []])->json('room');
        $id = $room['results']['answers'][$a->id]['fruit']['id'];

        $this->as($a)->postJson("/api/answers/$id/contest");
        // 1 yes out of 2 voters is not a majority yet.
        $this->as($b)->postJson("/api/answers/$id/vote", ['accept' => true]);
        $this->assertSame('open', Answer::find($id)->contest);
        $this->as($c)->postJson("/api/answers/$id/vote", ['accept' => true]);
        $this->assertSame('accepted', Answer::find($id)->contest);
        $this->assertDatabaseHas('learned_words', ['category_id' => 'fruit', 'word' => $invented]);

        Dictionary::flush();
        $this->assertSame('exact', Dictionary::for('fr')->lookup('fruit', $invented)[0]);
    }

    public function test_rejected_contest(): void
    {
        [$a, $b] = User::factory()->count(2)->create();
        $code = $this->as($a)->postJson('/api/rooms', ['category_ids' => self::CATS])->json('room.code');
        $this->as($b)->postJson("/api/rooms/$code/join");
        $letter = $this->as($a)->postJson("/api/rooms/$code/start")->json('room.round.letter');
        $this->travel(5)->seconds();
        $this->as($a)->postJson("/api/rooms/$code/stop", ['answers' => $this->grid($letter, $letter.'qqqq')]);
        $room = $this->as($b)->postJson("/api/rooms/$code/answers", ['answers' => []])->json('room');
        $id = $room['results']['answers'][$a->id]['fruit']['id'];
        $this->as($a)->postJson("/api/answers/$id/contest");
        $this->as($b)->postJson("/api/answers/$id/vote", ['accept' => false]);
        $this->assertSame('rejected', Answer::find($id)->contest);
        $this->assertSame(0, Answer::find($id)->points);
    }

    public function test_full_alphabet_plays_every_letter_once(): void
    {
        [$a, $b] = User::factory()->count(2)->create();
        $code = $this->as($a)->postJson('/api/rooms', ['category_ids' => self::CATS, 'full_alphabet' => true, 'round_seconds' => 30])
            ->json('room.code');
        $this->as($b)->postJson("/api/rooms/$code/join");
        $room = $this->as($a)->postJson("/api/rooms/$code/start")->json('room');
        $this->assertSame(26, $room['total_rounds']);

        $letters = [];
        for ($i = 0; $i < 26; $i++) {
            $letters[] = $room['round']['letter'];
            $this->travel(5)->seconds();
            $this->as($a)->postJson("/api/rooms/$code/stop", ['answers' => ['animal' => 'a', 'country' => 'b', 'fruit' => 'c']]);
            $this->as($b)->postJson("/api/rooms/$code/answers", ['answers' => []]);
            $room = $this->as($a)->postJson("/api/rooms/$code/next")->json('room');
        }
        sort($letters);
        $this->assertSame(range('A', 'Z'), $letters);
        $this->assertSame('finished', $room['status']);
    }

    public function test_teams_mode(): void
    {
        $users = User::factory()->count(4)->create();
        $code = $this->as($users[0])->postJson('/api/rooms', ['category_ids' => self::CATS, 'mode' => 'teams', 'rounds' => 1])
            ->json('room.code');
        foreach ($users->slice(1) as $u) {
            $this->as($u)->postJson("/api/rooms/$code/join");
        }
        $room = $this->as($users[0])->postJson("/api/rooms/$code/start")->json('room');
        $teams = collect($room['players'])->countBy('team')->all();
        $this->assertSame([1 => 2, 2 => 2], collect($teams)->sortKeys()->all());

        $letter = $room['round']['letter'];
        $this->travel(5)->seconds();
        $this->as($users[0])->postJson("/api/rooms/$code/stop", ['answers' => $this->grid($letter)]);
        foreach ($users->slice(1) as $u) {
            $this->as($u)->postJson("/api/rooms/$code/answers", ['answers' => []]);
        }
        $room = $this->as($users[0])->postJson("/api/rooms/$code/next")->json('room');
        $this->assertSame('finished', $room['status']);
        $winnerTeam = collect($room['players'])->firstWhere('id', $users[0]->id)['team'];
        foreach ($room['ranking'] as $row) {
            $this->assertSame($row['team'] === $winnerTeam ? 1 : 2, $row['rank']);
        }
    }

    public function test_matchmaking_groups_strangers_and_autostarts(): void
    {
        $users = User::factory()->count(7)->create();
        $codes = [];
        foreach ($users as $u) {
            $codes[] = $this->as($u)->postJson('/api/matchmaking', ['language' => 'fr'])->assertOk()->json('room.code');
        }
        // 6 players fill the first public room, which starts; the 7th opens a new one.
        $this->assertCount(6, array_filter($codes, fn ($c) => $c === $codes[0]));
        $this->assertNotSame($codes[0], $codes[6]);
        $this->assertSame('playing', Room::where('code', $codes[0])->first()->status);

        // A waiting public room with 2 players starts by itself after a while.
        $this->as(User::factory()->create())->postJson('/api/matchmaking', ['language' => 'fr']);
        $this->travel(RoomService::PUBLIC_AUTOSTART_SECONDS + 1)->seconds();
        $this->assertSame('playing', $this->room($codes[6])['status']);
    }

    public function test_leaving_hands_over_host_and_ends_lonely_games(): void
    {
        [$a, $b] = User::factory()->count(2)->create();
        $code = $this->as($a)->postJson('/api/rooms', ['category_ids' => self::CATS])->json('room.code');
        $this->as($b)->postJson("/api/rooms/$code/join");
        $this->as($a)->postJson("/api/rooms/$code/leave")->assertNoContent();
        $this->assertSame($b->id, $this->as($b)->room($code)['host_id']);
        $this->as($a)->postJson("/api/rooms/$code/join");
        $this->as($b)->postJson("/api/rooms/$code/start");
        $this->as($b)->postJson("/api/rooms/$code/leave");
        $this->assertSame('finished', $this->as($a)->room($code)['status']);
    }

    public function test_chat_requires_membership(): void
    {
        [$a, $b] = User::factory()->count(2)->create();
        $code = $this->as($a)->postJson('/api/rooms', ['category_ids' => self::CATS])->json('room.code');
        $this->as($a)->postJson("/api/rooms/$code/messages", ['body' => 'Salut !'])->assertCreated();
        $this->as($b)->postJson("/api/rooms/$code/messages", ['body' => 'Hey'])->assertForbidden();
        $this->as($a)->getJson("/api/rooms/$code")->assertJsonPath('messages.0.body', 'Salut !');
    }

    public function test_room_validation(): void
    {
        $a = User::factory()->create();
        $this->as($a)->postJson('/api/rooms', ['category_ids' => ['animal']])->assertStatus(422);
        $this->as($a)->postJson('/api/rooms', ['category_ids' => ['nope', 'animal', 'city']])->assertStatus(422);
        $this->as($a)->postJson('/api/rooms', ['round_seconds' => 5])->assertStatus(422);
        $this->as($a)->getJson('/api/rooms/ZZZZZZ')->assertNotFound();
    }
}
