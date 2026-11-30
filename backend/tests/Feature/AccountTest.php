<?php

namespace Tests\Feature;

use App\Models\SocialIdentity;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Crypt;
use Laravel\Sanctum\Sanctum;
use Laravel\Socialite\Contracts\Provider;
use Laravel\Socialite\Facades\Socialite;
use Laravel\Socialite\Two\User as SocialUser;
use Mockery;
use Tests\TestCase;

class AccountTest extends TestCase
{
    use RefreshDatabase;

    public function test_guests_play_but_cannot_use_social_features(): void
    {
        $guest = User::factory()->guest()->create();
        $other = User::factory()->create();
        Sanctum::actingAs($guest);

        $this->getJson('/api/me')->assertJsonPath('user.has_account', false);
        $this->getJson('/api/leaderboard')->assertOk();
        $this->getJson('/api/messages')->assertForbidden()->assertJsonPath('message', 'account_required');
        $this->postJson("/api/messages/{$other->id}", ['body' => 'hi'])->assertForbidden();
        $this->getJson('/api/users/search?q=ab')->assertForbidden();
        $this->getJson('/api/friends')->assertForbidden();
        $this->postJson('/api/me/photo')->assertForbidden();

        // An e-mail account unlocks them.
        $this->postJson('/api/auth/register', ['email' => 'a@b.co', 'password' => 'secret123'])->assertOk()
            ->assertJsonPath('user.has_account', true);
        $this->getJson('/api/messages')->assertOk();
    }

    public function test_only_configured_providers_are_offered(): void
    {
        config(['services.google.client_id' => 'x', 'services.discord.client_id' => null]);
        $this->getJson('/api/auth/providers')->assertJsonPath('providers', ['google']);
        $this->postJson('/api/auth/social/discord/start')->assertNotFound();
        $this->postJson('/api/auth/social/twitter/start')->assertNotFound();
    }

    public function test_social_login_upgrades_the_guest_and_logs_back_in(): void
    {
        config(['services.google.client_id' => 'id', 'services.google.client_secret' => 's', 'services.google.redirect' => 'https://x/cb']);
        $guest = User::factory()->guest()->create(['name' => 'Sam']);
        Sanctum::actingAs($guest);

        $url = $this->postJson('/api/auth/social/google/start')->assertOk()->json('url');
        $this->assertStringContainsString('accounts.google.com', $url);
        parse_str(parse_url($url, PHP_URL_QUERY), $q);
        $state = $q['state'];
        $this->assertSame($guest->id, json_decode(Crypt::decryptString($state), true)['uid']);

        $this->fakeProviderUser('google', 'g-123', 'sam@gmail.com');
        $res = $this->get('/api/auth/social/google/callback?code=abc&state='.urlencode($state));
        $res->assertRedirectContains('petitbac://auth?code=');
        $code = substr($res->headers->get('Location'), strlen('petitbac://auth?code='));

        $this->assertSame($guest->id, SocialIdentity::first()->user_id);
        $this->assertTrue($guest->fresh()->isRegistered());

        // The app trades the one-time code for a token (and only once).
        $this->postJson('/api/auth/social/exchange', ['code' => $code])->assertOk()
            ->assertJsonPath('user.id', $guest->id)->assertJsonPath('user.has_account', true)->assertJsonPath('created', false);
        $this->postJson('/api/auth/social/exchange', ['code' => $code])->assertStatus(422);

        // On a new phone (no token): the same Google account finds the same player.
        $this->app['auth']->forgetGuards();
        $state2 = Crypt::encryptString(json_encode(['uid' => null, 'exp' => now()->addMinutes(5)->timestamp]));
        $res = $this->get('/api/auth/social/google/callback?code=abc&state='.urlencode($state2));
        $code2 = substr($res->headers->get('Location'), strlen('petitbac://auth?code='));
        $this->postJson('/api/auth/social/exchange', ['code' => $code2])->assertJsonPath('user.id', $guest->id);
        $this->assertSame(1, User::count());
    }

    public function test_new_social_account_and_bad_state(): void
    {
        config(['services.discord.client_id' => 'id']);
        $this->fakeProviderUser('discord', 'd-9', null, 'GamerWithAVeryLongNickname');
        $state = Crypt::encryptString(json_encode(['uid' => null, 'exp' => now()->addMinutes(5)->timestamp]));
        $this->get('/api/auth/social/discord/callback?code=abc&state='.urlencode($state))
            ->assertRedirectContains('petitbac://auth?code=');
        $this->assertSame('GamerWithAVeryLo', User::first()->name);
        $this->assertTrue(User::first()->isRegistered());

        $expired = Crypt::encryptString(json_encode(['uid' => null, 'exp' => now()->subMinute()->timestamp]));
        $this->get('/api/auth/social/discord/callback?code=abc&state='.urlencode($expired))
            ->assertRedirect('petitbac://auth?error=failed');
        $this->get('/api/auth/social/discord/callback?code=abc&state=garbage')
            ->assertRedirect('petitbac://auth?error=failed');
    }

    public function test_signup_with_email_then_link_a_provider(): void
    {
        $res = $this->postJson('/api/auth/signup', ['email' => 'new@x.co', 'password' => 'secret123', 'name' => 'Lea'])->assertCreated()
            ->assertJsonPath('user.has_account', true)->assertJsonPath('created', true)->assertJsonPath('user.email', 'new@x.co');
        $this->postJson('/api/auth/signup', ['email' => 'new@x.co', 'password' => 'secret123'])->assertStatus(422);
        $this->postJson('/api/auth/login', ['email' => 'new@x.co', 'password' => 'secret123'])->assertOk()->assertJsonPath('created', false);

        // The e-mail account links Google afterwards (same player).
        config(['services.google.client_id' => 'id', 'services.google.client_secret' => 's', 'services.google.redirect' => 'https://x/cb']);
        $user = User::where('email', 'new@x.co')->first();
        $state = Crypt::encryptString(json_encode(['uid' => $user->id, 'exp' => now()->addMinutes(5)->timestamp]));
        $this->fakeProviderUser('google', 'g-1', 'lea@gmail.com');
        $res = $this->get('/api/auth/social/google/callback?code=abc&state='.urlencode($state));
        $code = substr($res->headers->get('Location'), strlen('petitbac://auth?code='));
        $this->postJson('/api/auth/social/exchange', ['code' => $code])->assertJsonPath('user.id', $user->id)
            ->assertJsonPath('created', false)->assertJsonPath('user.providers', ['google']);
        $this->assertSame(1, User::count());
    }

    private function fakeProviderUser(string $provider, string $id, ?string $email, string $name = 'Sam'): void
    {
        $social = (new SocialUser)->map(['id' => $id, 'name' => $name, 'email' => $email, 'nickname' => $name]);
        $driver = Mockery::mock(Provider::class);
        $driver->shouldReceive('stateless')->andReturnSelf();
        $driver->shouldReceive('user')->andReturn($social);
        Socialite::shouldReceive('driver')->with($provider)->andReturn($driver);
    }
}
