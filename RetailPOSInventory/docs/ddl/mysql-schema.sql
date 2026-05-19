-- =============================================================================
-- SuperRetail Enterprise — MySQL 8.0+ DDL optimized for ERD / reverse engineering
-- -----------------------------------------------------------------------------
-- • InnoDB + utf8mb4_unicode_ci on every table
-- • Every relationship declared with CONSTRAINT ... FOREIGN KEY (...)
-- • TABLE / COLUMN COMMENTs for labels in MySQL Workbench, DataGrip, dbeaver, etc.
-- • Header + line pattern for PO, GRN, purchase invoice, SO, delivery, sales invoice
-- • Multi-tenant: tenant_id on tenant-scoped rows; composite uniques where needed
-- • Apply with: mysql ... < mysql-schema.sql   (adjust database name first)
-- =============================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ---------------------------------------------------------------------------
-- 0) Platform & tenant root
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `plans` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Billable product SKU for SaaS',
  `code` VARCHAR(64) NOT NULL COMMENT 'Stable machine code',
  `name` VARCHAR(160) NOT NULL COMMENT 'Marketing / contract name',
  `is_active` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '1 = offered to new subscriptions',
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_plans_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='SaaS plan catalog (global)';

CREATE TABLE IF NOT EXISTS `tenants` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Retailer / billing isolation root',
  `name` VARCHAR(255) NOT NULL,
  `slug` VARCHAR(128) NOT NULL COMMENT 'Subdomain key',
  `default_locale` VARCHAR(16) NOT NULL DEFAULT 'en',
  `default_timezone` VARCHAR(64) NOT NULL DEFAULT 'UTC',
  `status` ENUM('provisioned','active','suspended','archived') NOT NULL DEFAULT 'provisioned',
  `plan_id` BIGINT UNSIGNED NULL COMMENT 'Denormalized pointer to current plan (mirror of active subscription)',
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_tenants_slug` (`slug`),
  KEY `idx_tenants_plan` (`plan_id`),
  CONSTRAINT `fk_tenants_plan` FOREIGN KEY (`plan_id`) REFERENCES `plans` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Tenant (retailer organisation)';

CREATE TABLE IF NOT EXISTS `tenant_domains` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `domain` VARCHAR(255) NOT NULL COMMENT 'Custom hostname mapped to tenant',
  `is_primary` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_tenant_domains_domain` (`domain`),
  KEY `idx_tenant_domains_tenant` (`tenant_id`),
  CONSTRAINT `fk_tenant_domains_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Vanity / custom domains per tenant';

CREATE TABLE IF NOT EXISTS `tenant_subscriptions` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `plan_id` BIGINT UNSIGNED NOT NULL,
  `status` ENUM('trialing','active','past_due','cancelled') NOT NULL DEFAULT 'active',
  `valid_from` DATE NOT NULL,
  `valid_to` DATE NULL COMMENT 'NULL = open-ended',
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_tsub_tenant_dates` (`tenant_id`,`valid_from`,`valid_to`),
  KEY `idx_tsub_plan` (`plan_id`),
  CONSTRAINT `fk_tsub_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_tsub_plan` FOREIGN KEY (`plan_id`) REFERENCES `plans` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Subscription history per tenant (ERD-friendly link tenants ↔ plans)';

-- ---------------------------------------------------------------------------
-- 1) Identity & RBAC
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `users` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `email` VARCHAR(255) NOT NULL,
  `password_hash` VARCHAR(255) NULL,
  `display_name` VARCHAR(160) NULL,
  `is_platform_admin` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = operator console only',
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Global login identity';

CREATE TABLE IF NOT EXISTS `tenant_users` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `is_owner` TINYINT(1) NOT NULL DEFAULT 0,
  `status` ENUM('invited','active','disabled') NOT NULL DEFAULT 'invited',
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_tenant_users` (`tenant_id`,`user_id`),
  KEY `idx_tenant_users_user` (`user_id`),
  CONSTRAINT `fk_tenant_users_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_tenant_users_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Membership of a user in a tenant';

CREATE TABLE IF NOT EXISTS `roles` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `code` VARCHAR(64) NOT NULL,
  `name` VARCHAR(128) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_roles_tenant_code` (`tenant_id`,`code`),
  KEY `idx_roles_tenant` (`tenant_id`),
  CONSTRAINT `fk_roles_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Role definition scoped to tenant';

CREATE TABLE IF NOT EXISTS `permissions` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `code` VARCHAR(128) NOT NULL COMMENT 'Dot notation e.g. inventory.items.edit',
  `description` VARCHAR(255) NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_permissions_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Global permission vocabulary';

