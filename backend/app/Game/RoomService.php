<?php

namespace App\Game;

use App\Events\RoomEvent;
use App\Jobs\SyncRoom;
use App\Models\Answer;
use App\Models\ContestVote;
use App\Models\GameResult;
use App\Models\LearnedWord;
use App\Models\Message;
use App\Models\Room;
use App\Models\RoomPlayer;
use App\Models\Round;
use App\Models\RoundSubmission;
use App\Models\User;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

/**
 * Server-authoritative game rules. Clients only send intents (stop, answers,
 * votes); the server draws letters, keeps time and scores.
 */
class RoomService
{
    /** Seconds of letter draw animation before typing starts. */
    public const DRAW_SECONDS = 4;

    /** Seconds the others get to send their answers after a STOP. */
    public const GRACE_SECONDS = 5;

    /** A public room starts by itself after this many seconds with 2+ players. */
    public const PUBLIC_AUTOSTART_SECONDS = 45;

    /** Review time between two rounds of a tournament match. */
    public const TOURNAMENT_REVIEW_SECONDS = 12;

    public const SUDDEN_DEATH_ROUNDS = 2;

    public const DEFAULT_CATEGORIES = ['first_name', 'country', 'city', 'animal', 'job', 'fruit', 'object', 'brand'];

    public function __construct(private Snapshot $snapshots) {}

    // ---------------------------------------------------------------- lobby

    public function create(User $host, array $settings, string $visibility = 'private'): Room
    {
        return DB::transaction(function () use ($host, $settings, $visibility) {
            $room = Room::create([
                'code' => Room::newCode(),
                'host_id' => $host->id,
                'visibility' => $visibility,
                'mode' => $settings['mode'] ?? 'classic',
                'language' => $settings['language'] ?? $host->language,
                'settings' => $this->normalizeSettings($settings),
                'used_letters' => [],
            ]);
            $room->players()->create(['user_id' => $host->id]);

            return $room;
        });
    }

    public function normalizeSettings(array $s): array
    {
        $custom = array_values(array_unique(array_filter(array_map(
            fn ($n) => mb_substr(trim((string) $n), 0, 28),
            $s['custom_categories'] ?? [],
        ))));
        $ids = array_values(array_unique(array_merge(
            $s['category_ids'] ?? self::DEFAULT_CATEGORIES,
            array_map(fn ($n) => Room::customId($n), $custom),
        )));

        return [
            'category_ids' => $ids,
            'custom_categories' => $custom,
            'round_seconds' => (int) ($s['round_seconds'] ?? 90),
            'rounds' => (int) ($s['rounds'] ?? 5),
            'full_alphabet' => (bool) ($s['full_alphabet'] ?? false),
            'exclude_hard' => (bool) ($s['exclude_hard'] ?? true),
            'max_players' => (int) ($s['max_players'] ?? 8),
        ];
    }

    public function join(Room $room, User $user): Room
    {
        return DB::transaction(function () use ($room, $user) {
            $room = Room::lockForUpdate()->find($room->id);
            $existing = $room->players()->where('user_id', $user->id)->first();
            if ($existing && ! $existing->left_at) {
                return $room;
            }
            // A tournament match is only for the two players of the bracket.
            abort_if($room->isTournament() && ! $existing, 403, 'not_in_tournament_match');
            if ($room->status !== 'waiting') {
                // A player who dropped out can come back mid-game.
                abort_unless($existing && $room->status === 'playing', 409, 'game_already_started');
            }
            abort_if(
                ! $existing && $room->activePlayers()->count() >= $room->settings['max_players'],
                409,
                'room_full',
            );
            if ($existing) {
                $existing->update(['left_at' => null]);
            } else {
                $room->players()->create(['user_id' => $user->id]);
            }
            $this->broadcast($room, 'player.joined', ['user' => $user->card()]);
            if (($room->visibility === 'public' || $room->isTournament())
                && $room->status === 'waiting'
                && $room->activePlayers()->count() >= $room->settings['max_players']) {
                $this->begin($room);
            }

            return $room;
        });
    }

