<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('units', function (Blueprint $table) {
            $table->id();
            $table->string('name', 100);
            $table->string('short_name', 20);
            $table->unsignedBigInteger('base_unit_id')->nullable();
            $table->enum('operator', array (
  0 => '*',
  1 => '/',
))->nullable();
            $table->decimal('operation_value', 18, 6)->nullable();
            $table->timestamps();
            $table->foreignId('company_id')->constrained('companies')->cascadeOnDelete();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('units');
    }
};
