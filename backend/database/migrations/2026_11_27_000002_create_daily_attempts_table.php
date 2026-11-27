<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // One attempt per player and per day at the shared daily challenge.
        Schema::create('daily_attempts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->date('day');
            $table->string('language', 5);
            $table->string('letter', 1);
            $table->timestamp('started_at');
            $table->timestamp('finished_at')->nullable();
            $table->json('answers')->nullable();
            $table->integer('score')->nullable();
            $table->unsignedSmallInteger('valid')->default(0);
            $table->string('country', 2)->nullable();
            $table->timestamps();
            $table->unique(['user_id', 'day']);
            $table->index(['day', 'score']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('daily_attempts');
    }
};
