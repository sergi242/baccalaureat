<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class PhotoTest extends TestCase
{
    use RefreshDatabase;

    public function test_profile_picture_upload_and_removal(): void
    {
        Storage::fake('local');
        $user = User::factory()->create(['avatar' => 'p03']);
        Sanctum::actingAs($user);

        $this->post('/api/me/photo', ['photo' => UploadedFile::fake()->image('me.jpg', 300, 300)], ['Accept' => 'application/json'])
            ->assertOk()->assertJsonPath('user.avatar_id', 'p03');
        $avatar = $this->getJson('/api/me')->json('user.avatar');
        $this->assertStringStartsWith("photo:{$user->id}:", $avatar);

        $this->get("/api/users/{$user->id}/photo")->assertOk()->assertHeader('Content-Type', 'image/jpeg');
        $this->post('/api/me/photo', ['photo' => UploadedFile::fake()->create('x.pdf', 10, 'application/pdf')], ['Accept' => 'application/json'])
            ->assertStatus(422);

        $this->deleteJson('/api/me/photo')->assertOk()->assertJsonPath('user.avatar', 'p03');
        $this->get("/api/users/{$user->id}/photo")->assertNotFound();
    }
}
