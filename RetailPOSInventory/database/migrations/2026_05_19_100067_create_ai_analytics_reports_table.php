<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('ai_analytics_reports', function (Blueprint $table) {
            $table->id();
            $table->string('report_type', 100);
            $table->date('period_start');
            $table->date('period_end');
            $table->json('insights_json');
            $table->timestamp('generated_at')->useCurrent();
            $table->foreignId('company_id')->constrained('companies')->cascadeOnDelete();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('ai_analytics_reports');
    }
};
