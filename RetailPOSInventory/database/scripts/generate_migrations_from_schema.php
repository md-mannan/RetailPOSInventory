<?php

/**
 * One-off generator: docs/database/schema.sql -> database/migrations/*.php
 * Run: php database/scripts/generate_migrations_from_schema.php
 */

$root = dirname(__DIR__, 2);
$schemaFile = dirname($root).'/docs/database/schema.sql';
$migrationsDir = $root.'/database/migrations';

if (! is_file($schemaFile)) {
    fwrite(STDERR, "Schema not found: {$schemaFile}\n");
    exit(1);
}

$sql = file_get_contents($schemaFile);

/** @var list<array{name: string, body: string}> */
$tables = [];
if (preg_match_all('/CREATE TABLE (\w+) \((.*?)\) ENGINE=InnoDB/s', $sql, $matches, PREG_SET_ORDER)) {
    foreach ($matches as $m) {
        $tables[] = ['name' => $m[1], 'body' => $m[2]];
    }
}

/** @var list<array{table: string, column: string, ref: string, onDelete: string}> */
$alterFks = [];
if (preg_match_all(
    '/ALTER TABLE (\w+) ADD FOREIGN KEY \((\w+)\) REFERENCES (\w+)\(id\)( ON DELETE (SET NULL|CASCADE|RESTRICT))?/i',
    $sql,
    $alters,
    PREG_SET_ORDER
)) {
    foreach ($alters as $a) {
        $alterFks[] = [
            'table' => $a[1],
            'column' => $a[2],
            'ref' => $a[3],
            'onDelete' => isset($a[5]) ? strtolower($a[5]) : 'restrict',
        ];
    }
}

$order = [
    'companies', 'currencies', 'warehouses', 'settings', 'languages', 'language_translations',
    'roles', 'permissions', 'users', 'role_user', 'permission_role',
    'brands', 'categories', 'units', 'payment_methods', 'taxes', 'products',
    'product_variants', 'combo_product_items',
    'stock_levels', 'product_serials', 'stock_movements', 'stock_adjustments', 'stock_adjustment_items',
    'stock_transfers', 'stock_transfer_items', 'stock_counts', 'stock_count_items',
    'customers', 'suppliers', 'quotations', 'quotation_items', 'pos_registers', 'sales',
    'sale_items', 'sale_payments', 'purchases', 'purchase_items', 'purchase_payments',
    'sale_returns', 'sale_return_items', 'purchase_returns', 'recurring_invoices',
    'chart_of_accounts', 'journal_entries', 'journal_entry_lines', 'expenses', 'deposits', 'fund_transfers',
    'departments', 'designations', 'office_shifts', 'employees', 'attendances', 'leave_types',
    'leave_requests', 'holidays', 'payrolls', 'payroll_items', 'projects', 'tasks',
    'email_templates', 'sms_templates', 'notification_logs', 'activity_logs', 'error_logs', 'ai_analytics_reports',
];

$byName = [];
foreach ($tables as $t) {
    $byName[$t['name']] = $t['body'];
}

$sequence = 100001;
$created = [];
$deferredAlters = $alterFks;

$alterByTable = [];
foreach ($alterFks as $fk) {
    $alterByTable[$fk['table']][] = $fk;
}

function snake(string $name): string
{
    return $name;
}

function parseColumnLine(string $line): ?array
{
    $line = trim($line);
    if ($line === '' || str_starts_with($line, 'PRIMARY KEY') || str_starts_with($line, 'UNIQUE KEY')
        || str_starts_with($line, 'INDEX ') || str_starts_with($line, 'KEY ') || str_starts_with($line, 'FOREIGN KEY')) {
        return null;
    }

    if (! preg_match('/^`?(\w+)`?\s+(.+)$/s', $line, $m)) {
        return null;
    }

    return ['name' => $m[1], 'def' => trim($m[2])];
}

function splitColumns(string $body): array
{
    $lines = [];
    $current = '';
    $depth = 0;
    $len = strlen($body);
    for ($i = 0; $i < $len; $i++) {
        $ch = $body[$i];
        if ($ch === '(') {
            $depth++;
        } elseif ($ch === ')') {
            $depth--;
        } elseif ($ch === ',' && $depth === 0) {
            $lines[] = trim($current);
            $current = '';
            continue;
        }
        $current .= $ch;
    }
    if (trim($current) !== '') {
        $lines[] = trim($current);
    }

    return $lines;
}

