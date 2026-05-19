<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('stock_movements', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('variant_id')->nullable();
            $table->enum('type', array (
  0 => 'purchase',
  1 => 'sale',
  2 => 'adjustment',
  3 => 'transfer_in',
  4 => 'transfer_out',
  5 => 'opening',
  6 => 'count',
  7 => 'return_sale',
  8 => 'return_purchase',
));
            $table->string('reference_type', 100)->nullable();
            $table->unsignedBigInteger('reference_id')->nullable();
            $table->decimal('quantity_before', 18, 4);
            $table->decimal('quantity_change', 18, 4);
            $table->decimal('quantity_after', 18, 4);
            $table->text('notes')->nullable();
            $table->foreignId('warehouse_id')->constrained('warehouses')->restrictOnDelete();
            $table->foreignId('product_id')->constrained('products')->restrictOnDelete();
            $table->foreignId('user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->index(array (
  0 => 'reference_type',
  1 => 'reference_id',
), 'idx_movements_ref');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('stock_movements');
    }
};
