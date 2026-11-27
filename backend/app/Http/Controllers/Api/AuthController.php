<?php

namespace App\Http\Controllers\Api;

use App\Game\Dictionary;
use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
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

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->noContent();
    }

    private function me(User $user): array
    {
        $results = $user->results();

        return $user->card() + [
            'friend_code' => $user->friend_code,
            'language' => $user->language,
            'xp' => $user->xp,
            'has_account' => $user->email !== null,
            'stats' => [
                'games' => (clone $results)->count(),
                'wins' => (clone $results)->where('won', true)->count(),
                'points' => (int) (clone $results)->sum('score'),
            ],
        ];
    }
}
