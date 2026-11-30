<?php

namespace App\Models;

use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Illuminate\Support\Str;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = ['name', 'avatar', 'country', 'language', 'email', 'password', 'fcm_token'];

    protected $hidden = ['password', 'remember_token', 'fcm_token', 'email'];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'xp' => 'integer',
            'photo_at' => 'datetime',
        ];
    }

    protected static function booted(): void
    {
        static::creating(function (User $user) {
            $user->friend_code ??= static::newFriendCode();
        });
    }

    public static function newFriendCode(): string
    {
        do {
            $code = Str::upper(Str::random(6));
        } while (static::where('friend_code', $code)->exists());

        return $code;
    }

    /** Level from xp, same curve as the app: level n needs 50*(n-1)*n xp. */
    public function level(): int
    {
        $level = 1;
        while ($this->xp >= 50 * $level * ($level + 1)) {
            $level++;
        }

        return $level;
    }

    public function results(): HasMany
    {
        return $this->hasMany(GameResult::class);
    }

    public function identities(): HasMany
    {
        return $this->hasMany(SocialIdentity::class);
    }

    /** A real account: email or a social login. Guests are not. */
    public function isRegistered(): bool
    {
        return $this->email !== null || $this->identities()->exists();
    }

    /** Public card shown to other players. */
    public function card(): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            // Own picture when there is one: "photo:<id>:<version>".
            'avatar' => $this->photo_path ? 'photo:'.$this->id.':'.$this->photo_at?->timestamp : $this->avatar,
            'avatar_id' => $this->avatar,
            'country' => $this->country,
            'level' => $this->level(),
        ];
    }

    /** Accepted friends, whichever side sent the request. */
    public function friendIds(): array
    {
        return Friendship::where('status', 'accepted')
            ->where(fn ($q) => $q->where('user_id', $this->id)->orWhere('friend_id', $this->id))
            ->get()
            ->map(fn (Friendship $f) => $f->user_id === $this->id ? $f->friend_id : $f->user_id)
            ->all();
    }

    public function isFriendWith(User $other): bool
    {
        return in_array($other->id, $this->friendIds(), true);
    }
}
