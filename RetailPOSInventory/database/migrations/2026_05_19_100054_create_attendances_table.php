<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('attendances', function (Blueprint $table) {
            $table->id();
            $table->date('date');
            $table->dateTime('clock_in')->nullable();
            $table->dateTime('clock_out')->nullable();
            $table->enum('status', array (
  0 => 'present',
  1 => 'absent',
  2 => 'late',
  3 => 'half_day',
  4 => 'holiday',
  5 => 'leave',
));
            $table->string('notes', 255)->nullable();
            $table->timestamps();
            $table->foreignId('employee_id')->constrained('employees')->cascadeOnDelete();
            $table->unique(array (
  0 => 'employee_id',
  1 => 'date',
), 'uk_attendance');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('attendances');
    }
};