    /** Joins the oldest open public room of this language, or opens one. */
    public function matchmake(User $user, string $language): Room
    {
        $room = Room::where('visibility', 'public')
            ->where('status', 'waiting')
            ->where('language', $language)
            ->oldest()
            ->get()
            ->first(fn (Room $r) => $r->hasPlayer($user)
                || $r->activePlayers()->count() < $r->settings['max_players']);

        if ($room) {
            return $this->join($room, $user);
        }

        return $this->create($user, ['language' => $language, 'max_players' => 6], 'public');
    }

    public function updateSettings(Room $room, User $user, array $settings): Room
    {
        abort_unless($room->host_id === $user->id, 403, 'host_only');
        abort_if($room->isTournament(), 409, 'tournament_room');
        abort_unless($room->status === 'waiting', 409, 'game_already_started');
        $room->update([
            'settings' => $this->normalizeSettings($settings + $room->settings),
            'mode' => $settings['mode'] ?? $room->mode,
        ]);
        $this->broadcast($room, 'room.updated');

        return $room;
    }

    public function start(Room $room, User $user): Room
    {
        abort_unless($room->host_id === $user->id, 403, 'host_only');

        return DB::transaction(function () use ($room) {
            $room = Room::lockForUpdate()->find($room->id);
            abort_if($room->isTournament(), 409, 'tournament_room');
            abort_unless($room->status === 'waiting', 409, 'game_already_started');
            abort_if($room->activePlayers()->count() < 2, 422, 'need_two_players');
            $this->begin($room);

            return $room;
        });
    }

    private function begin(Room $room): void
    {
        if ($room->mode === 'teams') {
            $players = $room->activePlayers()->get()->shuffle()->values();
            foreach ($players as $i => $p) {
                $p->update(['team' => $i % 2 + 1]);
            }
        }
        $room->update(['status' => 'playing']);
        $this->newRound($room);
    }

    // --------------------------------------------------------------- rounds

    private function newRound(Room $room): Round
    {
        $pool = array_values(array_diff($room->letterPool(), $room->used_letters));
        if ($pool === []) {
            $pool = $room->letterPool();
        }
        $letter = $pool[random_int(0, count($pool) - 1)];
        $startsAt = now()->addSeconds(self::DRAW_SECONDS);
        $round = $room->rounds()->create([
            'number' => $room->current_round + 1,
            'letter' => $letter,
            'starts_at' => $startsAt,
            'ends_at' => $startsAt->copy()->addSeconds($room->settings['round_seconds']),
        ]);
        $room->update([
            'current_round' => $round->number,
            'used_letters' => [...$room->used_letters, $letter],
        ]);
        SyncRoom::dispatch($room->id)->delay($round->ends_at->copy()->addSeconds(self::GRACE_SECONDS + 1));
        $this->broadcast($room, 'round.started');

        return $round;
    }

    private function activeRound(Room $room): Round
    {
        $round = $room->currentRound;
        abort_unless($room->status === 'playing' && $round, 409, 'no_round');

        return $round;
    }

    /** A player with a full grid calls STOP. */
    public function stop(Room $room, User $user, array $answers): Round
    {
        return DB::transaction(function () use ($room, $user, $answers) {
            $room = Room::lockForUpdate()->find($room->id);
            $round = $this->activeRound($room);
            abort_unless($round->status === 'playing', 409, 'round_not_playing');
            abort_if(now()->lt($round->starts_at), 409, 'round_not_started');
            foreach ($room->categoryIds() as $cat) {
                abort_if(trim((string) ($answers[$cat] ?? '')) === '', 422, 'grid_not_full');
            }
            $this->saveAnswers($round, $user, $answers);
            $round->update([
                'status' => 'collecting',
                'stopped_by' => $user->id,
                'collect_until' => now()->addSeconds(self::GRACE_SECONDS),
            ]);
            SyncRoom::dispatch($room->id)->delay(now()->addSeconds(self::GRACE_SECONDS + 1));
            $this->broadcast($room, 'round.stopped', ['by' => $user->card()]);
            $this->finalizeIfComplete($room, $round);

            return $round;
        });
    }

