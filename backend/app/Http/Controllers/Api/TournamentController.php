<?php

namespace App\Http\Controllers\Api;

use App\Game\Dictionary;
use App\Game\TournamentService;
use App\Http\Controllers\Controller;
use App\Models\Tournament;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class TournamentController extends Controller
{
    public function __construct(private TournamentService $tournaments) {}

    private function respond(Tournament $t, int $status = 200)
    {
        return response()->json(['tournament' => $this->tournaments->snapshot($t)], $status);
    }

    public function index(Request $request)
    {
        return ['tournaments' => $this->tournaments->forUser($request->user())];
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'name' => ['sometimes', 'nullable', 'string', 'max:40'],
            'language' => ['sometimes', Rule::in(Dictionary::LANGUAGES)],
            'category_ids' => ['sometimes', 'array', 'min:3', 'max:20'],
            'category_ids.*' => ['string', Rule::in(Dictionary::ORDER)],
            'round_seconds' => ['sometimes', 'integer', 'between:30,120'],
            'max_players' => ['sometimes', 'integer', 'between:'.TournamentService::MIN_PLAYERS.','.TournamentService::MAX_PLAYERS],
        ]);

        return $this->respond($this->tournaments->create($request->user(), $data), 201);
    }

    public function show(Request $request, Tournament $tournament)
    {
        $this->tournaments->sync($tournament);

        return $this->respond($tournament);
    }

    public function join(Request $request, Tournament $tournament)
    {
        return $this->respond($this->tournaments->join($tournament, $request->user()));
    }

    public function leave(Request $request, Tournament $tournament)
    {
        $this->tournaments->leave($tournament, $request->user());

        return response()->noContent();
    }

    public function start(Request $request, Tournament $tournament)
    {
        return $this->respond($this->tournaments->start($tournament, $request->user()));
    }
}
