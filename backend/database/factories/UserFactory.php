<?php

namespace Database\Factories;

use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Str;

/**
 * @extends Factory<User>
 */
class UserFactory extends Factory
{
    /**
     * The current password being used by the factory.
     */
    protected static ?string $password;

    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'name' => fake()->firstName(),
            'avatar' => 'p'.str_pad((string) fake()->numberBetween(1, 24), 2, '0', STR_PAD_LEFT),
            'country' => 'FR',
            'language' => 'fr',
            'email' => fake()->unique()->safeEmail(),
            'password' => null,
            'remember_token' => Str::random(10),
        ];
    }

    /** A guest: a nickname and nothing else (no social features). */
    public function guest(): static
    {
        return $this->state(fn () => ['email' => null]);
    }

    /**
     * Indicate that the model's email address should be unverified.
     */
    public function unverified(): static
    {
        return $this->state(fn (array $attributes) => [
            'email_verified_at' => null,
        ]);
    }
}
