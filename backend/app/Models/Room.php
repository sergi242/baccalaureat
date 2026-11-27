<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Support\Str;

class Room extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'settings' => 'array',
            'used_letters' => 'array',
            'current_round' => 'integer',
        ];
    }

    public static function newCode(): string
    {
        // No 0/O or 1/I to avoid typos when a code is read aloud.
        $alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
        do {
            $code = '';
            for ($i = 0; $i < 6; $i++) {
                $code .= $alphabet[random_int(0, strlen($alphabet) - 1)];
            }
        } while (static::where('code', $code)->exists());

        return $code;
    }

    public function getRouteKeyName(): string
    {
        return 'code';
    }

    public function host(): BelongsTo
    {
        return $this->belongsTo(User::class, 'host_id');
    }

    public function players(): HasMany
    {
        return $this->hasMany(RoomPlayer::class);
    }

    public function activePlayers(): HasMany
    {
        return $this->players()->whereNull('left_at');
    }

    public function rounds(): HasMany
    {
        return $this->hasMany(Round::class);
    }

    public function currentRound(): HasOne
    {
        return $this->hasOne(Round::class)->latestOfMany('number');
    }

    public function tournamentMatch(): BelongsTo
    {
        return $this->belongsTo(TournamentMatch::class, 'tournament_match_id');
    }

    public function isTournament(): bool
    {
        return $this->tournament_match_id !== null;
    }

    public function messages(): HasMany
    {
        return $this->hasMany(Message::class);
    }

    public function totalRounds(): int
    {
        return $this->settings['full_alphabet'] ?? false
            ? count($this->letterPool())
            : (int) $this->settings['rounds'];
    }

    /** Letters that can be drawn in this room. */
    public function letterPool(): array
    {
        $all = range('A', 'Z');
        if (($this->settings['full_alphabet'] ?? false) || ! ($this->settings['exclude_hard'] ?? true)) {
            return $all;
        }

        return array_values(array_diff($all, ['K', 'Q', 'W', 'X', 'Y', 'Z']));
    }

    public function hasPlayer(User $user): bool
    {
        return $this->activePlayers()->where('user_id', $user->id)->exists();
    }

    public function categoryIds(): array
    {
        return $this->settings['category_ids'];
    }

    public static function customId(string $name): string
    {
        return 'custom:'.Str::limit(trim($name), 28, '');
    }
}
