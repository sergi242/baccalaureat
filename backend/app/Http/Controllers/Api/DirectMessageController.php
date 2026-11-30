<?php

namespace App\Http\Controllers\Api;

use App\Events\UserEvent;
use App\Http\Controllers\Controller;
use App\Models\DirectMessage;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

/** Private conversations (text and voice notes) between players. */
class DirectMessageController extends Controller
{
    /** One row per friend talked with: last message and unread count. */
    public function index(Request $request)
    {
        $me = $request->user();
        $rows = DirectMessage::where('sender_id', $me->id)->orWhere('recipient_id', $me->id)
            ->orderByDesc('id')->get();

        $threads = [];
        foreach ($rows as $m) {
            $otherId = $m->sender_id === $me->id ? $m->recipient_id : $m->sender_id;
            $threads[$otherId] ??= ['last' => $m, 'unread' => 0];
            if ($m->recipient_id === $me->id && $m->read_at === null) {
                $threads[$otherId]['unread']++;
            }
        }
        $users = User::whereIn('id', array_keys($threads))->get()->keyBy('id');

        $conversations = [];
        foreach ($threads as $otherId => $t) {
            if (! isset($users[$otherId])) {
                continue;
            }
            $conversations[] = [
                'user' => $users[$otherId]->card(),
                'last' => $t['last']->toApi(),
                'unread' => $t['unread'],
            ];
        }

        return [
            'conversations' => $conversations,
            'unread' => array_sum(array_column($conversations, 'unread')),
        ];
    }

    /** Last messages with one friend (newest last). Marks theirs as read. */
    public function show(Request $request, User $user)
    {
        $me = $request->user();
        $this->mustBeOther($me, $user);
        $query = $this->thread($me, $user);
        if ($request->filled('before')) {
            $query->where('id', '<', (int) $request->query('before'));
        }
        $messages = $query->orderByDesc('id')->limit(40)->get()->reverse()->values();

        DirectMessage::where('sender_id', $user->id)->where('recipient_id', $me->id)
            ->whereNull('read_at')->update(['read_at' => now()]);

        return ['messages' => $messages->map->toApi(), 'user' => $user->card()];
    }

    public function store(Request $request, User $user)
    {
        $me = $request->user();
        $this->mustBeOther($me, $user);
        $data = $request->validate([
            'body' => 'nullable|string|max:500',
            'audio' => 'nullable|file|max:3072',
            'seconds' => 'nullable|integer|min:1|max:60',
        ]);
        $body = isset($data['body']) ? trim($data['body']) : '';
        abort_if($body === '' && ! $request->hasFile('audio'), 422, 'empty_message');

        $path = null;
        if ($request->hasFile('audio')) {
            $path = $request->file('audio')->storeAs(
                'voice',
                Str::uuid().'.'.($request->file('audio')->extension() ?: 'm4a'),
                'local',
            );
        }
        $message = DirectMessage::create([
            'sender_id' => $me->id,
            'recipient_id' => $user->id,
            'body' => $body === '' ? null : $body,
            'audio_path' => $path,
            'audio_seconds' => $path ? (int) ($data['seconds'] ?? 1) : null,
        ]);

        // The message is saved: a realtime hiccup must not make the send fail.
        try {
            event(new UserEvent($user->id, 'dm.new', [
                'message' => $message->toApi(),
                'from' => $me->card(),
            ]));
        } catch (\Throwable $e) {
            report($e);
        }

        return response()->json(['message' => $message->toApi()], 201);
    }

    /** Streams a voice note to the two people of the conversation. */
    public function audio(Request $request, DirectMessage $message)
    {
        $me = $request->user()->id;
        abort_unless(in_array($me, [$message->sender_id, $message->recipient_id], true), 403);
        abort_unless($message->audio_path && Storage::disk('local')->exists($message->audio_path), 404);

        return response()->file(Storage::disk('local')->path($message->audio_path), [
            'Content-Type' => 'audio/mp4',
            'X-Content-Type-Options' => 'nosniff',
            'Cache-Control' => 'private, max-age=86400',
        ]);
    }

    private function thread(User $a, User $b)
    {
        return DirectMessage::where(fn ($q) => $q->where('sender_id', $a->id)->where('recipient_id', $b->id))
            ->orWhere(fn ($q) => $q->where('sender_id', $b->id)->where('recipient_id', $a->id));
    }

    private function mustBeOther(User $me, User $other): void
    {
        abort_if($me->id === $other->id, 422, 'cannot_message_yourself');
    }

    /** Finds players by nickname (to start a conversation or add a friend). */
    public function search(Request $request)
    {
        $q = trim((string) $request->query('q', ''));
        abort_if(mb_strlen($q) < 2, 422, 'query_too_short');
        $like = '%'.addcslashes(mb_strtolower($q), '%_\\').'%';
        $users = User::where('id', '!=', $request->user()->id)
            ->whereRaw('lower(name) like ?', [$like])
            ->orderByRaw('lower(name) = ? desc', [mb_strtolower($q)])
            ->orderBy('name')->limit(20)->get();

        return ['users' => $users->map->card()];
    }
}
