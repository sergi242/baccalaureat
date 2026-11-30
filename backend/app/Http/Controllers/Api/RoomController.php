<?php

namespace App\Http\Controllers\Api;

use App\Events\UserEvent;
use App\Game\Dictionary;
use App\Game\RoomService;
use App\Game\Snapshot;
use App\Http\Controllers\Controller;
use App\Models\Room;
use App\Models\User;
use App\Services\Push\PushNotifier;
use Illuminate\Http\Request;
use Illuminate\Support\Arr;
use Illuminate\Validation\Rule;

class RoomController extends Controller
{
    public function __construct(private RoomService $rooms, private Snapshot $snapshots) {}

    private function settingsRules(string $req = 'sometimes'): array
    {
        return [
            'mode' => [$req, Rule::in(['classic', 'teams'])],
            'language' => [$req, Rule::in(Dictionary::LANGUAGES)],
            'category_ids' => [$req, 'array', 'max:20'],
            'category_ids.*' => ['string', Rule::in(Dictionary::ORDER)],
            'custom_categories' => ['sometimes', 'array', 'max:5'],
            'custom_categories.*' => ['string', 'min:1', 'max:28'],
            'round_seconds' => [$req, 'integer', 'between:30,300'],
            'rounds' => [$req, 'integer', 'between:1,26'],
            'full_alphabet' => ['sometimes', 'boolean'],
            'exclude_hard' => ['sometimes', 'boolean'],
            'max_players' => ['sometimes', 'integer', 'between:2,10'],
        ];
    }

    private function respond(Room $room, Request $request, int $status = 200)
    {
        $room->refresh();

        return response()->json([
            'room' => $this->snapshots->build($room),
            'messages' => $room->messages()->latest('id')->limit(30)->get()->reverse()
                ->map(fn ($m) => $this->snapshots->message($m))->values(),
        ], $status);
    }

    private function member(Room $room, User $user): void
    {
        abort_unless($room->hasPlayer($user), 403, 'not_in_room');
    }

    public function store(Request $request)
    {
        $data = $request->validate($this->settingsRules('sometimes'));
        $data['language'] ??= $request->user()->language;
        $cats = count($data['category_ids'] ?? RoomService::DEFAULT_CATEGORIES) + count($data['custom_categories'] ?? []);
        abort_if($cats < 3, 422, 'min_three_categories');

        return $this->respond($this->rooms->create($request->user(), $data), $request, 201);
    }

    public function show(Request $request, Room $room)
    {
        $this->rooms->sync($room);

        return $this->respond($room, $request);
    }

    public function join(Request $request, Room $room)
    {
        return $this->respond($this->rooms->join($room, $request->user()), $request);
    }

    public function matchmaking(Request $request)
    {
        $data = $request->validate(['language' => ['sometimes', Rule::in(Dictionary::LANGUAGES)]]);

        return $this->respond(
            $this->rooms->matchmake($request->user(), $data['language'] ?? $request->user()->language),
            $request,
        );
    }

    public function settings(Request $request, Room $room)
    {
        $data = $request->validate($this->settingsRules());

        return $this->respond($this->rooms->updateSettings($room, $request->user(), $data), $request);
    }

    public function start(Request $request, Room $room)
    {
        return $this->respond($this->rooms->start($room, $request->user()), $request);
    }

    private function answers(Request $request): array
    {
        return $request->validate([
            'answers' => ['present', 'array'],
            'answers.*' => ['nullable', 'string', 'max:80'],
        ])['answers'];
    }

    public function stop(Request $request, Room $room)
    {
        $this->member($room, $request->user());
        $this->rooms->stop($room, $request->user(), $this->answers($request));

        return $this->respond($room, $request);
    }

    public function submit(Request $request, Room $room)
    {
        $this->member($room, $request->user());
        $this->rooms->submit($room, $request->user(), $this->answers($request));

        return $this->respond($room, $request);
    }

    public function next(Request $request, Room $room)
    {
        return $this->respond($this->rooms->next($room, $request->user()), $request);
    }

    public function leave(Request $request, Room $room)
    {
        $this->rooms->leave($room, $request->user());

        return response()->noContent();
    }

    public function message(Request $request, Room $room)
    {
        $data = $request->validate(['body' => 'required|string|min:1|max:300']);
        $message = $this->rooms->message($room, $request->user(), $data['body']);

        return response()->json(['message' => $this->snapshots->message($message)], 201);
    }

    /**
     * Voice chat signalling: relays WebRTC offers, answers and ICE
     * candidates between two players of the same room. The audio itself
     * goes peer to peer.
     */
    public function voice(Request $request, Room $room)
    {
        $me = $request->user();
        $this->member($room, $me);
        $data = $request->validate([
            'to' => 'required|integer',
            'kind' => 'required|in:hello,offer,answer,ice,bye',
            // Only what WebRTC needs, with a size cap: anyone in the room
            // could otherwise flood the others.
            'data' => 'nullable|array',
            'data.sdp' => 'nullable|string|max:20000',
            'data.type' => 'nullable|string|max:16',
            'data.session' => 'nullable|string|max:16',
            'data.reply' => 'nullable|boolean',
            'data.candidate' => 'nullable|string|max:2000',
            'data.sdpMid' => 'nullable|string|max:64',
            'data.sdpMLineIndex' => 'nullable|integer|min:0|max:64',
        ]);
        $to = User::findOrFail($data['to']);
        abort_unless($room->hasPlayer($to) && $to->id !== $me->id, 403, 'not_in_room');
        event(new UserEvent($to->id, 'voice.signal', [
            'room' => $room->code,
            'from' => $me->id,
            'kind' => $data['kind'],
            'data' => Arr::only($data['data'] ?? [], ['sdp', 'type', 'session', 'reply', 'candidate', 'sdpMid', 'sdpMLineIndex']),
        ]));

        return response()->noContent();
    }

    public function invite(Request $request, Room $room, PushNotifier $push)
    {
        $me = $request->user();
        $this->member($room, $me);
        $data = $request->validate(['user_id' => 'required|integer|exists:users,id']);
        $friend = User::find($data['user_id']);
        abort_unless($me->isFriendWith($friend), 403, 'not_friends');
        event(new UserEvent($friend->id, 'invitation', ['from' => $me->card(), 'code' => $room->code]));
        $push->send($friend, 'Petit Bac', "{$me->name} t'invite à jouer ({$room->code})", ['type' => 'invite', 'code' => $room->code]);

        return response()->noContent();
    }
}
