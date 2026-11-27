<?php

namespace App\Game;

use App\Events\TournamentEvent;
use App\Events\UserEvent;
use App\Jobs\SyncRoom;
use App\Models\Room;
use App\Models\Tournament;
use App\Models\TournamentMatch;
use App\Models\TournamentPlayer;
use App\Models\User;
use App\Services\Push\PushNotifier;
use Illuminate\Support\Facades\DB;

/**
 * Single elimination, 1 v 1. Every match is a normal Room (3 rounds) played
 * through RoomService; this class builds the bracket and moves winners on.
 *
 * Lock order is always room -> match -> parent match, never the other way
 * round, and never two rooms at once.
 */
class TournamentService
{
    public const MIN_PLAYERS = 3;

    public const MAX_PLAYERS = 16;

    /** Seconds both players get to open a match before a walkover. */
    public const READY_SECONDS = 120;

    public const MATCH_ROUNDS = 3;

    public function __construct(private Snapshot $snapshots) {}

    // ---------------------------------------------------------- registration

    public function create(User $host, array $data): Tournament
    {
        return DB::transaction(function () use ($host, $data) {
            $categories = $data['category_ids'] ?? RoomService::DEFAULT_CATEGORIES;
            abort_if(count($categories) < 3, 422, 'min_three_categories');
            $t = Tournament::create([
                'code' => $this->newCode(),
                'host_id' => $host->id,
                'name' => mb_substr(trim($data['name'] ?? '') ?: $host->name.' Cup', 0, 40),
                'language' => $data['language'] ?? $host->language,
                'max_players' => (int) ($data['max_players'] ?? 8),
                'settings' => [
                    'category_ids' => array_values(array_unique($categories)),
                    'round_seconds' => (int) ($data['round_seconds'] ?? 60),
                ],
            ]);
            $t->players()->create(['user_id' => $host->id]);

            return $t;
        });
    }

    private function newCode(): string
    {
        $alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
        do {
            $code = '';
            for ($i = 0; $i < 6; $i++) {
                $code .= $alphabet[random_int(0, strlen($alphabet) - 1)];
            }
        } while (Tournament::where('code', $code)->exists());

        return $code;
    }

    public function join(Tournament $t, User $user): Tournament
    {
        return DB::transaction(function () use ($t, $user) {
            $t = Tournament::lockForUpdate()->find($t->id);
            if ($t->hasPlayer($user)) {
                return $t;
            }
            abort_unless($t->status === 'registering', 409, 'tournament_started');
            abort_if($t->players()->count() >= $t->max_players, 409, 'tournament_full');
            $t->players()->create(['user_id' => $user->id]);
            $this->broadcast($t, 'tournament.updated');
            if ($t->players()->count() >= $t->max_players) {
                $this->begin($t);
            }

            return $t;
        });
    }

    public function leave(Tournament $t, User $user): void
    {
        DB::transaction(function () use ($t, $user) {
            $t = Tournament::lockForUpdate()->find($t->id);
            if ($t->status === 'registering') {
                $t->players()->where('user_id', $user->id)->delete();
                $left = $t->players()->orderBy('id')->first();
                if (! $left) {
                    $t->update(['status' => 'cancelled']);
                } elseif ($t->host_id === $user->id) {
                    $t->update(['host_id' => $left->user_id]);
                }
                $this->broadcast($t, 'tournament.updated');

                return;
            }
            if ($t->status !== 'running') {
                return;
            }
            // Running: leaving the open match is a forfeit; otherwise the
            // no-show deadline decides.
            $match = $t->matches()->where('status', 'ready')
                ->where(fn ($q) => $q->where('player1_id', $user->id)->orWhere('player2_id', $user->id))
                ->first();
            if ($match?->room_id) {
                $room = Room::find($match->room_id);
                if ($room && $room->status === 'playing') {
                    app(RoomService::class)->leave($room, $user);
                }
            }
        });
    }

    public function start(Tournament $t, User $user): Tournament
    {
        abort_unless($t->host_id === $user->id, 403, 'host_only');

        return DB::transaction(function () use ($t) {
            $t = Tournament::lockForUpdate()->find($t->id);
            abort_unless($t->status === 'registering', 409, 'tournament_started');
            abort_if($t->players()->count() < self::MIN_PLAYERS, 422, 'need_three_players');
            $this->begin($t);

            return $t;
        });
    }

    // ---------------------------------------------------------------- bracket

    /** Standard bracket order: [1, 8, 4, 5, 2, 7, 3, 6] for 8. Neighbours meet. */
    public static function seedOrder(int $size): array
    {
        if ($size === 1) {
            return [1];
        }
        $order = [];
        foreach (self::seedOrder(intdiv($size, 2)) as $seed) {
            $order[] = $seed;
            $order[] = $size + 1 - $seed;
        }

        return $order;
    }

