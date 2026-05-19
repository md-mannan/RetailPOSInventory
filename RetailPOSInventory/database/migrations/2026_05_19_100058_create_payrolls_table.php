<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('payrolls', function (Blueprint $table) {
            $table->id();
            $table->string('reference_no', 50);
            $table->date('period_start');
            $table->date('period_end');
            $table->enum('status', array (
  0 => 'draft',
  1 => 'processed',
  2 => 'paid',
))->default('draft');
            $table->decimal('total_amount', 18, 4)->default(0);
            $table->timestamps();
            $table->foreignId('company_id')->constrained('companies')->cascadeOnDelete();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('payrolls');
    }
};
