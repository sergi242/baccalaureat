<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\GameResult;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class LeaderboardController extends Controller
{
    /**
     * scope: global | country | friends | countries (ranking of countries).
     * period: week | month | year (the current one) | all. `season` is
     * kept for older apps and means the current month.
     */
    public function index(Request $request)
    {
        $data = $request->validate([
            'scope' => ['sometimes', Rule::in(['global', 'country', 'friends', 'countries'])],
            'period' => ['sometimes', Rule::in(['week', 'month', 'year', 'season', 'all'])],
        ]);
        $me = $request->user();
        $scope = $data['scope'] ?? 'global';
        $period = $data['period'] ?? 'week';
        $season = $this->label($period);
        $since = $this->since($period);

        $query = GameResult::query()
            ->selectRaw('user_id, sum(score) as points, sum(case when won then 1 else 0 end) as wins, count(*) as games')
            ->groupBy('user_id');
        if ($since) {
            $query->where('created_at', '>=', $since);
        }
        if ($scope === 'countries') {
            return $this->countries($period, $season, $since, $me);
        }
        if ($scope === 'country') {
            $query->where('country', $me->country ?? '--');
        }
        if ($scope === 'friends') {
            $query->whereIn('user_id', [...$me->friendIds(), $me->id]);
        }

        $rows = $query->orderByDesc('points')->orderByDesc('wins')->get();
        $users = User::whereIn('id', $rows->pluck('user_id'))->get()->keyBy('id');
        $entries = $rows->values()->map(fn ($r, $i) => [
            'rank' => $i + 1,
            'user' => $users[$r->user_id]->card(),
            'points' => (int) $r->points,
            'wins' => (int) $r->wins,
            'games' => (int) $r->games,
        ]);

        return [
            'scope' => $scope,
            'period' => $period,
            'season' => $season,
            'country' => $me->country,
            'entries' => $entries->take(50)->values(),
            'me' => $entries->firstWhere('user.id', $me->id),
        ];
    }

    /** Countries ranked by the points of their players. */
    private function countries(string $period, string $season, $since, User $me): array
    {
        $query = GameResult::query()->whereNotNull('country')
            ->selectRaw('country, sum(score) as points, count(distinct user_id) as players, sum(case when won then 1 else 0 end) as wins')
            ->groupBy('country');
        if ($since) {
            $query->where('created_at', '>=', $since);
        }
        $entries = $query->orderByDesc('points')->get()->values()->map(fn ($r, $i) => [
            'rank' => $i + 1,
            'country' => $r->country,
            'points' => (int) $r->points,
            'players' => (int) $r->players,
            'wins' => (int) $r->wins,
        ]);

        return [
            'scope' => 'countries',
            'period' => $period,
            'season' => $season,
            'country' => $me->country,
            'entries' => $entries->take(50)->values(),
            'me' => $entries->firstWhere('country', $me->country),
        ];
    }

    /** Start of the current week (Monday), month or year; null for all time. */
    private function since(string $period)
    {
        return match ($period) {
            'week' => now()->startOfWeek(),
            'month', 'season' => now()->startOfMonth(),
            'year' => now()->startOfYear(),
            default => null,
        };
    }

    /** Readable name of the running period, e.g. "2026-W48", "2026-11", "2026". */
    private function label(string $period): string
    {
        return match ($period) {
            'week' => now()->format('o-\\WW'),
            'month', 'season' => now()->format('Y-m'),
            'year' => now()->format('Y'),
            default => '',
        };
    }
}
