<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('roles', function (Blueprint $table) {
            $table->id();
            $table->string('name', 100);
            $table->string('slug', 100);
            $table->text('description')->nullable();
            $table->timestamps();
            $table->foreignId('company_id')->constrained('companies')->cascadeOnDelete();
            $table->unique(array (
  0 => 'company_id',
  1 => 'slug',
), 'uk_roles_slug');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('roles');
    }
};
