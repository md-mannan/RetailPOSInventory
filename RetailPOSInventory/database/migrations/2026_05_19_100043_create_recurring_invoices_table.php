<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('recurring_invoices', function (Blueprint $table) {
            $table->id();
            $table->enum('frequency', array (
  0 => 'daily',
  1 => 'weekly',
  2 => 'monthly',
  3 => 'yearly',
));
            $table->unsignedInteger('interval_count')->default(1);
            $table->dateTime('next_run_at');
            $table->dateTime('ends_at')->nullable();
            $table->json('template_json');
            $table->boolean('is_active')->default(1);
            $table->timestamps();
            $table->foreignId('company_id')->constrained('companies')->restrictOnDelete();
            $table->foreignId('customer_id')->constrained('customers')->cascadeOnDelete();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('recurring_invoices');
    }
};
