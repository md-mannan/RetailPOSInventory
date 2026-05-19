<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('payment_methods', function (Blueprint $table) {
            $table->id();
            $table->string('name', 100);
            $table->string('code', 50);
            $table->boolean('is_active')->default(1);
            $table->boolean('requires_reference')->default(0);
            $table->timestamps();
            $table->foreignId('company_id')->constrained('companies')->cascadeOnDelete();
            $table->unique(array (
  0 => 'company_id',
  1 => 'code',
), 'uk_payment_methods');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('payment_methods');
    }
};
