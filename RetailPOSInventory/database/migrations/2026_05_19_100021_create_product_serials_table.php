<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('product_serials', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('variant_id')->nullable();
            $table->string('serial_number', 191);
            $table->string('imei', 50)->nullable();
            $table->enum('status', array (
  0 => 'in_stock',
  1 => 'sold',
  2 => 'returned',
  3 => 'defective',
))->default('in_stock');
            $table->unsignedBigInteger('sale_item_id')->nullable();
            $table->timestamps();
            $table->foreignId('product_id')->constrained('products')->cascadeOnDelete();
            $table->foreignId('warehouse_id')->constrained('warehouses')->cascadeOnDelete();
            $table->unique(array (
  0 => 'product_id',
  1 => 'serial_number',
), 'uk_serial');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('product_serials');
    }
};
