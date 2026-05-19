<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('notification_logs', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('company_id');
            $table->enum('channel', array (
  0 => 'email',
  1 => 'sms',
  2 => 'whatsapp',
));
            $table->string('recipient', 255);
            $table->string('subject', 255)->nullable();
            $table->text('body')->nullable();
            $table->enum('status', array (
  0 => 'queued',
  1 => 'sent',
  2 => 'failed',
));
            $table->string('reference_type', 100)->nullable();
            $table->unsignedBigInteger('reference_id')->nullable();
            $table->text('error_message')->nullable();
            $table->index(array (
  0 => 'reference_type',
  1 => 'reference_id',
), 'idx_notif_ref');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('notification_logs');
    }
};
