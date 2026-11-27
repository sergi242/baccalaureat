<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('tournaments', function (Blueprint $table) {
            $table->id();
            $table->string('code', 6)->unique();
            $table->foreignId('host_id')->constrained('users');
            $table->string('name', 40);
            $table->string('status', 16)->default('registering')->index(); // registering|running|finished|cancelled
            $table->string('language', 5)->default('fr');
            $table->json('settings');
            $table->unsignedTinyInteger('max_players')->default(8);
            $table->unsignedTinyInteger('size')->nullable(); // bracket size, power of two
            $table->foreignId('champion_id')->nullable()->constrained('users');
            $table->timestamp('started_at')->nullable();
            $table->timestamp('finished_at')->nullable();
            $table->timestamps();
        });

        Schema::create('tournament_players', function (Blueprint $table) {
            $table->id();
            $table->foreignId('tournament_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->unsignedTinyInteger('seed')->nullable(); // 1 = best
            $table->unsignedTinyInteger('eliminated_round')->nullable();
            $table->timestamps();
            $table->unique(['tournament_id', 'user_id']);
        });

        Schema::create('tournament_matches', function (Blueprint $table) {
            $table->id();
            $table->foreignId('tournament_id')->constrained()->cascadeOnDelete();
            $table->unsignedTinyInteger('round');
            $table->unsignedTinyInteger('slot');
            $table->foreignId('player1_id')->nullable()->constrained('users');
            $table->foreignId('player2_id')->nullable()->constrained('users');
            $table->foreignId('winner_id')->nullable()->constrained('users');
            $table->foreignId('room_id')->nullable()->constrained()->nullOnDelete();
            $table->string('status', 16)->default('pending'); // pending|ready|done
            $table->string('result', 16)->nullable(); // normal|tiebreak|forfeit|walkover|bye
            $table->timestamp('ready_until')->nullable();
            $table->timestamps();
            $table->unique(['tournament_id', 'round', 'slot']);
        });

        Schema::table('rooms', function (Blueprint $table) {
            // No foreign key: tournament_matches.room_id already points the other way.
            $table->unsignedBigInteger('tournament_match_id')->nullable()->index();
        });

        Schema::table('rounds', function (Blueprint $table) {
            $table->timestamp('review_until')->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('rounds', fn (Blueprint $t) => $t->dropColumn('review_until'));
        Schema::table('rooms', fn (Blueprint $t) => $t->dropColumn('tournament_match_id'));
        foreach (['tournament_matches', 'tournament_players', 'tournaments'] as $table) {
            Schema::dropIfExists($table);
        }
    }
};