    private function begin(Tournament $t): void
    {
        $players = $t->players()->with('user')->get()
            ->shuffle() // random among equal xp
            ->sortByDesc(fn (TournamentPlayer $p) => $p->user->xp)
            ->values();
        $count = $players->count();
        $size = 1;
        while ($size < $count) {
            $size *= 2;
        }
        foreach ($players as $i => $p) {
            $p->update(['seed' => $i + 1]);
        }
        $t->update(['status' => 'running', 'size' => $size, 'started_at' => now()]);

        $bySeed = $players->mapWithKeys(fn ($p, $i) => [$i + 1 => $p->user_id]);
        $order = self::seedOrder($size);
        $rounds = (int) log($size, 2);
        for ($round = 1; $round <= $rounds; $round++) {
            for ($slot = 0; $slot < $size / (2 ** $round); $slot++) {
                $data = ['tournament_id' => $t->id, 'round' => $round, 'slot' => $slot];
                if ($round === 1) {
                    $data['player1_id'] = $bySeed[$order[$slot * 2]] ?? null;
                    $data['player2_id'] = $bySeed[$order[$slot * 2 + 1]] ?? null;
                }
                TournamentMatch::create($data);
            }
        }
        // Byes first (they cascade), then rooms for the real matches.
        foreach ($t->matches()->where('round', 1)->orderBy('slot')->get() as $m) {
            $m->refresh();
            if ($m->status === 'done') {
                continue;
            }
            if ($m->player1_id && ! $m->player2_id) {
                $this->setWinner($m, $m->player1_id, 'bye');
            } elseif ($m->player1_id && $m->player2_id) {
                $this->createMatchRoom($m);
            }
        }
        $this->broadcast($t->refresh(), 'tournament.started');
    }

    private function createMatchRoom(TournamentMatch $match): void
    {
        if ($match->room_id) {
            return;
        }
        $t = $match->tournament;
        $room = Room::create([
            'code' => Room::newCode(),
            'host_id' => $match->player1_id,
            'visibility' => 'tournament',
            'mode' => 'classic',
            'language' => $t->language,
            'settings' => [
                'category_ids' => $t->settings['category_ids'],
                'custom_categories' => [],
                'round_seconds' => $t->settings['round_seconds'],
                'rounds' => self::MATCH_ROUNDS,
                'full_alphabet' => false,
                'exclude_hard' => true,
                'max_players' => 2,
            ],
            'used_letters' => [],
            'tournament_match_id' => $match->id,
        ]);
        // Both seats are reserved but "not arrived": left_at is set until the
        // player opens the match (RoomService::join reactivates the seat).
        foreach ([$match->player1_id, $match->player2_id] as $uid) {
            $room->players()->create(['user_id' => $uid, 'left_at' => now()]);
        }
        $match->update([
            'room_id' => $room->id,
            'status' => 'ready',
            'ready_until' => now()->addSeconds(self::READY_SECONDS),
        ]);
        SyncRoom::dispatch($room->id)->delay(now()->addSeconds(self::READY_SECONDS + 1));

        $push = app(PushNotifier::class);
        foreach ([$match->player1_id, $match->player2_id] as $uid) {
            $payload = ['tournament' => $t->code, 'code' => $room->code, 'round' => $match->round];
            event(new UserEvent($uid, 'match.ready', $payload));
            $user = User::find($uid);
            $push->send($user, $t->name, $user->language === 'fr' ? 'Ton match est prêt !' : 'Your match is ready!', [
                'type' => 'match_ready', 'tournament' => $t->code, 'code' => $room->code,
            ]);
        }
    }

    // ------------------------------------------------------------ advancement

    /** A match room finished (called by RoomService with the room locked). */
    public function matchFinished(Room $room): void
    {
        DB::transaction(function () use ($room) {
            $match = TournamentMatch::lockForUpdate()->find($room->tournament_match_id);
            if (! $match || $match->status === 'done') {
                return; // idempotent
            }
            $seeds = TournamentPlayer::where('tournament_id', $match->tournament_id)->pluck('seed', 'user_id');
            $players = $room->players()->get();
            // Present players first, then score, then the better seed.
            $sorted = $players->sort(function ($a, $b) use ($seeds) {
                return [$a->left_at !== null, -$a->score, $seeds[$a->user_id] ?? 99]
                    <=> [$b->left_at !== null, -$b->score, $seeds[$b->user_id] ?? 99];
            })->values();
            $left = $players->filter(fn ($p) => $p->left_at !== null)->count();
            $result = match (true) {
                $left > 0 && $left < $players->count() => 'forfeit',
                $players->count() === 2 && $players[0]->score === $players[1]->score => 'tiebreak',
                default => 'normal',
            };
            $this->setWinner($match, $sorted->first()->user_id, $result);
        });
    }

