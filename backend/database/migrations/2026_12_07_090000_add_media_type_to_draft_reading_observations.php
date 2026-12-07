<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasTable('draft_reading_observations')) {
            return;
        }

        Schema::table('draft_reading_observations', function (Blueprint $table): void {
            if (! Schema::hasColumn('draft_reading_observations', 'media_type')) {
                $table->string('media_type', 20)->nullable()->after('image_path');
            }
            if (! Schema::hasColumn('draft_reading_observations', 'video_path')) {
                $table->string('video_path')->nullable()->after('media_type');
            }
        });
    }

    public function down(): void
    {
        if (! Schema::hasTable('draft_reading_observations')) {
            return;
        }

        $columns = array_values(array_filter(
            ['media_type', 'video_path'],
            static fn (string $column): bool => Schema::hasColumn('draft_reading_observations', $column),
        ));

        if ($columns !== []) {
            Schema::table('draft_reading_observations', function (Blueprint $table) use ($columns): void {
                $table->dropColumn($columns);
            });
        }
    }
};
