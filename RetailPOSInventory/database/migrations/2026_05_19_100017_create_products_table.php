<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('products', function (Blueprint $table) {
            $table->id();
            $table->enum('type', array (
  0 => 'standard',
  1 => 'variant',
  2 => 'combo',
  3 => 'service',
))->default('standard');
            $table->string('name', 255);
            $table->string('slug', 255)->nullable();
            $table->string('sku', 100)->nullable();
            $table->string('barcode', 100)->nullable();
            $table->decimal('cost', 18, 4)->default(0);
            $table->decimal('price', 18, 4)->default(0);
            $table->unsignedBigInteger('tax_id')->nullable();
            $table->text('description')->nullable();
            $table->string('image_path', 500)->nullable();
            $table->boolean('track_serial')->default(0);
            $table->boolean('track_imei')->default(0);
            $table->boolean('disable_sale')->default(0);
            $table->unsignedInteger('warranty_months')->nullable();
            $table->unsignedInteger('guarantee_months')->nullable();
            $table->decimal('length', 10, 2)->nullable();
            $table->decimal('width', 10, 2)->nullable();
            $table->decimal('height', 10, 2)->nullable();
            $table->decimal('weight', 10, 4)->nullable();
            $table->decimal('alert_quantity', 18, 4)->nullable();
            $table->timestamps();
            $table->softDeletes();
            $table->foreignId('company_id')->constrained('companies')->cascadeOnDelete();
            $table->foreignId('brand_id')->nullable()->constrained('brands')->nullOnDelete();
            $table->foreignId('category_id')->nullable()->constrained('categories')->nullOnDelete();
            $table->foreignId('unit_id')->nullable()->constrained('units')->nullOnDelete();
            $table->index(array (
  0 => 'company_id',
  1 => 'sku',
), 'idx_products_sku');
            $table->index(array (
  0 => 'company_id',
  1 => 'barcode',
), 'idx_products_barcode');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('products');
    }
};
