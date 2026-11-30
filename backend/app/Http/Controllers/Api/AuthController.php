<?php

namespace App\Http\Controllers\Api;

use App\Game\Dictionary;
use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;

class AuthController extends Controller
{
    private function profileRules(bool $required): array
    {
        $req = $required ? 'required' : 'sometimes';

        return [
            'name' => [$req, 'string', 'min:1', 'max:16'],
            'avatar' => ['sometimes', 'string', 'max:16'],
            'country' => ['sometimes', 'nullable', 'string', 'size:2', 'alpha'],
            'language' => ['sometimes', Rule::in(Dictionary::LANGUAGES)],
            'fcm_token' => ['sometimes', 'nullable', 'string', 'max:512'],
        ];
    }

    /** Creates a guest account: no email needed to play. */
    public function guest(Request $request)
    {
        $data = $request->validate($this->profileRules(true));
        if (isset($data['country'])) {
            $data['country'] = strtoupper($data['country']);
        }
        $user = User::create($data);

        return response()->json([
            'token' => $user->createToken('app')->plainTextToken,
            'user' => $this->me($user),
        ], 201);
    }

    /** Creates a real account straight away (email + password, no guest first). */
    public function signup(Request $request)
    {
        $data = $request->validate([
            'email' => ['required', 'email', 'max:190', Rule::unique('users')],
            'password' => ['required', 'string', 'min:8'],
            'name' => ['sometimes', 'nullable', 'string', 'min:1', 'max:16'],
            'avatar' => ['sometimes', 'string', 'max:16'],
            'country' => ['sometimes', 'nullable', 'string', 'size:2', 'alpha'],
            'language' => ['sometimes', Rule::in(Dictionary::LANGUAGES)],
        ]);
        $data['name'] = $data['name'] ?? \Illuminate\Support\Str::limit(strstr($data['email'], '@', true), 16, '');
        if (isset($data['country'])) {
            $data['country'] = strtoupper($data['country']);
        }
        $user = User::create($data);

        return response()->json([
            'token' => $user->createToken('app')->plainTextToken,
            'user' => $this->me($user),
            'created' => true,
        ], 201);
    }

    /** Adds email + password to the current guest so it can log in elsewhere. */
    public function register(Request $request)
    {
        $user = $request->user();
        $data = $request->validate([
            'email' => ['required', 'email', 'max:190', Rule::unique('users')->ignore($user->id)],
            'password' => ['required', 'string', 'min:8'],
        ]);
        $user->update($data);

        return ['user' => $this->me($user)];
    }

    public function login(Request $request)
    {
        $data = $request->validate(['email' => 'required|email', 'password' => 'required|string']);
        $user = User::where('email', $data['email'])->first();
        abort_unless($user && $user->password && Hash::check($data['password'], $user->password), 422, 'invalid_credentials');

        return [
            'token' => $user->createToken('app')->plainTextToken,
            'user' => $this->me($user),
            'created' => false,
        ];
    }

    public function show(Request $request)
    {
        return ['user' => $this->me($request->user())];
    }

    public function update(Request $request)
    {
        $data = $request->validate($this->profileRules(false));
        if (isset($data['country'])) {
            $data['country'] = strtoupper($data['country']);
        }
        $request->user()->update($data);

        return ['user' => $this->me($request->user())];
    }

    /** Own profile picture (square JPEG/PNG/WebP, 2 MB at most). */
    public function photo(Request $request)
    {
        $request->validate(['photo' => 'required|file|mimes:jpg,jpeg,png,webp|max:2048']);
        $user = $request->user();
        $file = $request->file('photo');
        $path = $file->storeAs('photos', $user->id.'-'.now()->timestamp.'.'.$file->extension(), 'local');
        if ($user->photo_path && $user->photo_path !== $path) {
            Storage::disk('local')->delete($user->photo_path);
        }
        $user->forceFill(['photo_path' => $path, 'photo_at' => now()])->save();

        return ['user' => $this->me($user->fresh())];
    }

    public function removePhoto(Request $request)
    {
        $user = $request->user();
        if ($user->photo_path) {
            Storage::disk('local')->delete($user->photo_path);
        }
        $user->forceFill(['photo_path' => null, 'photo_at' => null])->save();

        return ['user' => $this->me($user->fresh())];
    }

    /** Public: pictures are shown to every player. */
    public function showPhoto(User $user)
    {
        abort_unless($user->photo_path && Storage::disk('local')->exists($user->photo_path), 404);
        $type = match (strtolower(pathinfo($user->photo_path, PATHINFO_EXTENSION))) {
            'png' => 'image/png',
            'webp' => 'image/webp',
            default => 'image/jpeg',
        };

        return response()->file(Storage::disk('local')->path($user->photo_path), [
            'Content-Type' => $type,
            'X-Content-Type-Options' => 'nosniff',
            'Cache-Control' => 'public, max-age=31536000, immutable',
        ]);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->noContent();
    }

    public function meFor(User $user): array
    {
        return $this->me($user);
    }

    private function me(User $user): array
    {
        $results = $user->results();

        return $user->card() + [
            'friend_code' => $user->friend_code,
            'language' => $user->language,
            'xp' => $user->xp,
            'has_account' => $user->isRegistered(),
            // Own account only (never in the public card).
            'email' => $user->email,
            'has_password' => $user->password !== null,
            'providers' => $user->identities()->pluck('provider')->all(),
            'stats' => [
                'games' => (clone $results)->count(),
                'wins' => (clone $results)->where('won', true)->count(),
                'points' => (int) (clone $results)->sum('score'),
            ],
        ];
    }
}
