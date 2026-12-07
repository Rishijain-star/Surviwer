<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('vessels', function (Blueprint $table): void {
            $table->decimal('lightship_kg', 12, 3)->nullable()->after('lightship_mt');
        });

        Schema::table('users', function (Blueprint $table): void {
            $table->string('base_port', 190)->nullable()->after('photo_url');
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table): void {
            $table->dropColumn('base_port');
        });

        Schema::table('vessels', function (Blueprint $table): void {
            $table->dropColumn('lightship_kg');
        });
    }
};
