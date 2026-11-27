<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('rooms', function (Blueprint $table) {
            $table->id();
            $table->string('code', 6)->unique();
            $table->foreignId('host_id')->constrained('users');
            $table->string('status', 16)->default('waiting')->index(); // waiting|playing|finished
            $table->string('visibility', 16)->default('private'); // private|public
            $table->string('mode', 16)->default('classic'); // classic|teams
            $table->string('language', 5)->default('fr');
            $table->json('settings');
            $table->unsignedSmallInteger('current_round')->default(0);
            $table->json('used_letters');
            $table->timestamps();
            $table->index(['visibility', 'status', 'language']);
        });

        Schema::create('room_players', function (Blueprint $table) {
            $table->id();
            $table->foreignId('room_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->unsignedTinyInteger('team')->nullable();
            $table->integer('score')->default(0);
            $table->timestamp('left_at')->nullable();
            $table->timestamps();
            $table->unique(['room_id', 'user_id']);
        });

        Schema::create('rounds', function (Blueprint $table) {
            $table->id();
            $table->foreignId('room_id')->constrained()->cascadeOnDelete();
            $table->unsignedSmallInteger('number');
            $table->string('letter', 1);
            $table->string('status', 16)->default('playing'); // playing|collecting|review
            $table->timestamp('starts_at');
            $table->timestamp('ends_at');
            $table->foreignId('stopped_by')->nullable()->constrained('users');
            $table->timestamp('collect_until')->nullable();
            $table->timestamps();
            $table->unique(['room_id', 'number']);
        });

        Schema::create('answers', function (Blueprint $table) {
            $table->id();
            $table->foreignId('round_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('category_id', 64);
            $table->string('value', 80)->default('');
            $table->string('status', 16)->default('empty');
            $table->unsignedTinyInteger('points')->default(0);
            $table->string('corrected', 80)->nullable();
            $table->string('contest', 16)->nullable(); // open|accepted|rejected
            $table->timestamps();
            $table->unique(['round_id', 'user_id', 'category_id']);
        });

        Schema::create('round_submissions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('round_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->timestamps();
            $table->unique(['round_id', 'user_id']);
        });

        Schema::create('contest_votes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('answer_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->boolean('accept');
            $table->timestamps();
            $table->unique(['answer_id', 'user_id']);
        });

        Schema::create('messages', function (Blueprint $table) {
            $table->id();
            $table->foreignId('room_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('body', 300);
            $table->timestamps();
        });

        Schema::create('friendships', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('friend_id')->constrained('users')->cascadeOnDelete();
            $table->string('status', 16)->default('pending'); // pending|accepted
            $table->timestamps();
            $table->unique(['user_id', 'friend_id']);
        });

        Schema::create('game_results', function (Blueprint $table) {
            $table->id();
            $table->foreignId('room_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->integer('score');
            $table->unsignedSmallInteger('rank');
            $table->unsignedSmallInteger('players');
            $table->boolean('won');
            $table->string('season', 7)->index(); // 2026-11
            $table->string('country', 2)->nullable();
            $table->timestamps();
            $table->unique(['room_id', 'user_id']);
        });

        // Words accepted by contest votes: the shared dictionary grows.
        Schema::create('learned_words', function (Blueprint $table) {
            $table->id();
            $table->string('language', 5);
            $table->string('category_id', 64);
            $table->string('word', 80);
            $table->string('word_key', 80);
            $table->timestamps();
            $table->unique(['language', 'category_id', 'word_key']);
        });
    }

    public function down(): void
    {
        foreach (['learned_words', 'game_results', 'friendships', 'messages', 'contest_votes',
            'round_submissions', 'answers', 'rounds', 'room_players', 'rooms'] as $t) {
            Schema::dropIfExists($t);
        }
    }
};