    /** Nobody (or only one player) opened the match in time. */
    public function resolveNoShow(Room $room): void
    {
        DB::transaction(function () use ($room) {
            $match = TournamentMatch::lockForUpdate()->find($room->tournament_match_id);
            if (! $match || $match->status === 'done') {
                return;
            }
            $arrived = $room->activePlayers()->pluck('user_id');
            $seeds = TournamentPlayer::where('tournament_id', $match->tournament_id)->pluck('seed', 'user_id');
            $winner = $arrived->count() === 1
                ? $arrived->first()
                : collect([$match->player1_id, $match->player2_id])->sortBy(fn ($id) => $seeds[$id] ?? 99)->first();
            $room->update(['status' => 'finished']);
            $this->setWinner($match, $winner, 'walkover');
        });
    }

    private function setWinner(TournamentMatch $match, int $winnerId, string $result): void
    {
        $match->update(['winner_id' => $winnerId, 'status' => 'done', 'result' => $result, 'ready_until' => null]);
        $loser = $match->player1_id === $winnerId ? $match->player2_id : $match->player1_id;
        if ($loser) {
            TournamentPlayer::where('tournament_id', $match->tournament_id)->where('user_id', $loser)
                ->update(['eliminated_round' => $match->round]);
        }
        $t = Tournament::find($match->tournament_id);
        if ($match->round >= $t->roundCount()) {
            $t->update(['status' => 'finished', 'champion_id' => $winnerId, 'finished_at' => now()]);
            $this->broadcast($t, 'tournament.finished');

            return;
        }
        $parent = TournamentMatch::lockForUpdate()
            ->where('tournament_id', $match->tournament_id)
            ->where('round', $match->round + 1)
            ->where('slot', $match->slot >> 1)
            ->first();
        $parent->update([($match->slot & 1) === 0 ? 'player1_id' : 'player2_id' => $winnerId]);
        $parent->refresh();
        if ($parent->player1_id && $parent->player2_id) {
            $this->createMatchRoom($parent);
        }
        $this->broadcast($t, 'tournament.updated');
    }

    // ------------------------------------------------------------------ output

    /** Re-checks the deadlines of the open matches (read on every GET). */
    public function sync(Tournament $t): void
    {
        if ($t->status !== 'running') {
            return;
        }
        $rooms = app(RoomService::class);
        foreach ($t->matches()->where('status', 'ready')->whereNotNull('room_id')->get() as $m) {
            $room = Room::find($m->room_id);
            if ($room) {
                $rooms->sync($room);
            }
        }
    }

    public function snapshot(Tournament $t): array
    {
        $t->refresh();
        $players = $t->players()->with('user')->orderBy('id')->get();
        $codes = Room::whereIn('id', $t->matches()->whereNotNull('room_id')->pluck('room_id'))->pluck('code', 'id');

        return [
            'code' => $t->code,
            'name' => $t->name,
            'status' => $t->status,
            'language' => $t->language,
            'host_id' => $t->host_id,
            'max_players' => $t->max_players,
            'size' => $t->size,
            'rounds' => $t->roundCount(),
            'champion_id' => $t->champion_id,
            'settings' => $t->settings,
            'players' => $players->map(fn ($p) => $p->user->card() + [
                'seed' => $p->seed,
                'eliminated_round' => $p->eliminated_round,
            ])->values()->all(),
            'matches' => $t->matches()->orderBy('round')->orderBy('slot')->get()->map(fn ($m) => [
                'id' => $m->id,
                'round' => $m->round,
                'slot' => $m->slot,
                'player1_id' => $m->player1_id,
                'player2_id' => $m->player2_id,
                'winner_id' => $m->winner_id,
                'status' => $m->status,
                'result' => $m->result,
                'room_code' => $m->room_id ? ($codes[$m->room_id] ?? null) : null,
                'ready_until' => $m->ready_until?->getTimestampMs(),
            ])->all(),
            'server_now' => RoomService::serverNow(),
        ];
    }

    public function forUser(User $user): array
    {
        return Tournament::whereIn('id', TournamentPlayer::where('user_id', $user->id)->pluck('tournament_id'))
            ->latest('id')->limit(20)->get()
            ->map(fn ($t) => [
                'code' => $t->code, 'name' => $t->name, 'status' => $t->status,
                'players' => $t->players()->count(), 'max_players' => $t->max_players,
                'champion_id' => $t->champion_id,
            ])->all();
    }

    private function broadcast(Tournament $t, string $name): void
    {
        event(new TournamentEvent($t->code, $name, ['tournament' => $this->snapshot($t)]));
    }
}
