<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\SocialIdentity;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;
use Laravel\Socialite\Facades\Socialite;
use Throwable;

/**
 * Sign in with Google, Facebook, Apple or Discord through the browser:
 *  1. the app asks `start` for the provider's login page and opens it;
 *  2. the provider sends the player back to `callback` on this server;
 *  3. the server redirects to petitbac://auth?code=... and the app trades
 *     that one-time code for its API token with `exchange`.
 * The provider secrets stay on the server.
 */
class SocialAuthController extends Controller
{
    public const PROVIDERS = ['google', 'facebook', 'apple', 'discord'];

    /** Providers that have credentials: the app only shows those. */
    public function providers()
    {
        return ['providers' => array_values(array_filter(
            self::PROVIDERS,
            fn ($p) => filled(config("services.$p.client_id")),
        ))];
    }

    public function start(Request $request, string $provider)
    {
        $this->check($provider);
        // Signed in as a guest: the new login is attached to this account.
        $user = $request->user('sanctum');
        $state = Crypt::encryptString(json_encode([
            'uid' => $user?->id,
            'exp' => now()->addMinutes(10)->timestamp,
        ]));

        $driver = Socialite::driver($provider)->stateless()->with(['state' => $state]);
        if ($provider === 'apple') {
            // Apple only sends name and email with form_post.
            $driver->scopes(['name', 'email'])->with(['state' => $state, 'response_mode' => 'form_post']);
        }

        return ['url' => $driver->redirect()->getTargetUrl()];
    }

    public function callback(Request $request, string $provider)
    {
        $this->check($provider);
        try {
            $uid = $this->readState((string) $request->input('state'));
            $social = Socialite::driver($provider)->stateless()->user();
            [$user, $created] = $this->resolve($provider, $social, $uid);
        } catch (Throwable $e) {
            Log::warning("Social login $provider failed: ".$e->getMessage());

            return redirect()->away('petitbac://auth?error=failed');
        }
        $code = Str::random(48);
        Cache::put("social-code:$code", ['id' => $user->id, 'created' => $created], now()->addMinutes(2));

        return redirect()->away('petitbac://auth?code='.$code);
    }

    /** The app trades the one-time code for an API token. */
    public function exchange(Request $request)
    {
        $data = $request->validate(['code' => 'required|string|size:48']);
        $entry = Cache::pull("social-code:{$data['code']}");
        abort_unless($entry, 422, 'invalid_code');
        $user = User::findOrFail($entry['id']);

        return [
            'token' => $user->createToken('app')->plainTextToken,
            'user' => app(AuthController::class)->meFor($user),
            // True when this login just created the account (not a return visit).
            'created' => $entry['created'],
        ];
    }

    /** @return array{0: User, 1: bool} the account and whether it was just created */
    private function resolve(string $provider, $social, ?int $uid): array
    {
        $identity = SocialIdentity::where('provider', $provider)->where('provider_id', (string) $social->getId())->first();
        if ($identity) {
            return [$identity->user, false];
        }
        $user = $uid ? User::find($uid) : null;
        $created = false;
        if (! $user) {
            $created = true;
            $user = User::create([
                'name' => Str::limit(trim((string) ($social->getName() ?: $social->getNickname() ?: 'Joueur')), 16, ''),
                'avatar' => 'p01',
            ]);
        }
        SocialIdentity::create([
            'user_id' => $user->id,
            'provider' => $provider,
            'provider_id' => (string) $social->getId(),
            'email' => $social->getEmail(),
        ]);

        return [$user, $created];
    }

    private function readState(string $state): ?int
    {
        $data = json_decode(Crypt::decryptString($state), true);
        abort_if(! is_array($data) || ($data['exp'] ?? 0) < now()->timestamp, 422, 'state_expired');

        return $data['uid'] ?? null;
    }

    private function check(string $provider): void
    {
        abort_unless(in_array($provider, self::PROVIDERS, true) && filled(config("services.$provider.client_id")), 404, 'provider_unavailable');
    }
}