    /** Answers sent after a STOP or when the timer runs out. */
    public function submit(Room $room, User $user, array $answers): Round
    {
        return DB::transaction(function () use ($room, $user, $answers) {
            $room = Room::lockForUpdate()->find($room->id);
            $round = $this->activeRound($room);
            if ($round->status === 'review') {
                return $round; // too late, already scored
            }
            if ($round->status === 'playing') {
                abort_if(now()->lt($round->ends_at->copy()->subSeconds(2)), 409, 'round_still_running');
                $round->update([
                    'status' => 'collecting',
                    'collect_until' => $round->ends_at->copy()->max(now())->addSeconds(self::GRACE_SECONDS),
                ]);
            }
            $this->saveAnswers($round, $user, $answers);
            $this->finalizeIfComplete($room, $round);

            return $round;
        });
    }

    private function saveAnswers(Round $round, User $user, array $answers): void
    {
        if ($round->submissions()->where('user_id', $user->id)->exists()) {
            return;
        }
        foreach ($round->room->categoryIds() as $cat) {
            Answer::updateOrCreate(
                ['round_id' => $round->id, 'user_id' => $user->id, 'category_id' => $cat],
                ['value' => mb_substr(trim((string) ($answers[$cat] ?? '')), 0, 80)],
            );
        }
        RoundSubmission::create(['round_id' => $round->id, 'user_id' => $user->id]);
    }

    private function finalizeIfComplete(Room $room, Round $round): void
    {
        $active = $room->activePlayers()->pluck('user_id');
        $submitted = $round->submissions()->pluck('user_id');
        if ($active->diff($submitted)->isEmpty()) {
            $this->finalize($room, $round);
        }
    }

    /** Closes rounds whose time is over. Called on every request and by SyncRoom. */
    public function sync(Room $room): void
    {
        DB::transaction(function () use ($room) {
            $room = Room::lockForUpdate()->find($room->id);
            if ($room->status === 'waiting' && $room->visibility === 'public'
                && $room->created_at->lt(now()->subSeconds(self::PUBLIC_AUTOSTART_SECONDS))
                && $room->activePlayers()->count() >= 2) {
                $this->begin($room);

                return;
            }
            if ($room->status === 'waiting' && $room->isTournament()) {
                $deadline = $room->tournamentMatch?->ready_until;
                if ($deadline && now()->gt($deadline)) {
                    app(TournamentService::class)->resolveNoShow($room);
                }

                return;
            }
            if ($room->status !== 'playing') {
                return;
            }
            $round = $room->currentRound;
            // Tournament matches go on by themselves after a short review.
            if ($room->isTournament() && $round?->status === 'review'
                && $round->review_until && now()->gt($round->review_until)) {
                $this->advance($room);

                return;
            }
            $late = match ($round?->status) {
                'playing' => now()->gt($round->ends_at->copy()->addSeconds(self::GRACE_SECONDS)),
                'collecting' => now()->gt($round->collect_until),
                default => false,
            };
            if ($late) {
                $this->finalize($room, $round);
            }
        });
    }

    private function finalize(Room $room, Round $round): void
    {
        $round->update(['status' => 'review']);
        $this->rescore($room, $round);
        if ($room->isTournament()) {
            $round->update(['review_until' => now()->addSeconds(self::TOURNAMENT_REVIEW_SECONDS)]);
            SyncRoom::dispatch($room->id)->delay(now()->addSeconds(self::TOURNAMENT_REVIEW_SECONDS + 1));
        }
        $this->broadcast($room, 'round.scored');
    }

    /** Scores (or re-scores after a contest) every answer of a round. */
    private function rescore(Room $room, Round $round): void
    {
        $cats = $room->categoryIds();
        $players = $round->answers()->distinct()->pluck('user_id')
            ->merge($room->activePlayers()->pluck('user_id'))->unique();
        $existing = $round->answers()->get()->groupBy('user_id');
        $answers = [];
        $accepted = [];
        foreach ($players as $uid) {
            foreach ($cats as $cat) {
                $a = $existing->get($uid)?->firstWhere('category_id', $cat);
                $answers[$uid][$cat] = $a?->value ?? '';
                if ($a?->contest === 'accepted') {
                    $accepted[$uid][] = $cat;
                }
            }
        }
        $results = Scorer::score($answers, $round->letter, $cats, Dictionary::for($room->language), $accepted);
        foreach ($results as $uid => $byCat) {
            foreach ($byCat as $cat => $r) {
                Answer::updateOrCreate(
                    ['round_id' => $round->id, 'user_id' => $uid, 'category_id' => $cat],
                    ['status' => $r['status'], 'points' => $r['points'], 'corrected' => $r['corrected']],
                );
            }
        }
        $totals = Answer::whereIn('round_id', $room->rounds()->pluck('id'))
            ->groupBy('user_id')
            ->selectRaw('user_id, sum(points) as total')
            ->pluck('total', 'user_id');
        foreach ($room->players as $p) {
            $p->update(['score' => (int) ($totals[$p->user_id] ?? 0)]);
        }
    }

