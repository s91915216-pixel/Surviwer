<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void { Schema::table('draft_reading_observations', fn (Blueprint $table) => $table->json('extraction_metadata')->nullable()); }
    public function down(): void { Schema::table('draft_reading_observations', fn (Blueprint $table) => $table->dropColumn('extraction_metadata')); }
};