function parseForeignKeys(string $body): array
{
    $fks = [];
    foreach (splitColumns($body) as $line) {
        if (! preg_match(
            '/FOREIGN KEY \((\w+)\) REFERENCES (\w+)\(id\)( ON DELETE (SET NULL|CASCADE|RESTRICT))?/i',
            $line,
            $m
        )) {
            continue;
        }
        $fks[] = [
            'column' => $m[1],
            'ref' => $m[2],
            'onDelete' => isset($m[4]) ? strtolower($m[4]) : 'restrict',
        ];
    }

    return $fks;
}

function parseIndexes(string $body): array
{
    $indexes = [];
    foreach (splitColumns($body) as $line) {
        if (preg_match('/INDEX (\w+) \((.+)\)/i', $line, $m)) {
            $indexes[] = ['name' => $m[1], 'columns' => array_map('trim', explode(',', $m[2]))];
        } elseif (preg_match('/UNIQUE KEY (\w+) \((.+)\)/i', $line, $m)) {
            $cols = array_map(static fn ($c) => trim($c, " `"), explode(',', $m[2]));
            $indexes[] = ['unique' => $m[1], 'columns' => $cols];
        }
    }

    return $indexes;
}

function colRef(string $name): string
{
    return "'{$name}'";
}

function columnToPhp(string $name, string $def, string $table): ?string
{
    if (in_array($name, ['created_at', 'updated_at', 'deleted_at'], true)) {
        return null;
    }

    $nullable = str_contains($def, 'NULL') && ! str_contains($def, 'NOT NULL');
    $col = colRef($name);

    if (preg_match('/^BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY/i', $def)) {
        return null;
    }
    if (preg_match('/^BIGINT UNSIGNED\b/i', $def)) {
        $line = "\$table->unsignedBigInteger({$col})";
        if ($nullable) {
            $line .= '->nullable()';
        }

        return $line.';';
    }
    if (preg_match("/^ENUM\('(.+)'\)/i", $def, $em)) {
        $vals = array_map(static fn ($v) => str_replace("''", "'", trim($v, " '")), explode("','", $em[1]));
        $line = "\$table->enum({$col}, ".var_export($vals, true).')';
        if (preg_match("/DEFAULT\s+'([^']+)'/i", $def, $d)) {
            $line .= "->default('{$d[1]}')";
        }

        return $line.($nullable ? '->nullable()' : '').';';
    }
    if (preg_match('/^VARCHAR\((\d+)\)/i', $def, $m)) {
        return "\$table->string({$col}, {$m[1]})".($nullable ? '->nullable()' : '').';';
    }
    if (preg_match('/^CHAR\((\d+)\)/i', $def, $m)) {
        return "\$table->char({$col}, {$m[1]})".($nullable ? '->nullable()' : '').';';
    }
    if (str_starts_with(strtoupper($def), 'TEXT NOT NULL') || str_starts_with(strtoupper($def), 'TEXT NULL') || strtoupper($def) === 'TEXT') {
        return "\$table->text({$col})".($nullable ? '->nullable()' : '').';';
    }
    if (str_starts_with(strtoupper($def), 'LONGTEXT')) {
        return "\$table->longText({$col})".($nullable ? '->nullable()' : '').';';
    }
    if (preg_match('/^DECIMAL\((\d+),(\d+)\)/i', $def, $m)) {
        return "\$table->decimal({$col}, {$m[1]}, {$m[2]})".(str_contains($def, 'DEFAULT') ? '' : '').(preg_match('/DEFAULT\s+([0-9.]+)/i', $def, $d) ? "->default({$d[1]})" : '').($nullable ? '->nullable()' : '').';';
    }
    if (preg_match('/^TINYINT\(1\)/i', $def)) {
        $default = preg_match('/DEFAULT\s+(\d)/', $def, $d) ? "->default({$d[1]})" : '';

        return "\$table->boolean({$col}){$default}".($nullable ? '->nullable()' : '').';';
    }
    if (preg_match('/^INT UNSIGNED/i', $def)) {
        $default = preg_match('/DEFAULT\s+(\d+)/', $def, $d) ? "->default({$d[1]})" : '';

        return "\$table->unsignedInteger({$col}){$default}".($nullable ? '->nullable()' : '').';';
    }
    if (str_starts_with(strtoupper($def), 'JSON')) {
        return "\$table->json({$col})".($nullable ? '->nullable()' : '').';';
    }
    if (str_starts_with(strtoupper($def), 'DATETIME')) {
        return "\$table->dateTime({$col})".($nullable ? '->nullable()' : '').';';
    }
    if (str_starts_with(strtoupper($def), 'TIMESTAMP')) {
        if (str_contains($def, 'DEFAULT CURRENT_TIMESTAMP') && str_contains($def, 'NOT NULL')) {
            return "\$table->timestamp({$col})->useCurrent();";
        }

        return "\$table->timestamp({$col})".($nullable ? '->nullable()' : '').';';
    }
    if (preg_match('/^DATE\b/i', $def)) {
        return "\$table->date({$col})".($nullable ? '->nullable()' : '').';';
    }
    if (preg_match('/^TIME\b/i', $def)) {
        return "\$table->time({$col})".($nullable ? '->nullable()' : '').';';
    }

    fwrite(STDERR, "Unhandled column {$table}.{$name}: {$def}\n");

    return null;
}