    // ------------------------------------------------------------- contests

    public function contest(Answer $answer, User $user): Answer
    {
        return DB::transaction(function () use ($answer, $user) {
            $answer = Answer::lockForUpdate()->find($answer->id);
            $round = $answer->round;
            $room = $round->room;
            abort_if($room->isTournament(), 409, 'no_contest_in_tournament');
            abort_unless($answer->user_id === $user->id, 403, 'not_your_answer');
            abort_unless($round->status === 'review' && $round->number === $room->current_round, 409, 'not_in_review');
            abort_unless($answer->status === 'unknown' && $answer->contest === null, 409, 'not_contestable');
            $answer->update(['contest' => 'open']);
            $this->resolveContest($room, $round, $answer);
            $this->broadcast($room, 'contest.updated', ['answer_id' => $answer->id]);

            return $answer;
        });
    }

    public function vote(Answer $answer, User $user, bool $accept): Answer
    {
        return DB::transaction(function () use ($answer, $user, $accept) {
            $answer = Answer::lockForUpdate()->find($answer->id);
            $round = $answer->round;
            $room = $round->room;
            abort_if($room->isTournament(), 409, 'no_contest_in_tournament');
            abort_unless($room->hasPlayer($user), 403, 'not_in_room');
            abort_if($answer->user_id === $user->id, 403, 'cannot_vote_own_answer');
            abort_unless($answer->contest === 'open', 409, 'contest_closed');
            ContestVote::updateOrCreate(
                ['answer_id' => $answer->id, 'user_id' => $user->id],
                ['accept' => $accept],
            );
            $this->resolveContest($room, $round, $answer);
            $this->broadcast($room, 'contest.updated', ['answer_id' => $answer->id]);

            return $answer;
        });
    }

    /** Majority of the other active players decides. */
    private function resolveContest(Room $room, Round $round, Answer $answer, bool $closing = false): void
    {
        $voters = $room->activePlayers()->where('user_id', '!=', $answer->user_id)->count();
        $votes = $answer->votes()->get();
        $yes = $votes->where('accept', true)->count();
        $no = $votes->where('accept', false)->count();
        $accepted = $voters === 0 || $yes * 2 > $voters;
        $rejected = ! $accepted && ($closing || ($voters - $no) * 2 <= $voters);
        if ($accepted) {
            $answer->update(['contest' => 'accepted']);
            $this->learn($room, $answer);
            $this->rescore($room, $round);
        } elseif ($rejected) {
            $answer->update(['contest' => 'rejected']);
        }
    }

    /** Accepted answers of built-in categories enrich the shared dictionary. */
    private function learn(Room $room, Answer $answer): void
    {
        $dict = Dictionary::for($room->language);
        if (! $dict->isBuiltIn($answer->category_id)) {
            return;
        }
        $key = Text::key($answer->value);
        LearnedWord::firstOrCreate(
            ['language' => $room->language, 'category_id' => $answer->category_id, 'word_key' => $key],
            ['word' => $answer->value],
        );
        $dict->add($answer->category_id, $answer->value, $key);
    }

    // ------------------------------------------------------------ game flow

    /** Host moves on: next round or final results. */
    public function next(Room $room, User $user): Room
    {
        abort_unless($room->host_id === $user->id, 403, 'host_only');

        return DB::transaction(function () use ($room) {
            $room = Room::lockForUpdate()->find($room->id);
            abort_if($room->isTournament(), 409, 'auto_advance');
            $round = $this->activeRound($room);
            abort_unless($round->status === 'review', 409, 'round_not_scored');
            $this->advance($room);

            return $room;
        });
    }

