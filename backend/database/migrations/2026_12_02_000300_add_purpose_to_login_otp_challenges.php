<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('login_otp_challenges', function (Blueprint $table): void {
            $table->string('purpose', 32)->default('login')->after('identifier');
            $table->index(['purpose', 'expires_at']);
        });
    }

    public function down(): void
    {
        Schema::table('login_otp_challenges', function (Blueprint $table): void {
            $table->dropIndex(['purpose', 'expires_at']);
            $table->dropColumn('purpose');
        });
    }
};