function fkMethod(string $onDelete): string
{
    return match ($onDelete) {
        'cascade' => 'cascadeOnDelete',
        'set null' => 'nullOnDelete',
        default => 'restrictOnDelete',
    };
}

function writeCreateMigration(string $dir, int &$seq, string $tableName, string $content): void
{
    $file = sprintf('%s/2026_05_19_%06d_create_%s_table.php', $dir, $seq++, $tableName);
    file_put_contents($file, $content);
    echo "Wrote {$file}\n";
}

function writeAlterMigration(string $dir, int &$seq, string $table, string $column, string $ref, string $content): void
{
    $file = sprintf('%s/2026_05_19_%06d_add_%s_foreign_key_to_%s_table.php', $dir, $seq++, $column, $table);
    file_put_contents($file, $content);
    echo "Wrote {$file}\n";
}

// Remove .gitkeep only; delete old migrations if re-run
foreach (glob($migrationsDir.'/*.php') ?: [] as $old) {
    unlink($old);
}

// companies.default_currency_id FK after currencies
$deferredInline = [
    'companies' => [['column' => 'default_currency_id', 'ref' => 'currencies', 'onDelete' => 'set null']],
];

$alterColsToSkipInCreate = [];
foreach ($alterFks as $fk) {
    $alterColsToSkipInCreate[$fk['table']][$fk['column']] = true;
}

foreach ($order as $tableName) {
    if (! isset($byName[$tableName])) {
        fwrite(STDERR, "Missing table in schema: {$tableName}\n");
        exit(1);
    }

    $body = $byName[$tableName];
    $lines = splitColumns($body);
    $fks = parseForeignKeys($body);
    $fkColumnNames = array_column($fks, 'column');
    $indexes = parseIndexes($body);
    $hasId = preg_match('/BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY/i', $body);
    $isPivot = ! $hasId && preg_match('/PRIMARY KEY \(/i', $body);

    $colsPhp = [];
    if ($hasId) {
        $colsPhp[] = '$table->id();';
    }

    foreach ($lines as $line) {
        $col = parseColumnLine($line);
        if (! $col) {
            continue;
        }
        if (in_array($col['name'], $fkColumnNames, true) && ! isset($alterColsToSkipInCreate[$tableName][$col['name']])) {
            continue;
        }
        $php = columnToPhp($col['name'], $col['def'], $tableName);
        if ($php) {
            $colsPhp[] = $php;
        }
    }

    if ($hasId && ! $isPivot) {
        if (preg_match('/\bcreated_at\b/i', $body) && preg_match('/\bupdated_at\b/i', $body)) {
            $colsPhp[] = '$table->timestamps();';
        }
        if (preg_match('/deleted_at\s+TIMESTAMP NULL/i', $body)) {
            $colsPhp[] = '$table->softDeletes();';
        }
    }

    $fkPhp = [];
    foreach ($fks as $fk) {
        if (isset($alterColsToSkipInCreate[$tableName][$fk['column']])) {
            continue;
        }
        $method = fkMethod($fk['onDelete']);
        $nullableFk = $fk['onDelete'] === 'set null';
        $fkPhp[] = "\$table->foreignId('{$fk['column']}')".($nullableFk ? '->nullable()' : '')."->constrained('{$fk['ref']}')->{$method}();";
    }

    $idxPhp = [];
    foreach ($indexes as $idx) {
        if (isset($idx['unique'])) {
            $cols = var_export($idx['columns'], true);
            $idxPhp[] = "\$table->unique({$cols}, '{$idx['unique']}');";
        } else {
            $cols = var_export($idx['columns'], true);
            $idxPhp[] = "\$table->index({$cols}, '{$idx['name']}');";
        }
    }

    if ($isPivot) {
        preg_match('/PRIMARY KEY \((.+)\)/i', $body, $pk);
        $pkCols = array_map('trim', explode(',', $pk[1]));
        $idxPhp[] = '$table->primary('.var_export($pkCols, true).');';
    }

    $class = str_replace('_', '', ucwords($tableName, '_'));

    $inner = implode("\n            ", array_merge($colsPhp, $fkPhp, $idxPhp));

    $migration = <<<PHP
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('{$tableName}', function (Blueprint \$table) {
            {$inner}
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('{$tableName}');
    }
};

PHP;

    writeCreateMigration($migrationsDir, $sequence, $tableName, $migration);
    $created[] = $tableName;
}