    /** Next round, or the end of the game. Room must be locked, round in review. */
    private function advance(Room $room): void
    {
        $round = $this->activeRound($room);
        foreach ($round->answers()->where('contest', 'open')->get() as $open) {
            $this->resolveContest($room, $round, $open, closing: true);
        }
        if ($room->current_round >= $room->totalRounds()) {
            // A tied tournament match goes to sudden death (2 extra rounds at most),
            // then the better seed advances (TournamentService::matchFinished).
            if ($room->isTournament() && $this->isTied($room)
                && $room->current_round < $room->totalRounds() + self::SUDDEN_DEATH_ROUNDS) {
                $this->newRound($room);

                return;
            }
            $this->finish($room);

            return;
        }
        $this->newRound($room);
    }

    private function isTied(Room $room): bool
    {
        $scores = $room->activePlayers()->pluck('score');

        return $scores->count() === 2 && $scores[0] === $scores[1];
    }

    private function finish(Room $room): void
    {
        $room->update(['status' => 'finished']);
        $ranking = $this->snapshots->ranking($room);
        $season = now()->format('Y-m');
        $count = count($ranking);
        foreach ($ranking as $row) {
            $user = User::find($row['user_id']);
            $won = $row['rank'] === 1 && $count > 1;
            GameResult::updateOrCreate(
                ['room_id' => $room->id, 'user_id' => $user->id],
                [
                    'score' => $row['score'],
                    'rank' => $row['rank'],
                    'players' => $count,
                    'won' => $won,
                    'season' => $season,
                    'country' => $user->country,
                ],
            );
            $user->increment('xp', 20 + intdiv(max(0, $row['score']), 2) + ($won ? 50 : 0));
        }
        $this->broadcast($room, 'game.finished');
        if ($room->isTournament()) {
            app(TournamentService::class)->matchFinished($room);
        }
    }

    public function leave(Room $room, User $user): void
    {
        DB::transaction(function () use ($room, $user) {
            $room = Room::lockForUpdate()->find($room->id);
            RoomPlayer::where('room_id', $room->id)->where('user_id', $user->id)
                ->update(['left_at' => now()]);
            $active = $room->activePlayers()->orderBy('created_at')->get();
            if ($room->host_id === $user->id && $active->isNotEmpty()) {
                $room->update(['host_id' => $active->first()->user_id]);
            }
            // Before kick-off a tournament match is settled by the no-show deadline.
            if ($room->isTournament() && $room->status === 'waiting') {
                $this->broadcast($room, 'player.left', ['user' => $user->card()]);

                return;
            }
            if ($active->isEmpty()) {
                $wasPlaying = $room->status === 'playing';
                $room->update(['status' => 'finished']);
                if ($room->isTournament() && $wasPlaying) {
                    app(TournamentService::class)->matchFinished($room);
                }

                return;
            }
            $this->broadcast($room, 'player.left', ['user' => $user->card()]);
            if ($room->status === 'playing') {
                if ($active->count() < 2) {
                    $this->finish($room);
                } elseif ($room->currentRound) {
                    $this->finalizeIfCollecting($room, $room->currentRound);
                }
            }
        });
    }

    private function finalizeIfCollecting(Room $room, Round $round): void
    {
        if ($round->status === 'collecting') {
            $this->finalizeIfComplete($room, $round);
        }
    }

    public function message(Room $room, User $user, string $body): Message
    {
        abort_unless($room->hasPlayer($user), 403, 'not_in_room');
        $message = $room->messages()->create(['user_id' => $user->id, 'body' => trim($body)]);
        event(new RoomEvent($room->code, 'chat.message', ['message' => $this->snapshots->message($message)]));

        return $message;
    }

    // --------------------------------------------------------------- output

    private function broadcast(Room $room, string $name, array $extra = []): void
    {
        $room->refresh();
        event(new RoomEvent($room->code, $name, $extra + ['room' => $this->snapshots->build($room)]));
    }

    public static function serverNow(): int
    {
        return (int) floor(Carbon::now()->getPreciseTimestamp(3));
    }
}
