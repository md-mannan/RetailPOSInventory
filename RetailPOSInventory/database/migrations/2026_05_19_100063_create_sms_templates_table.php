<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('sms_templates', function (Blueprint $table) {
            $table->id();
            $table->string('slug', 100);
            $table->text('body');
            $table->timestamps();
            $table->foreignId('company_id')->constrained('companies')->cascadeOnDelete();
            $table->unique(array (
  0 => 'company_id',
  1 => 'slug',
), 'uk_sms_tpl');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('sms_templates');
    }
};
