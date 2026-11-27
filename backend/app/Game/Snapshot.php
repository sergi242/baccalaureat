<?php

namespace App\Game;

use App\Models\Answer;
use App\Models\Message;
use App\Models\Room;
use App\Models\RoomPlayer;

/** Public state of a room, sent by the API and in every room event. */
class Snapshot
{
    public function build(Room $room): array
    {
        $room->loadMissing('players.user');
        $dict = Dictionary::for($room->language);
        $round = $room->currentRound()->first();

        $snapshot = [
            'code' => $room->code,
            'status' => $room->status,
            'visibility' => $room->visibility,
            'mode' => $room->mode,
            'language' => $room->language,
            'host_id' => $room->host_id,
            'settings' => $room->settings,
            'categories' => array_map(
                fn ($id) => ['id' => $id, 'name' => $dict->name($id), 'custom' => str_starts_with($id, 'custom:')],
                $room->categoryIds(),
            ),
            'current_round' => $room->current_round,
            'total_rounds' => $room->totalRounds(),
            'players' => $room->players
                ->sortBy('created_at')
                ->map(fn (RoomPlayer $p) => $p->user->card() + [
                    'team' => $p->team,
                    'score' => $p->score,
                    'active' => $p->left_at === null,
                ])->values()->all(),
            'teams' => $room->mode === 'teams' ? $this->teams($room) : null,
            'round' => null,
            'results' => null,
            'ranking' => $room->status === 'finished' ? $this->ranking($room) : null,
            'server_now' => RoomService::serverNow(),
            'tournament' => null,
            'sudden_death' => $room->isTournament() && $room->current_round > $room->totalRounds(),
        ];
        if ($room->isTournament() && ($m = $room->tournamentMatch()->with('tournament')->first())) {
            $snapshot['tournament'] = [
                'code' => $m->tournament->code,
                'name' => $m->tournament->name,
                'round' => $m->round,
                'rounds' => $m->tournament->roundCount(),
                'match_id' => $m->id,
            ];
        }

        if ($round) {
            $snapshot['round'] = [
                'number' => $round->number,
                'letter' => $round->letter,
                'status' => $round->status,
                'starts_at' => $round->starts_at->getTimestampMs(),
                'ends_at' => $round->ends_at->getTimestampMs(),
                'collect_until' => $round->collect_until?->getTimestampMs(),
                'review_until' => $round->review_until?->getTimestampMs(),
                'stopped_by' => $round->stopped_by,
                'submitted' => $round->submissions()->pluck('user_id')->all(),
            ];
            if ($round->status === 'review') {
                $answers = $round->answers()->withCount([
                    'votes as yes' => fn ($q) => $q->where('accept', true),
                    'votes as no' => fn ($q) => $q->where('accept', false),
                ])->get();
                $byUser = [];
                foreach ($answers as $a) {
                    $byUser[$a->user_id][$a->category_id] = $this->answer($a);
                }
                $snapshot['results'] = ['round' => $round->number, 'letter' => $round->letter, 'answers' => $byUser];
            }
        }

        return $snapshot;
    }

    private function answer(Answer $a): array
    {
        return [
            'id' => $a->id,
            'value' => $a->value,
            'status' => $a->status,
            'points' => $a->points,
            'corrected' => $a->corrected,
            'contest' => $a->contest,
            'yes' => (int) $a->yes,
            'no' => (int) $a->no,
        ];
    }

    private function teams(Room $room): array
    {
        return $room->players
            ->whereNotNull('team')
            ->groupBy('team')
            ->map(fn ($players, $team) => ['team' => (int) $team, 'score' => $players->sum('score')])
            ->sortBy('team')->values()->all();
    }

    /**
     * Final ranking. Ties share a rank. In team mode players get their
     * team's rank and score.
     *
     * @return list<array{user_id: int, score: int, rank: int, team: ?int}>
     */
    public function ranking(Room $room): array
    {
        $players = $room->players()->get();
        if ($room->mode === 'teams') {
            $teamScores = $players->groupBy('team')->map->sum('score')->sortDesc();
            $teamRank = [];
            $rank = 0;
            $last = null;
            foreach ($teamScores->values() as $i => $score) {
                $rank = $score === $last ? $rank : $i + 1;
                $last = $score;
                $teamRank[$teamScores->keys()[$i]] = $rank;
            }

            return $players->map(fn ($p) => [
                'user_id' => $p->user_id,
                'score' => (int) $teamScores[$p->team],
                'rank' => $teamRank[$p->team],
                'team' => $p->team,
            ])->sortBy('rank')->values()->all();
        }

        $sorted = $players->sortByDesc('score')->values();
        $out = [];
        foreach ($sorted as $i => $p) {
            $rank = $i > 0 && $p->score === $sorted[$i - 1]->score ? $out[$i - 1]['rank'] : $i + 1;
            $out[] = ['user_id' => $p->user_id, 'score' => $p->score, 'rank' => $rank, 'team' => null];
        }

        return $out;
    }

    public function message(Message $m): array
    {
        return [
            'id' => $m->id,
            'user_id' => $m->user_id,
            'body' => $m->body,
            'at' => $m->created_at->getTimestampMs(),
        ];
    }
}