CREATE TABLE IF NOT EXISTS `role_permissions` (
  `role_id` BIGINT UNSIGNED NOT NULL,
  `permission_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`role_id`,`permission_id`),
  KEY `idx_rp_permission` (`permission_id`),
  CONSTRAINT `fk_rp_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_rp_perm` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='N:M roles ↔ permissions';

CREATE TABLE IF NOT EXISTS `tenant_user_roles` (
  `tenant_user_id` BIGINT UNSIGNED NOT NULL,
  `role_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`tenant_user_id`,`role_id`),
  KEY `idx_tur_role` (`role_id`),
  CONSTRAINT `fk_tur_tu` FOREIGN KEY (`tenant_user_id`) REFERENCES `tenant_users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_tur_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='N:M tenant user ↔ roles';

CREATE TABLE IF NOT EXISTS `audit_logs` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NULL,
  `actor_user_id` BIGINT UNSIGNED NULL,
  `action` VARCHAR(128) NOT NULL,
  `entity_type` VARCHAR(128) NOT NULL,
  `entity_id` VARCHAR(64) NOT NULL,
  `payload_json` JSON NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_audit_tenant_time` (`tenant_id`,`created_at`),
  KEY `idx_audit_actor` (`actor_user_id`),
  CONSTRAINT `fk_audit_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_audit_user` FOREIGN KEY (`actor_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Immutable audit trail';

-- ---------------------------------------------------------------------------
-- 2) Tax (referenced by POS / sales lines)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `tax_codes` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `code` VARCHAR(32) NOT NULL,
  `name` VARCHAR(128) NOT NULL,
  `rate_percent` DECIMAL(9,4) NOT NULL DEFAULT 0.0000 COMMENT 'Percentage; 15.0000 = 15%',
  `is_inclusive` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = tax included in shelf price',
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_tax_codes_tenant_code` (`tenant_id`,`code`),
  CONSTRAINT `fk_tax_codes_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='VAT / GST style tax codes';

-- ---------------------------------------------------------------------------
-- 3) Organisation: regions, locations, POS registers & shifts
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `regions` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `name` VARCHAR(160) NOT NULL,
  `country_code` CHAR(2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_regions_tenant` (`tenant_id`),
  CONSTRAINT `fk_regions_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Geographic / statutory grouping';

CREATE TABLE IF NOT EXISTS `locations` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `region_id` BIGINT UNSIGNED NULL,
  `code` VARCHAR(64) NOT NULL,
  `name` VARCHAR(200) NOT NULL,
  `type` ENUM('warehouse','store','dc','virtual') NOT NULL DEFAULT 'store',
  `address_json` JSON NULL,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_locations_tenant_code` (`tenant_id`,`code`),
  KEY `idx_locations_region` (`region_id`),
  CONSTRAINT `fk_locations_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_locations_region` FOREIGN KEY (`region_id`) REFERENCES `regions` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Warehouse, store, DC, or virtual location';

CREATE TABLE IF NOT EXISTS `pos_registers` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `store_location_id` BIGINT UNSIGNED NOT NULL COMMENT 'Must be type store in application layer',
  `code` VARCHAR(64) NOT NULL,
  `name` VARCHAR(160) NULL,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pos_registers` (`tenant_id`,`store_location_id`,`code`),
  KEY `idx_pos_registers_store` (`store_location_id`),
  CONSTRAINT `fk_posreg_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_posreg_store` FOREIGN KEY (`store_location_id`) REFERENCES `locations` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='POS terminal / lane';

CREATE TABLE IF NOT EXISTS `pos_shifts` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `register_id` BIGINT UNSIGNED NOT NULL,
  `opened_by_user_id` BIGINT UNSIGNED NOT NULL,
  `closed_by_user_id` BIGINT UNSIGNED NULL,
  `opened_at` DATETIME NOT NULL,
  `closed_at` DATETIME NULL,
  `opening_float` DECIMAL(18,4) NOT NULL DEFAULT 0.0000,
  `closing_float` DECIMAL(18,4) NULL,
  `status` ENUM('open','closed','suspended') NOT NULL DEFAULT 'open',
  PRIMARY KEY (`id`),
  KEY `idx_shifts_tenant_reg` (`tenant_id`,`register_id`,`opened_at`),
  KEY `idx_shifts_open_user` (`opened_by_user_id`),
  KEY `idx_shifts_close_user` (`closed_by_user_id`),
  CONSTRAINT `fk_shifts_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_shifts_register` FOREIGN KEY (`register_id`) REFERENCES `pos_registers` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_shifts_open_user` FOREIGN KEY (`opened_by_user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_shifts_close_user` FOREIGN KEY (`closed_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Till shift (X/Z reporting scope)';

-- ---------------------------------------------------------------------------
-- 4) Item master, categories, UOM, barcodes, images, groups, lots
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `item_categories` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `parent_id` BIGINT UNSIGNED NULL,
  `name` VARCHAR(200) NOT NULL,
  `path` VARCHAR(1024) NOT NULL COMMENT 'Materialized path for tree UI',
  PRIMARY KEY (`id`),
  KEY `idx_item_cat_tenant_parent` (`tenant_id`,`parent_id`),
  CONSTRAINT `fk_item_cat_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_item_cat_parent` FOREIGN KEY (`parent_id`) REFERENCES `item_categories` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Hierarchical product category';

CREATE TABLE IF NOT EXISTS `vendors` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `code` VARCHAR(64) NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `payment_terms_days` INT UNSIGNED NOT NULL DEFAULT 0,
  `default_currency_code` CHAR(3) NOT NULL DEFAULT 'USD',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_vendors_tenant_code` (`tenant_id`,`code`),
  KEY `idx_vendors_tenant` (`tenant_id`),
  CONSTRAINT `fk_vendors_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Supplier / vendor master';

CREATE TABLE IF NOT EXISTS `items` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `sku` VARCHAR(128) NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `type` ENUM('inventory','assembly','service') NOT NULL DEFAULT 'inventory',
  `category_id` BIGINT UNSIGNED NULL,
  `primary_vendor_id` BIGINT UNSIGNED NULL COMMENT 'Preferred supplier hint',
  `valuation_method` ENUM('fifo','lifo','wac') NOT NULL DEFAULT 'fifo',
  `track_serial` TINYINT(1) NOT NULL DEFAULT 0,
  `track_batch` TINYINT(1) NOT NULL DEFAULT 0,
  `track_expiry` TINYINT(1) NOT NULL DEFAULT 0,
  `allow_negative` TINYINT(1) NOT NULL DEFAULT 0,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_items_tenant_sku` (`tenant_id`,`sku`),
  KEY `idx_items_category` (`category_id`),
  KEY `idx_items_primary_vendor` (`primary_vendor_id`),
  CONSTRAINT `fk_items_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_items_category` FOREIGN KEY (`category_id`) REFERENCES `item_categories` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_items_primary_vendor` FOREIGN KEY (`primary_vendor_id`) REFERENCES `vendors` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Item / SKU master';

CREATE TABLE IF NOT EXISTS `item_uoms` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `item_id` BIGINT UNSIGNED NOT NULL,
  `uom_code` VARCHAR(32) NOT NULL COMMENT 'EA, CS, PK ...',
  `is_base` TINYINT(1) NOT NULL DEFAULT 0,
  `factor_to_base` DECIMAL(18,6) NOT NULL DEFAULT 1.000000,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_item_uoms` (`tenant_id`,`item_id`,`uom_code`),
  KEY `idx_item_uoms_item` (`item_id`),
  CONSTRAINT `fk_item_uoms_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_item_uoms_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Units of measure per item';

CREATE TABLE IF NOT EXISTS `item_barcodes` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `item_id` BIGINT UNSIGNED NOT NULL,
  `barcode` VARCHAR(64) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_item_barcodes` (`tenant_id`,`barcode`),
  KEY `idx_item_barcodes_item` (`item_id`),
  CONSTRAINT `fk_ib_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_ib_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Alternate GTIN / barcode per item';

CREATE TABLE IF NOT EXISTS `item_images` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `item_id` BIGINT UNSIGNED NOT NULL,
  `storage_key` VARCHAR(512) NOT NULL COMMENT 'Object storage key or URL',
  `sort_order` INT UNSIGNED NOT NULL DEFAULT 0,
  `is_primary` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_item_images_item` (`item_id`),
  CONSTRAINT `fk_item_img_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_item_img_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Product images';

CREATE TABLE IF NOT EXISTS `item_groups` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `parent_id` BIGINT UNSIGNED NULL,
  `code` VARCHAR(64) NOT NULL,
  `name` VARCHAR(200) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_item_groups_tenant_code` (`tenant_id`,`code`),
  KEY `idx_item_groups_parent` (`parent_id`),
  CONSTRAINT `fk_item_groups_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_item_groups_parent` FOREIGN KEY (`parent_id`) REFERENCES `item_groups` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Merchandising / reporting group (parallel to category)';

CREATE TABLE IF NOT EXISTS `item_group_items` (
  `item_group_id` BIGINT UNSIGNED NOT NULL,
  `item_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`item_group_id`,`item_id`),
  KEY `idx_igi_item` (`item_id`),
  CONSTRAINT `fk_igi_group` FOREIGN KEY (`item_group_id`) REFERENCES `item_groups` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_igi_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='N:M item ↔ merchandising group';

CREATE TABLE IF NOT EXISTS `inventory_lots` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `item_id` BIGINT UNSIGNED NOT NULL,
  `lot_code` VARCHAR(128) NULL,
  `serial_no` VARCHAR(128) NULL,
  `expiry_date` DATE NULL,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_lots_tenant_item` (`tenant_id`,`item_id`),
  CONSTRAINT `fk_lots_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_lots_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Batch / serial / expiry traceability';

CREATE TABLE IF NOT EXISTS `stock_ledger` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `location_id` BIGINT UNSIGNED NOT NULL,
  `item_id` BIGINT UNSIGNED NOT NULL,
  `lot_id` BIGINT UNSIGNED NULL,
  `movement_type` ENUM('purchase_receipt','transfer_in','transfer_out','pos_sale','adjustment','assembly','disassembly') NOT NULL,
  `qty_delta` DECIMAL(18,4) NOT NULL,
  `unit_cost` DECIMAL(18,6) NULL,
  `source_doc_type` VARCHAR(64) NULL COMMENT 'Polymorphic source header type',
  `source_doc_id` BIGINT UNSIGNED NULL COMMENT 'Polymorphic source header id',
  `occurred_at` DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_stock_ledger_hot` (`tenant_id`,`location_id`,`item_id`,`occurred_at`),
  KEY `idx_stock_ledger_lot` (`lot_id`),
  CONSTRAINT `fk_sl_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_sl_loc` FOREIGN KEY (`location_id`) REFERENCES `locations` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_sl_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_sl_lot` FOREIGN KEY (`lot_id`) REFERENCES `inventory_lots` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Immutable inventory movement facts';

-- ---------------------------------------------------------------------------
-- 5) Parties: customers
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `customers` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `code` VARCHAR(64) NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `email` VARCHAR(255) NULL,
  `phone` VARCHAR(64) NULL,
  `credit_limit` DECIMAL(18,2) NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_customers_tenant_code` (`tenant_id`,`code`),
  KEY `idx_customers_tenant` (`tenant_id`),
  CONSTRAINT `fk_customers_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Customer master (B2B + loyalty / house account)';

-- ---------------------------------------------------------------------------
-- 6) Purchase: PO → GRN lines → AP invoice lines
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `purchase_orders` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `vendor_id` BIGINT UNSIGNED NOT NULL,
  `ship_to_location_id` BIGINT UNSIGNED NOT NULL COMMENT 'Receiving site',
  `doc_no` VARCHAR(64) NOT NULL,
  `status` ENUM('draft','approved','closed','cancelled') NOT NULL DEFAULT 'draft',
  `order_date` DATE NOT NULL,
  `currency_code` CHAR(3) NOT NULL,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_po_tenant_doc` (`tenant_id`,`doc_no`),
  KEY `idx_po_vendor` (`vendor_id`),
  KEY `idx_po_ship_to` (`ship_to_location_id`),
  CONSTRAINT `fk_po_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_po_vendor` FOREIGN KEY (`vendor_id`) REFERENCES `vendors` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_po_ship_to` FOREIGN KEY (`ship_to_location_id`) REFERENCES `locations` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Purchase order header';

CREATE TABLE IF NOT EXISTS `purchase_order_lines` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `purchase_order_id` BIGINT UNSIGNED NOT NULL,
  `line_no` INT UNSIGNED NOT NULL,
  `item_id` BIGINT UNSIGNED NOT NULL,
  `qty_ordered` DECIMAL(18,4) NOT NULL,
  `unit_price` DECIMAL(18,6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_poline_po lineno` (`purchase_order_id`,`line_no`),
  KEY `idx_poline_tenant` (`tenant_id`),
  KEY `idx_poline_item` (`item_id`),
  CONSTRAINT `fk_poline_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_poline_po` FOREIGN KEY (`purchase_order_id`) REFERENCES `purchase_orders` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_poline_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Purchase order line';

CREATE TABLE IF NOT EXISTS `goods_receipts` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `purchase_order_id` BIGINT UNSIGNED NOT NULL,
  `receive_location_id` BIGINT UNSIGNED NOT NULL,
  `doc_no` VARCHAR(64) NOT NULL,
  `received_at` DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_grn_tenant_doc` (`tenant_id`,`doc_no`),
  KEY `idx_grn_po` (`purchase_order_id`),
  KEY `idx_grn_loc` (`receive_location_id`),
  CONSTRAINT `fk_grn_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_grn_po` FOREIGN KEY (`purchase_order_id`) REFERENCES `purchase_orders` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_grn_loc` FOREIGN KEY (`receive_location_id`) REFERENCES `locations` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Goods receipt note (GRN) header';

CREATE TABLE IF NOT EXISTS `goods_receipt_lines` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `goods_receipt_id` BIGINT UNSIGNED NOT NULL,
  `purchase_order_line_id` BIGINT UNSIGNED NOT NULL,
  `qty_received` DECIMAL(18,4) NOT NULL,
  `lot_id` BIGINT UNSIGNED NULL,
  PRIMARY KEY (`id`),
  KEY `idx_grnl_grn` (`goods_receipt_id`),
  KEY `idx_grnl_pol` (`purchase_order_line_id`),
  KEY `idx_grnl_lot` (`lot_id`),
  CONSTRAINT `fk_grnl_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_grnl_grn` FOREIGN KEY (`goods_receipt_id`) REFERENCES `goods_receipts` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_grnl_pol` FOREIGN KEY (`purchase_order_line_id`) REFERENCES `purchase_order_lines` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_grnl_lot` FOREIGN KEY (`lot_id`) REFERENCES `inventory_lots` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='GRN line ties receipt to PO line + optional lot';

CREATE TABLE IF NOT EXISTS `purchase_invoices` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `vendor_id` BIGINT UNSIGNED NOT NULL,
  `doc_no` VARCHAR(64) NOT NULL,
  `invoice_date` DATE NOT NULL,
  `currency_code` CHAR(3) NOT NULL,
  `status` ENUM('draft','posted','paid','void') NOT NULL DEFAULT 'draft',
  `total_amount` DECIMAL(18,4) NOT NULL DEFAULT 0.0000,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pi_tenant_doc` (`tenant_id`,`doc_no`),
  KEY `idx_pi_vendor` (`vendor_id`),
  CONSTRAINT `fk_pi_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_pi_vendor` FOREIGN KEY (`vendor_id`) REFERENCES `vendors` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Supplier AP invoice (3-way match target)';

CREATE TABLE IF NOT EXISTS `purchase_invoice_lines` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `purchase_invoice_id` BIGINT UNSIGNED NOT NULL,
  `line_no` INT UNSIGNED NOT NULL,
  `item_id` BIGINT UNSIGNED NOT NULL,
  `qty` DECIMAL(18,4) NOT NULL,
  `unit_cost` DECIMAL(18,6) NOT NULL,
  `line_total` DECIMAL(18,4) NOT NULL,
  `purchase_order_line_id` BIGINT UNSIGNED NULL,
  `goods_receipt_line_id` BIGINT UNSIGNED NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pil_inv lineno` (`purchase_invoice_id`,`line_no`),
  KEY `idx_pil_tenant` (`tenant_id`),
  KEY `idx_pil_item` (`item_id`),
  KEY `idx_pil_pol` (`purchase_order_line_id`),
  KEY `idx_pil_grl` (`goods_receipt_line_id`),
  CONSTRAINT `fk_pil_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_pil_inv` FOREIGN KEY (`purchase_invoice_id`) REFERENCES `purchase_invoices` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_pil_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_pil_pol` FOREIGN KEY (`purchase_order_line_id`) REFERENCES `purchase_order_lines` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_pil_grl` FOREIGN KEY (`goods_receipt_line_id`) REFERENCES `goods_receipt_lines` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='AP invoice distribution lines';

CREATE TABLE IF NOT EXISTS `purchase_invoice_goods_receipts` (
  `purchase_invoice_id` BIGINT UNSIGNED NOT NULL,
  `goods_receipt_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`purchase_invoice_id`,`goods_receipt_id`),
  KEY `idx_pigr_grn` (`goods_receipt_id`),
  CONSTRAINT `fk_pigr_pi` FOREIGN KEY (`purchase_invoice_id`) REFERENCES `purchase_invoices` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_pigr_grn` FOREIGN KEY (`goods_receipt_id`) REFERENCES `goods_receipts` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='N:M which GRNs are settled by a supplier invoice';

-- ---------------------------------------------------------------------------
-- 7) Sales: SO → delivery lines → AR invoice lines
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `sales_orders` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `customer_id` BIGINT UNSIGNED NOT NULL,
  `doc_no` VARCHAR(64) NOT NULL,
  `status` ENUM('draft','confirmed','partially_fulfilled','fulfilled','cancelled') NOT NULL DEFAULT 'draft',
  `order_date` DATE NOT NULL,
  `currency_code` CHAR(3) NOT NULL DEFAULT 'USD',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_so_tenant_doc` (`tenant_id`,`doc_no`),
  KEY `idx_so_customer` (`customer_id`),
  CONSTRAINT `fk_so_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_so_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='B2B sales order header';

CREATE TABLE IF NOT EXISTS `sales_order_lines` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `sales_order_id` BIGINT UNSIGNED NOT NULL,
  `line_no` INT UNSIGNED NOT NULL,
  `item_id` BIGINT UNSIGNED NOT NULL,
  `qty_ordered` DECIMAL(18,4) NOT NULL,
  `unit_price` DECIMAL(18,6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_sol_so lineno` (`sales_order_id`,`line_no`),
  KEY `idx_sol_tenant` (`tenant_id`),
  KEY `idx_sol_item` (`item_id`),
  CONSTRAINT `fk_sol_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_sol_so` FOREIGN KEY (`sales_order_id`) REFERENCES `sales_orders` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_sol_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Sales order line';

CREATE TABLE IF NOT EXISTS `sales_deliveries` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `sales_order_id` BIGINT UNSIGNED NOT NULL,
  `ship_from_location_id` BIGINT UNSIGNED NOT NULL,
  `doc_no` VARCHAR(64) NOT NULL,
  `shipped_at` DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_sd_tenant_doc` (`tenant_id`,`doc_no`),
  KEY `idx_sd_so` (`sales_order_id`),
  KEY `idx_sd_from_loc` (`ship_from_location_id`),
  CONSTRAINT `fk_sd_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_sd_so` FOREIGN KEY (`sales_order_id`) REFERENCES `sales_orders` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_sd_from_loc` FOREIGN KEY (`ship_from_location_id`) REFERENCES `locations` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Delivery / pick document header';

CREATE TABLE IF NOT EXISTS `sales_delivery_lines` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `sales_delivery_id` BIGINT UNSIGNED NOT NULL,
  `sales_order_line_id` BIGINT UNSIGNED NOT NULL,
  `qty_shipped` DECIMAL(18,4) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_sdl_delivery` (`sales_delivery_id`),
  KEY `idx_sdl_sol` (`sales_order_line_id`),
  CONSTRAINT `fk_sdl_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_sdl_delivery` FOREIGN KEY (`sales_delivery_id`) REFERENCES `sales_deliveries` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_sdl_sol` FOREIGN KEY (`sales_order_line_id`) REFERENCES `sales_order_lines` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Partial fulfillment lines';

CREATE TABLE IF NOT EXISTS `sales_invoices` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `customer_id` BIGINT UNSIGNED NOT NULL,
  `sales_order_id` BIGINT UNSIGNED NULL COMMENT 'Optional link back to SO',
  `doc_no` VARCHAR(64) NOT NULL,
  `invoice_date` DATE NOT NULL,
  `currency_code` CHAR(3) NOT NULL,
  `status` ENUM('draft','posted','paid','void') NOT NULL DEFAULT 'draft',
  `total_amount` DECIMAL(18,4) NOT NULL DEFAULT 0.0000,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_si_tenant_doc` (`tenant_id`,`doc_no`),
  KEY `idx_si_customer` (`customer_id`),
  KEY `idx_si_so` (`sales_order_id`),
  CONSTRAINT `fk_si_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_si_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_si_so` FOREIGN KEY (`sales_order_id`) REFERENCES `sales_orders` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='AR sales invoice header';

CREATE TABLE IF NOT EXISTS `sales_invoice_lines` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `sales_invoice_id` BIGINT UNSIGNED NOT NULL,
  `line_no` INT UNSIGNED NOT NULL,
  `item_id` BIGINT UNSIGNED NOT NULL,
  `qty` DECIMAL(18,4) NOT NULL,
  `unit_price` DECIMAL(18,6) NOT NULL,
  `tax_code_id` BIGINT UNSIGNED NULL,
  `line_total` DECIMAL(18,4) NOT NULL,
  `sales_order_line_id` BIGINT UNSIGNED NULL,
  `sales_delivery_line_id` BIGINT UNSIGNED NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_sil_inv lineno` (`sales_invoice_id`,`line_no`),
  KEY `idx_sil_tenant` (`tenant_id`),
  KEY `idx_sil_item` (`item_id`),
  KEY `idx_sil_tax` (`tax_code_id`),
  KEY `idx_sil_sol` (`sales_order_line_id`),
  KEY `idx_sil_sdl` (`sales_delivery_line_id`),
  CONSTRAINT `fk_sil_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_sil_inv` FOREIGN KEY (`sales_invoice_id`) REFERENCES `sales_invoices` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_sil_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_sil_tax` FOREIGN KEY (`tax_code_id`) REFERENCES `tax_codes` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_sil_sol` FOREIGN KEY (`sales_order_line_id`) REFERENCES `sales_order_lines` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_sil_sdl` FOREIGN KEY (`sales_delivery_line_id`) REFERENCES `sales_delivery_lines` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='AR invoice lines with trace to SO / delivery';

-- ---------------------------------------------------------------------------
-- 8) POS tickets (retail) — optional walk-in customer
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `pos_tickets` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `store_location_id` BIGINT UNSIGNED NOT NULL,
  `register_id` BIGINT UNSIGNED NOT NULL,
  `shift_id` BIGINT UNSIGNED NOT NULL,
  `customer_id` BIGINT UNSIGNED NULL COMMENT 'Walk-in loyalty / charge account',
  `client_uuid` CHAR(36) NOT NULL COMMENT 'Idempotency key from POS device',
  `status` ENUM('held','finalized','voided') NOT NULL DEFAULT 'finalized',
  `subtotal` DECIMAL(18,4) NOT NULL DEFAULT 0.0000,
  `tax_total` DECIMAL(18,4) NOT NULL DEFAULT 0.0000,
  `discount_total` DECIMAL(18,4) NOT NULL DEFAULT 0.0000,
  `grand_total` DECIMAL(18,4) NOT NULL DEFAULT 0.0000,
  `finalized_at` DATETIME NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pos_ticket_client` (`tenant_id`,`client_uuid`),
  KEY `idx_pos_tickets_shift` (`shift_id`),
  KEY `idx_pos_tickets_customer` (`customer_id`),
  CONSTRAINT `fk_pt_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_pt_store` FOREIGN KEY (`store_location_id`) REFERENCES `locations` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_pt_reg` FOREIGN KEY (`register_id`) REFERENCES `pos_registers` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_pt_shift` FOREIGN KEY (`shift_id`) REFERENCES `pos_shifts` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_pt_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='POS sale / hold ticket header';

CREATE TABLE IF NOT EXISTS `pos_ticket_lines` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `pos_ticket_id` BIGINT UNSIGNED NOT NULL,
  `line_no` INT UNSIGNED NOT NULL,
  `item_id` BIGINT UNSIGNED NOT NULL,
  `qty` DECIMAL(18,4) NOT NULL,
  `unit_price_snapshot` DECIMAL(18,6) NOT NULL,
  `tax_code_id` BIGINT UNSIGNED NULL,
  `tax_rate_snapshot` DECIMAL(9,4) NOT NULL DEFAULT 0.0000 COMMENT 'Frozen rate at sale time',
  `line_total` DECIMAL(18,4) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_ptlines` (`pos_ticket_id`,`line_no`),
  KEY `idx_ptl_tenant` (`tenant_id`),
  KEY `idx_ptl_item` (`item_id`),
  KEY `idx_ptl_tax` (`tax_code_id`),
  CONSTRAINT `fk_ptl_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_ptl_ticket` FOREIGN KEY (`pos_ticket_id`) REFERENCES `pos_tickets` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_ptl_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_ptl_tax` FOREIGN KEY (`tax_code_id`) REFERENCES `tax_codes` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='POS line with price and tax snapshot';

CREATE TABLE IF NOT EXISTS `pos_payments` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `pos_ticket_id` BIGINT UNSIGNED NOT NULL,
  `method` ENUM('cash','card','wallet','gift_voucher','on_account','other') NOT NULL,
  `amount` DECIMAL(18,4) NOT NULL,
  `gateway_reference` VARCHAR(128) NULL,
  PRIMARY KEY (`id`),
  KEY `idx_pos_pay_ticket` (`pos_ticket_id`),
  KEY `idx_pos_pay_tenant` (`tenant_id`),
  CONSTRAINT `fk_pp_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_pp_ticket` FOREIGN KEY (`pos_ticket_id`) REFERENCES `pos_tickets` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Tender lines for a POS ticket';

-- ---------------------------------------------------------------------------
-- 9) Loyalty, promotions, gift vouchers
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `loyalty_programs` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `name` VARCHAR(160) NOT NULL,
  `earn_rate_points_per_currency` DECIMAL(18,6) NOT NULL DEFAULT 1.000000,
  PRIMARY KEY (`id`),
  KEY `idx_loyalty_tenant` (`tenant_id`),
  CONSTRAINT `fk_lp_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Loyalty program definition';

CREATE TABLE IF NOT EXISTS `loyalty_accounts` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `program_id` BIGINT UNSIGNED NOT NULL,
  `customer_id` BIGINT UNSIGNED NOT NULL,
  `points_balance` DECIMAL(18,4) NOT NULL DEFAULT 0.0000 COMMENT 'Derived cache; ledger is truth',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_loyalty_acct` (`tenant_id`,`program_id`,`customer_id`),
  KEY `idx_la_customer` (`customer_id`),
  CONSTRAINT `fk_la_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_la_prog` FOREIGN KEY (`program_id`) REFERENCES `loyalty_programs` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_la_cust` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Customer enrollment in a program';

CREATE TABLE IF NOT EXISTS `loyalty_ledger` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `loyalty_account_id` BIGINT UNSIGNED NOT NULL,
  `delta_points` DECIMAL(18,4) NOT NULL,
  `reason` VARCHAR(64) NOT NULL COMMENT 'earn,redeem,adjust,expire',
  `ref_doc_type` VARCHAR(64) NULL,
  `ref_doc_id` BIGINT UNSIGNED NULL,
  `occurred_at` DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_ll_acct_time` (`loyalty_account_id`,`occurred_at`),
  KEY `idx_ll_tenant` (`tenant_id`),
  CONSTRAINT `fk_ll_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_ll_acct` FOREIGN KEY (`loyalty_account_id`) REFERENCES `loyalty_accounts` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Point movements (append-only)';

CREATE TABLE IF NOT EXISTS `gift_vouchers` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `code` VARCHAR(64) NOT NULL,
  `face_value` DECIMAL(18,4) NOT NULL,
  `remaining_value` DECIMAL(18,4) NOT NULL,
  `customer_id` BIGINT UNSIGNED NULL COMMENT 'Purchaser or assignee',
  `status` ENUM('issued','partially_redeemed','redeemed','void') NOT NULL DEFAULT 'issued',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_gv_tenant_code` (`tenant_id`,`code`),
  KEY `idx_gv_customer` (`customer_id`),
  CONSTRAINT `fk_gv_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_gv_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Stored-value voucher (liability in GL)';

CREATE TABLE IF NOT EXISTS `promotions` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `name` VARCHAR(200) NOT NULL,
  `rule_json` JSON NOT NULL COMMENT 'Engine-specific predicate tree',
  `starts_at` DATETIME NOT NULL,
  `ends_at` DATETIME NOT NULL,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `idx_promo_tenant_time` (`tenant_id`,`starts_at`,`ends_at`),
  CONSTRAINT `fk_promo_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Promotion header';

-- ---------------------------------------------------------------------------
-- 10) HR — employees, attendance, leave, loans
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `employees` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `user_id` BIGINT UNSIGNED NULL COMMENT 'Optional link to login',
  `employee_no` VARCHAR(64) NOT NULL,
  `display_name` VARCHAR(200) NOT NULL,
  `hire_date` DATE NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_emp_tenant_no` (`tenant_id`,`employee_no`),
  KEY `idx_emp_user` (`user_id`),
  CONSTRAINT `fk_emp_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_emp_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='HR employee master';

CREATE TABLE IF NOT EXISTS `attendance_events` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `employee_id` BIGINT UNSIGNED NOT NULL,
  `location_id` BIGINT UNSIGNED NULL,
  `event_type` ENUM('in','out') NOT NULL,
  `occurred_at` DATETIME NOT NULL,
  `source` ENUM('device','manual','import') NOT NULL DEFAULT 'device',
  PRIMARY KEY (`id`),
  KEY `idx_att_tenant_emp_time` (`tenant_id`,`employee_id`,`occurred_at`),
  KEY `idx_att_loc` (`location_id`),
  CONSTRAINT `fk_att_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_att_emp` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_att_loc` FOREIGN KEY (`location_id`) REFERENCES `locations` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Clock in/out facts';

CREATE TABLE IF NOT EXISTS `leave_requests` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `employee_id` BIGINT UNSIGNED NOT NULL,
  `starts_on` DATE NOT NULL,
  `ends_on` DATE NOT NULL,
  `status` ENUM('draft','submitted','approved','rejected') NOT NULL DEFAULT 'draft',
  PRIMARY KEY (`id`),
  KEY `idx_leave_tenant_emp` (`tenant_id`,`employee_id`),
  CONSTRAINT `fk_leave_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_leave_emp` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Leave / vacation workflow';

CREATE TABLE IF NOT EXISTS `employee_loans` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `employee_id` BIGINT UNSIGNED NOT NULL,
  `principal` DECIMAL(18,4) NOT NULL,
  `balance` DECIMAL(18,4) NOT NULL,
  `status` ENUM('active','closed','written_off') NOT NULL DEFAULT 'active',
  PRIMARY KEY (`id`),
  KEY `idx_eloan_emp` (`employee_id`),
  KEY `idx_eloan_tenant` (`tenant_id`),
  CONSTRAINT `fk_eloan_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_eloan_emp` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Staff loan receivable (ties to GL in application)';

-- ---------------------------------------------------------------------------
-- 11) Finance — GL, bank skeleton
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `gl_accounts` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `code` VARCHAR(64) NOT NULL,
  `name` VARCHAR(200) NOT NULL,
  `type` ENUM('asset','liability','equity','income','expense') NOT NULL,
  `is_postable` TINYINT(1) NOT NULL DEFAULT 1,
  `parent_id` BIGINT UNSIGNED NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_gl_tenant_code` (`tenant_id`,`code`),
  KEY `idx_gl_parent` (`parent_id`),
  CONSTRAINT `fk_gl_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_gl_parent` FOREIGN KEY (`parent_id`) REFERENCES `gl_accounts` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Chart of accounts node';

CREATE TABLE IF NOT EXISTS `bank_accounts` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `gl_account_id` BIGINT UNSIGNED NOT NULL COMMENT 'Cash at bank control',
  `name` VARCHAR(160) NOT NULL,
  `iban_last4` CHAR(4) NULL,
  PRIMARY KEY (`id`),
  KEY `idx_bank_tenant` (`tenant_id`),
  KEY `idx_bank_gl` (`gl_account_id`),
  CONSTRAINT `fk_bank_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_bank_gl` FOREIGN KEY (`gl_account_id`) REFERENCES `gl_accounts` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Operational bank account';

CREATE TABLE IF NOT EXISTS `bank_statement_lines` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `bank_account_id` BIGINT UNSIGNED NOT NULL,
  `booked_at` DATE NOT NULL,
  `amount` DECIMAL(18,4) NOT NULL,
  `description` VARCHAR(512) NULL,
  `matched_journal_line_id` BIGINT UNSIGNED NULL COMMENT 'Set when reconciled',
  PRIMARY KEY (`id`),
  KEY `idx_bsl_bank_date` (`bank_account_id`,`booked_at`),
  KEY `idx_bsl_tenant` (`tenant_id`),
  CONSTRAINT `fk_bsl_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_bsl_bank` FOREIGN KEY (`bank_account_id`) REFERENCES `bank_accounts` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Imported bank lines for reconciliation';

CREATE TABLE IF NOT EXISTS `gl_journal_batches` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `source` VARCHAR(64) NOT NULL COMMENT 'POS,AP,AR,payroll,manual',
  `reference` VARCHAR(128) NULL,
  `posted_at` DATETIME NOT NULL,
  `created_by_user_id` BIGINT UNSIGNED NULL,
  PRIMARY KEY (`id`),
  KEY `idx_gjb_tenant_time` (`tenant_id`,`posted_at`),
  KEY `idx_gjb_user` (`created_by_user_id`),
  CONSTRAINT `fk_gjb_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_gjb_user` FOREIGN KEY (`created_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='GL posting batch (voucher header)';

CREATE TABLE IF NOT EXISTS `gl_journal_lines` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `batch_id` BIGINT UNSIGNED NOT NULL,
  `line_no` INT UNSIGNED NOT NULL,
  `account_id` BIGINT UNSIGNED NOT NULL,
  `debit` DECIMAL(18,4) NOT NULL DEFAULT 0.0000,
  `credit` DECIMAL(18,4) NOT NULL DEFAULT 0.0000,
  `memo` VARCHAR(255) NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_gjl_batch_line` (`batch_id`,`line_no`),
  KEY `idx_gjl_account` (`account_id`),
  KEY `idx_gjl_tenant` (`tenant_id`),
  CONSTRAINT `fk_gjl_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_gjl_batch` FOREIGN KEY (`batch_id`) REFERENCES `gl_journal_batches` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_gjl_account` FOREIGN KEY (`account_id`) REFERENCES `gl_accounts` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='GL journal line (double-entry leg)';

-- Deferred FK: bank_statement_lines.matched_journal_line_id → gl_journal_lines.id
ALTER TABLE `bank_statement_lines`
  ADD CONSTRAINT `fk_bsl_matched_gjl` FOREIGN KEY (`matched_journal_line_id`) REFERENCES `gl_journal_lines` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- ---------------------------------------------------------------------------
-- 12) Archiving / DMS (polymorphic link — no FK to business rows)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `documents` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT UNSIGNED NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `storage_key` VARCHAR(512) NOT NULL,
  `mime_type` VARCHAR(128) NOT NULL,
  `uploaded_by_user_id` BIGINT UNSIGNED NULL,
  `uploaded_at` DATETIME NOT NULL,
  `remind_at` DATE NULL,
  `linked_entity_type` VARCHAR(128) NULL COMMENT 'Polymorphic: table or domain code',
  `linked_entity_id` BIGINT UNSIGNED NULL COMMENT 'Polymorphic id — enforce in app layer',
  PRIMARY KEY (`id`),
  KEY `idx_docs_tenant` (`tenant_id`,`uploaded_at`),
  KEY `idx_docs_remind` (`tenant_id`,`remind_at`),
  KEY `idx_docs_user` (`uploaded_by_user_id`),
  CONSTRAINT `fk_docs_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_docs_user` FOREIGN KEY (`uploaded_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Document metadata; binary in object storage';

SET FOREIGN_KEY_CHECKS = 1;

-- =============================================================================
-- ERD usage notes
-- -----------------------------------------------------------------------------
-- 1) MySQL Workbench: Database → Reverse Engineer → select this schema → EER.
-- 2) dbdiagram.io: import DBML manually or use a SQL-to-DBML converter; FKs
--    above map 1:1 to relationship crows feet.
-- 3) Tenant safety: child.tenant_id should match parent.tenant_id — MySQL does
--    not enforce cross-row checks; use triggers or application validators.
-- 4) bank_statement_lines.fk_bsl_matched_gjl is added via ALTER so
--    gl_journal_lines exists first (circular dependency resolved).
-- =============================================================================
