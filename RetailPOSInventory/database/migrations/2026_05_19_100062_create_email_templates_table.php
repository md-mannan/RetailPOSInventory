<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('email_templates', function (Blueprint $table) {
            $table->id();
            $table->string('slug', 100);
            $table->string('subject', 255);
            $table->longText('body_html');
            $table->boolean('is_default')->default(0);
            $table->timestamps();
            $table->foreignId('company_id')->constrained('companies')->cascadeOnDelete();
            $table->unique(array (
  0 => 'company_id',
  1 => 'slug',
), 'uk_email_tpl');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('email_templates');
    }
};
