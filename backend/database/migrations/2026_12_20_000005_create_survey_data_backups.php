<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void { Schema::create('survey_data_backups', function (Blueprint $table): void {
        $table->uuid('id')->primary();
        $table->string('dataset_sha256', 64);
        $table->json('counts');
        $table->json('media_manifest');
        $table->string('status')->default('exported');
        $table->unsignedBigInteger('actor_id')->nullable();
        $table->timestamps();
    }); }
    public function down(): void { Schema::dropIfExists('survey_data_backups'); }
};
