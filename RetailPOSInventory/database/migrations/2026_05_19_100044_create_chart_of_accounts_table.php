<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('chart_of_accounts', function (Blueprint $table) {
            $table->id();
            $table->string('code', 50);
            $table->string('name', 255);
            $table->enum('type', array (
  0 => 'asset',
  1 => 'liability',
  2 => 'equity',
  3 => 'income',
  4 => 'expense',
));
            $table->unsignedBigInteger('parent_id')->nullable();
            $table->boolean('is_active')->default(1);
            $table->timestamps();
            $table->foreignId('company_id')->constrained('companies')->cascadeOnDelete();
            $table->unique(array (
  0 => 'company_id',
  1 => 'code',
), 'uk_coa');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('chart_of_accounts');
    }
};
