<?php

namespace App\Services\Push;

use App\Models\User;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Throwable;

/**
 * Firebase Cloud Messaging HTTP v1, authenticated with a service account
 * (FIREBASE_CREDENTIALS = path of the JSON key).
 */
class FcmPushNotifier implements PushNotifier
{
    public function __construct(private array $credentials) {}

    public function send(User $user, string $title, string $body, array $data = []): void
    {
        if (! $user->fcm_token) {
            return;
        }
        try {
            $project = $this->credentials['project_id'];
            Http::withToken($this->accessToken())
                ->post("https://fcm.googleapis.com/v1/projects/$project/messages:send", [
                    'message' => [
                        'token' => $user->fcm_token,
                        'notification' => ['title' => $title, 'body' => $body],
                        'data' => array_map('strval', $data),
                    ],
                ])->throw();
        } catch (Throwable $e) {
            Log::warning('fcm push failed', ['user' => $user->id, 'error' => $e->getMessage()]);
        }
    }

    private function accessToken(): string
    {
        return Cache::remember('fcm.access_token', 3000, function () {
            $now = time();
            $enc = fn (array $part) => rtrim(strtr(base64_encode(json_encode($part)), '+/', '-_'), '=');
            $unsigned = $enc(['alg' => 'RS256', 'typ' => 'JWT']).'.'.$enc([
                'iss' => $this->credentials['client_email'],
                'scope' => 'https://www.googleapis.com/auth/firebase.messaging',
                'aud' => 'https://oauth2.googleapis.com/token',
                'iat' => $now,
                'exp' => $now + 3600,
            ]);
            openssl_sign($unsigned, $signature, $this->credentials['private_key'], 'sha256WithRSAEncryption');
            $jwt = $unsigned.'.'.rtrim(strtr(base64_encode($signature), '+/', '-_'), '=');

            return Http::asForm()->post('https://oauth2.googleapis.com/token', [
                'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
                'assertion' => $jwt,
            ])->throw()->json('access_token');
        });
    }
}
