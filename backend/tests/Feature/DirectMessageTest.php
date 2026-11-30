<?php

namespace Tests\Feature;

use App\Models\Friendship;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DirectMessageTest extends TestCase
{
    use RefreshDatabase;

    public function test_text_and_voice_between_friends(): void
    {
        Storage::fake('local');
        [$a, $b, $stranger] = User::factory()->count(3)->create();
        Friendship::create(['user_id' => $a->id, 'friend_id' => $b->id, 'status' => 'accepted']);

        Sanctum::actingAs($a);
        $this->postJson("/api/messages/{$a->id}", ['body' => 'moi'])->assertStatus(422);
        $this->postJson("/api/messages/{$b->id}", ['body' => '  '])->assertStatus(422);
        $this->postJson("/api/messages/{$b->id}", ['body' => 'salut'])->assertCreated();
        $voice = $this->post("/api/messages/{$b->id}", [
            'audio' => UploadedFile::fake()->create('note.m4a', 30, 'audio/mp4'),
            'seconds' => 5,
        ], ['Accept' => 'application/json'])->assertCreated()->assertJsonPath('message.audio.seconds', 5); // an int, not "5"
        $this->assertSame(5, $voice->json('message.audio.seconds'));
        $voiceId = $voice->json('message.id');

        Sanctum::actingAs($b);
        $this->getJson('/api/messages')->assertJsonPath('unread', 2)
            ->assertJsonPath('conversations.0.user.id', $a->id);
        $this->getJson("/api/messages/{$a->id}")->assertJsonCount(2, 'messages');
        $this->getJson('/api/messages')->assertJsonPath('unread', 0);
        $this->get("/api/messages/audio/$voiceId")->assertOk();

        Sanctum::actingAs($stranger);
        $this->get("/api/messages/audio/$voiceId")->assertForbidden();
        // Anyone can be found by nickname and written to.
        $this->postJson("/api/messages/{$a->id}", ['body' => 'coucou'])->assertCreated();
        $this->getJson('/api/users/search?q=x')->assertStatus(422);
        $this->getJson('/api/users/search?q='.substr($a->name, 0, 3))->assertOk()
            ->assertJsonFragment(['id' => $a->id]);
    }

    public function test_voice_signalling_stays_inside_the_room(): void
    {
        [$a, $b, $outsider] = User::factory()->count(3)->create();
        $room = \App\Models\Room::create(['code' => 'VOICE1', 'host_id' => $a->id, 'settings' => [], 'used_letters' => []]);
        foreach ([$a, $b] as $u) {
            \App\Models\RoomPlayer::create(['room_id' => $room->id, 'user_id' => $u->id]);
        }

        Sanctum::actingAs($a);
        $this->postJson('/api/rooms/VOICE1/voice', ['to' => $b->id, 'kind' => 'offer', 'data' => ['sdp' => 'x']])->assertNoContent();
        $this->postJson('/api/rooms/VOICE1/voice', ['to' => $outsider->id, 'kind' => 'offer'])->assertForbidden();
        $this->postJson('/api/rooms/VOICE1/voice', ['to' => $b->id, 'kind' => 'nope'])->assertStatus(422);
        Sanctum::actingAs($outsider);
        $this->postJson('/api/rooms/VOICE1/voice', ['to' => $b->id, 'kind' => 'hello'])->assertForbidden();
        $this->getJson('/api/config')->assertJsonPath('ice.0.urls.0', 'stun:stun.l.google.com:19302');
    }
}
