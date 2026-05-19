<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('tasks', function (Blueprint $table) {
            $table->id();
            $table->string('title', 255);
            $table->text('description')->nullable();
            $table->enum('priority', array (
  0 => 'low',
  1 => 'medium',
  2 => 'high',
  3 => 'urgent',
))->default('medium');
            $table->enum('status', array (
  0 => 'todo',
  1 => 'in_progress',
  2 => 'review',
  3 => 'done',
))->default('todo');
            $table->date('due_date')->nullable();
            $table->timestamps();
            $table->foreignId('project_id')->constrained('projects')->cascadeOnDelete();
            $table->foreignId('assigned_to')->nullable()->constrained('employees')->nullOnDelete();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('tasks');
    }
};
