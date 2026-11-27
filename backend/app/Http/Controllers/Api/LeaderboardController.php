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
     * scope: global | country | friends. period: season (current month) | all.
     */
    public function index(Request $request)
    {
        $data = $request->validate([
            'scope' => ['sometimes', Rule::in(['global', 'country', 'friends'])],
            'period' => ['sometimes', Rule::in(['season', 'all'])],
        ]);
        $me = $request->user();
        $scope = $data['scope'] ?? 'global';
        $period = $data['period'] ?? 'season';
        $season = now()->format('Y-m');

        $query = GameResult::query()
            ->selectRaw('user_id, sum(score) as points, sum(case when won then 1 else 0 end) as wins, count(*) as games')
            ->groupBy('user_id');
        if ($period === 'season') {
            $query->where('season', $season);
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
}
