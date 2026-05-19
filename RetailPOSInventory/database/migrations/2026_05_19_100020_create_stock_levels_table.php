<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('stock_levels', function (Blueprint $table) {
            $table->id();
            $table->decimal('quantity', 18, 4)->default(0);
            $table->decimal('reserved_qty', 18, 4)->default(0);
            $table->foreignId('warehouse_id')->constrained('warehouses')->cascadeOnDelete();
            $table->foreignId('product_id')->constrained('products')->cascadeOnDelete();
            $table->foreignId('variant_id')->constrained('product_variants')->cascadeOnDelete();
            $table->unique(array (
  0 => 'warehouse_id',
  1 => 'product_id',
  2 => 'variant_id',
), 'uk_stock');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('stock_levels');
    }
};