// Deferred ALTER TABLE foreign keys
foreach ($alterFks as $fk) {
    $method = fkMethod($fk['onDelete']);

    $migration = <<<PHP
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('{$fk['table']}', function (Blueprint \$table) {
            \$table->foreign('{$fk['column']}')->references('id')->on('{$fk['ref']}')->{$method}();
        });
    }

    public function down(): void
    {
        Schema::table('{$fk['table']}', function (Blueprint \$table) {
            \$table->dropForeign(['{$fk['column']}']);
        });
    }
};

PHP;

    writeAlterMigration($migrationsDir, $sequence, $fk['table'], $fk['column'], $fk['ref'], $migration);
}

// companies.default_currency_id (no ALTER in schema but logical FK)
$migration = <<<'PHP'
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('companies', function (Blueprint $table) {
            $table->foreign('default_currency_id')->references('id')->on('currencies')->nullOnDelete();
        });
    }

    public function down(): void
    {
        Schema::table('companies', function (Blueprint $table) {
            $table->dropForeign(['default_currency_id']);
        });
    }
};

PHP;
writeAlterMigration($migrationsDir, $sequence, 'companies', 'default_currency_id', 'currencies', $migration);

// Laravel framework tables (sessions/cache for Breeze)
$framework = [
    'cache' => '$table->string(\'key\')->primary();
            $table->mediumText(\'value\');
            $table->integer(\'expiration\');',
    'cache_locks' => '$table->string(\'key\')->primary();
            $table->string(\'owner\');
            $table->integer(\'expiration\');',
    'jobs' => '$table->id();
            $table->string(\'queue\')->index();
            $table->longText(\'payload\');
            $table->unsignedTinyInteger(\'attempts\');
            $table->unsignedInteger(\'reserved_at\')->nullable();
            $table->unsignedInteger(\'available_at\');
            $table->unsignedInteger(\'created_at\');',
    'job_batches' => '$table->string(\'id\')->primary();
            $table->string(\'name\');
            $table->integer(\'total_jobs\');
            $table->integer(\'pending_jobs\');
            $table->integer(\'failed_jobs\');
            $table->longText(\'failed_job_ids\');
            $table->mediumText(\'options\')->nullable();
            $table->integer(\'cancelled_at\')->nullable();
            $table->integer(\'created_at\');
            $table->integer(\'finished_at\')->nullable();',
    'failed_jobs' => '$table->id();
            $table->string(\'uuid\')->unique();
            $table->text(\'connection\');
            $table->text(\'queue\');
            $table->longText(\'payload\');
            $table->longText(\'exception\');
            $table->timestamp(\'failed_at\')->useCurrent();',
    'password_reset_tokens' => '$table->string(\'email\')->primary();
            $table->string(\'token\');
            $table->timestamp(\'created_at\')->nullable();',
    'sessions' => '$table->string(\'id\')->primary();
            $table->foreignId(\'user_id\')->nullable()->index();
            $table->string(\'ip_address\', 45)->nullable();
            $table->text(\'user_agent\')->nullable();
            $table->longText(\'payload\');
            $table->integer(\'last_activity\')->index();',
];

$fwSeq = 1;
foreach ($framework as $fwTable => $inner) {
    $migration = <<<PHP
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('{$fwTable}', function (Blueprint \$table) {
            {$inner}
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('{$fwTable}');
    }
};

PHP;
    $file = sprintf('%s/2026_05_19_%06d_create_%s_table.php', $migrationsDir, $fwSeq++, $fwTable);
    file_put_contents($file, $migration);
    echo "Wrote {$file}\n";
}

echo 'Done. '.count($created).' schema tables + '.count($alterFks).' alter FKs + framework tables.'."\n";
