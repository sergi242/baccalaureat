<?php

namespace App\Http\Controllers\Api;

use App\Events\UserEvent;
use App\Http\Controllers\Controller;
use App\Models\Friendship;
use App\Models\GameResult;
use App\Models\User;
use Illuminate\Http\Request;

class FriendController extends Controller
{
    public function index(Request $request)
    {
        $me = $request->user();
        $rows = Friendship::with('user', 'friend')
            ->where('user_id', $me->id)->orWhere('friend_id', $me->id)->get();

        $friends = [];
        $incoming = [];
        $outgoing = [];
        foreach ($rows as $f) {
            $other = $f->user_id === $me->id ? $f->friend : $f->user;
            if ($f->status === 'accepted') {
                $friends[] = $other->card() + ['versus' => $this->versus($me, $other)];
            } elseif ($f->friend_id === $me->id) {
                $incoming[] = $other->card();
            } else {
                $outgoing[] = $other->card();
            }
        }

        return compact('friends', 'incoming', 'outgoing');
    }

    /** Sends a request by friend code. Accepts at once if they already asked. */
    public function store(Request $request)
    {
        $me = $request->user();
        $data = $request->validate([
            'friend_code' => 'required_without:user_id|nullable|string|size:6',
            'user_id' => 'required_without:friend_code|nullable|integer',
        ]);
        $other = isset($data['user_id'])
            ? User::find($data['user_id'])
            : User::where('friend_code', strtoupper($data['friend_code']))->first();
        abort_unless($other, 404, 'unknown_code');
        abort_if($other->id === $me->id, 422, 'cannot_add_yourself');

        $reverse = Friendship::where('user_id', $other->id)->where('friend_id', $me->id)->first();
        if ($reverse) {
            $reverse->update(['status' => 'accepted']);
        } else {
            Friendship::firstOrCreate(['user_id' => $me->id, 'friend_id' => $other->id]);
            event(new UserEvent($other->id, 'friend.request', ['from' => $me->card()]));
        }

        return response()->json(['friend' => $other->card()], 201);
    }

    public function accept(Request $request, User $user)
    {
        $f = Friendship::where('user_id', $user->id)->where('friend_id', $request->user()->id)->firstOrFail();
        $f->update(['status' => 'accepted']);
        event(new UserEvent($user->id, 'friend.accepted', ['by' => $request->user()->card()]));

        return response()->noContent();
    }

    public function destroy(Request $request, User $user)
    {
        $me = $request->user()->id;
        Friendship::where(fn ($q) => $q->where('user_id', $me)->where('friend_id', $user->id))
            ->orWhere(fn ($q) => $q->where('user_id', $user->id)->where('friend_id', $me))
            ->delete();

        return response()->noContent();
    }

    /** Head to head against everybody played with, most played first. */
    public function rivals(Request $request)
    {
        $me = $request->user();
        $mine = GameResult::where('user_id', $me->id)->get()->keyBy('room_id');
        if ($mine->isEmpty()) {
            return ['rivals' => []];
        }
        $stats = [];
        foreach (GameResult::whereIn('room_id', $mine->keys())->where('user_id', '!=', $me->id)->get() as $r) {
            $cmp = $mine[$r->room_id]->rank <=> $r->rank;
            $row = &$stats[$r->user_id];
            $row ??= ['games' => 0, 'wins' => 0, 'losses' => 0];
            $row['games']++;
            if ($cmp < 0) {
                $row['wins']++;
            } elseif ($cmp > 0) {
                $row['losses']++;
            }
            unset($row);
        }
        uasort($stats, fn ($a, $b) => [$b['games'], $b['wins']] <=> [$a['games'], $a['wins']]);
        $users = User::whereIn('id', array_keys($stats))->get()->keyBy('id');
        $rivals = [];
        foreach (array_slice($stats, 0, 50, true) as $id => $row) {
            if (isset($users[$id])) {
                $rivals[] = ['user' => $users[$id]->card()] + $row + ['draws' => $row['games'] - $row['wins'] - $row['losses']];
            }
        }

        return ['rivals' => $rivals];
    }

    /** Head to head over the games both played. */
    private function versus(User $me, User $other): array
    {
        $rooms = GameResult::where('user_id', $me->id)->pluck('room_id')
            ->intersect(GameResult::where('user_id', $other->id)->pluck('room_id'));
        $mine = GameResult::where('user_id', $me->id)->whereIn('room_id', $rooms)->get()->keyBy('room_id');
        $theirs = GameResult::where('user_id', $other->id)->whereIn('room_id', $rooms)->get()->keyBy('room_id');
        $wins = 0;
        $losses = 0;
        foreach ($rooms as $roomId) {
            $cmp = $mine[$roomId]->rank <=> $theirs[$roomId]->rank;
            if ($cmp < 0) {
                $wins++;
            } elseif ($cmp > 0) {
                $losses++;
            }
        }

        return ['games' => $rooms->count(), 'wins' => $wins, 'losses' => $losses];
    }
}
