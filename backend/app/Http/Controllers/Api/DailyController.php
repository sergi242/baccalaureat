<?php

namespace App\Http\Controllers\Api;

use App\Game\Dictionary;
use App\Game\Scorer;
use App\Http\Controllers\Controller;
use App\Models\DailyAttempt;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Validation\Rule;

/**
 * Daily challenge: same letter and categories for everyone on a given day,
 * one attempt each, timed by the server. Score = 10 per valid answer +
 * 1 per second left.
 */
class DailyController extends Controller
{
    public const SECONDS = 90;

    public const CATEGORY_COUNT = 6;

    private const POOL = ['first_name', 'country', 'city', 'animal', 'job', 'food', 'fruit', 'object', 'brand', 'sport', 'celebrity', 'body_part'];

    private const LETTERS = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'L', 'M', 'N', 'O', 'P', 'R', 'S', 'T', 'V'];

    /** Deterministic challenge of a day, same for all languages. */
    public static function challenge(Carbon $day): array
    {
        mt_srand(crc32('petitbac-'.$day->toDateString()));
        $pool = self::POOL;
        shuffle($pool);
        $letter = self::LETTERS[mt_rand(0, count(self::LETTERS) - 1)];
        mt_srand();

        return ['letter' => $letter, 'category_ids' => array_slice($pool, 0, self::CATEGORY_COUNT)];
    }

    private function describe(Request $request): array
    {
        $user = $request->user();
        $day = today();
        $c = self::challenge($day);
        $dict = Dictionary::for($user->language);
        $attempt = DailyAttempt::where('user_id', $user->id)->whereDate('day', $day)->first();

        return [
            'day' => $day->toDateString(),
            'letter' => $c['letter'],
            'seconds' => self::SECONDS,
            'categories' => array_map(fn ($id) => ['id' => $id, 'name' => $dict->name($id)], $c['category_ids']),
            'attempt' => $attempt ? [
                'started_at' => $attempt->started_at->getTimestampMs(),
                'finished' => $attempt->finished_at !== null,
                'score' => $attempt->score,
                'valid' => $attempt->valid,
                'rank' => $attempt->score === null ? null : $this->rank($attempt),
            ] : null,
            'players' => DailyAttempt::whereDate('day', $day)->whereNotNull('score')->count(),
            'server_now' => (int) floor(now()->getPreciseTimestamp(3)),
        ];
    }

    private function rank(DailyAttempt $a): int
    {
        return DailyAttempt::whereDate('day', $a->day)->where('score', '>', $a->score)->count() + 1;
    }

    public function show(Request $request)
    {
        return $this->describe($request);
    }

    public function start(Request $request)
    {
        $user = $request->user();
        $existing = DailyAttempt::where('user_id', $user->id)->whereDate('day', today())->first();
        abort_if($existing?->finished_at, 409, 'already_played');
        if (! $existing) {
            DailyAttempt::create([
                'user_id' => $user->id,
                'day' => today(),
                'language' => $user->language,
                'letter' => self::challenge(today())['letter'],
                'started_at' => now(),
                'country' => $user->country,
            ]);
        }

        return $this->describe($request);
    }

    public function submit(Request $request)
    {
        $user = $request->user();
        $data = $request->validate([
            'answers' => ['present', 'array'],
            'answers.*' => ['nullable', 'string', 'max:80'],
        ]);
        $attempt = DailyAttempt::where('user_id', $user->id)->whereDate('day', today())->first();
        abort_unless($attempt, 409, 'not_started');
        abort_if($attempt->finished_at, 409, 'already_played');

        $c = self::challenge(today());
        $results = Scorer::score([$user->id => $data['answers']], $c['letter'], $c['category_ids'], Dictionary::for($attempt->language));
        $valid = count(array_filter($results[$user->id], fn ($r) => $r['points'] > 0));
        $elapsed = (int) floor($attempt->started_at->diffInSeconds(now()));
        // Late answers still count, the speed bonus does not.
        $bonus = (int) max(0, self::SECONDS - $elapsed);
        $attempt->update([
            'finished_at' => now(),
            'answers' => $data['answers'],
            'valid' => $valid,
            'score' => $valid * Scorer::UNIQUE + $bonus,
        ]);

        return $this->describe($request) + ['results' => $results[$user->id]];
    }

    /** scope: global | country | countries. */
    public function leaderboard(Request $request)
    {
        $data = $request->validate(['scope' => ['sometimes', Rule::in(['global', 'country', 'countries'])]]);
        $scope = $data['scope'] ?? 'global';
        $me = $request->user();
        $base = DailyAttempt::whereDate('day', today())->whereNotNull('score');

        if ($scope === 'countries') {
            $rows = $base->whereNotNull('country')
                ->selectRaw('country, round(avg(score)) as points, count(*) as players')
                ->groupBy('country')->orderByDesc('points')->get();

            return ['scope' => $scope, 'entries' => $rows->values()->map(fn ($r, $i) => [
                'rank' => $i + 1, 'country' => $r->country, 'points' => (int) $r->points, 'players' => (int) $r->players,
            ])->take(50)];
        }
        if ($scope === 'country') {
            $base->where('country', $me->country ?? '--');
        }
        $rows = $base->orderByDesc('score')->orderBy('finished_at')->limit(50)->get();
        $users = User::whereIn('id', $rows->pluck('user_id'))->get()->keyBy('id');

        return ['scope' => $scope, 'entries' => $rows->values()->map(fn ($r, $i) => [
            'rank' => $i + 1, 'user' => $users[$r->user_id]->card(), 'points' => $r->score, 'valid' => $r->valid,
        ])];
    }
}
