<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('language_translations', function (Blueprint $table) {
            $table->id();
            $table->string('group', 100);
            $table->string('key', 191);
            $table->text('value');
            $table->timestamps();
            $table->foreignId('language_id')->constrained('languages')->cascadeOnDelete();
            $table->unique(array (
  0 => 'language_id',
  1 => 'group',
  2 => 'key',
), 'uk_trans');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('language_translations');
    }
};
