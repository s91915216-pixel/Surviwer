<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('vessels', function (Blueprint $table): void {
            $table->string('id', 64)->primary();
            $table->string('name');
            $table->string('imo_number')->nullable()->unique();
            $table->string('callsign')->nullable();
            $table->decimal('length_m', 10, 3)->nullable();
            $table->decimal('breadth_m', 10, 3)->nullable();
            $table->decimal('max_draft_m', 10, 3)->nullable();
            $table->decimal('lbp_m', 10, 3)->nullable();
            $table->decimal('lbm_m', 10, 3)->nullable();
            $table->decimal('summer_draft_m', 10, 3)->nullable();
            $table->decimal('winter_draft_m', 10, 3)->nullable();
            $table->decimal('fwa_mm', 10, 3)->nullable();
            $table->decimal('lightship_mt', 12, 3)->nullable();
            $table->decimal('constant_mt', 12, 3)->nullable();
            $table->decimal('forward_mark_distance_m', 12, 6)->nullable();
            $table->decimal('mid_mark_distance_m', 12, 6)->nullable();
            $table->decimal('aft_mark_distance_m', 12, 6)->nullable();
            $table->string('owner')->nullable();
            $table->string('flag')->nullable();
            $table->string('official_number')->nullable();
            $table->string('source_name')->nullable();
            $table->string('source_version')->nullable();
            $table->timestamps();
        });

        Schema::create('hydrostatic_points', function (Blueprint $table): void {
            $table->string('id', 64)->primary();
            $table->string('vessel_id', 64);
            $table->decimal('draft_m', 10, 3);
            $table->decimal('volume_m3', 14, 3)->nullable();
            $table->decimal('displacement_mt', 14, 3);
            $table->decimal('tpc_mt_per_cm', 12, 3)->nullable();
            $table->decimal('lcb_m', 12, 3)->nullable();
            $table->decimal('lcf_m', 12, 3)->nullable();
            $table->decimal('mtc_mt_m', 12, 3)->nullable();
            $table->decimal('tkm_m', 12, 3)->nullable();
            $table->decimal('vcb_m', 12, 3)->nullable();
            $table->decimal('lkm_m', 12, 3)->nullable();
            $table->decimal('disp_mt', 14, 3)->nullable();
            $table->decimal('ext_m', 12, 3)->nullable();
            $table->string('source_version')->nullable();
            $table->timestamps();
            $table->unique(['vessel_id', 'draft_m']);
            $table->foreign('vessel_id')->references('id')->on('vessels')->cascadeOnDelete();
            $table->index(['vessel_id', 'draft_m']);
        });

        Schema::create('survey_records', function (Blueprint $table): void {
            $table->string('id', 64)->primary();
            $table->string('vessel_id', 64);
            $table->foreignId('created_by')->constrained('users')->cascadeOnDelete();
            $table->string('status')->default('draft')->index();
            $table->date('survey_date');
            $table->string('port')->nullable();
            $table->string('survey_type')->default('draft_survey');
            $table->decimal('bl_cargo_mt', 14, 3)->nullable();
            $table->decimal('shore_scale_cargo_mt', 14, 3)->nullable();
            $table->text('remarks')->nullable();
            $table->json('payload')->nullable();
            $table->json('calculation_results')->nullable();
            $table->string('calculation_version')->nullable();
            $table->timestamp('submitted_at')->nullable();
            $table->timestamp('reviewed_at')->nullable();
            $table->foreignId('reviewed_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
            $table->softDeletes();
            $table->foreign('vessel_id')->references('id')->on('vessels')->restrictOnDelete();
            $table->index(['created_by', 'status']);
            $table->index(['survey_date', 'vessel_id']);
        });

        Schema::create('draft_reading_observations', function (Blueprint $table): void {
            $table->string('id', 64)->primary();
            $table->string('survey_id', 64);
            $table->string('station', 8);
            $table->timestamp('captured_at');
            $table->string('image_path')->nullable();
            $table->string('image_sha256', 64)->nullable()->index();
            $table->text('raw_ocr_text')->nullable();
            $table->decimal('suggested_reading_m', 10, 3)->nullable();
            $table->decimal('confidence', 6, 3)->nullable();
            $table->string('model_version')->nullable();
            $table->string('source')->default('camera');
            $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
            $table->foreign('survey_id')->references('id')->on('survey_records')->cascadeOnDelete();
            $table->index(['survey_id', 'station']);
        });

        Schema::create('draft_reading_review_events', function (Blueprint $table): void {
            $table->string('id', 64)->primary();
            $table->string('observation_id', 64);
            $table->string('survey_id', 64);
            $table->string('station', 8);
            $table->string('action');
            $table->decimal('reviewed_reading_m', 10, 3)->nullable();
            $table->string('correction_reason')->nullable();
            $table->foreignId('reviewer_id')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('reviewed_at');
            $table->timestamps();
            $table->foreign('observation_id')->references('id')->on('draft_reading_observations')->cascadeOnDelete();
            $table->foreign('survey_id')->references('id')->on('survey_records')->cascadeOnDelete();
            $table->index(['survey_id', 'station', 'reviewed_at']);
        });

        Schema::create('draft_readings', function (Blueprint $table): void {
            $table->string('id', 64)->primary();
            $table->string('survey_id', 64);
            $table->string('station', 8);
            $table->decimal('reading_m', 10, 3);
            $table->timestamp('captured_at');
            $table->string('observation_id', 64)->nullable();
            $table->string('review_event_id', 64)->nullable();
            $table->decimal('confidence', 6, 3)->nullable();
            $table->boolean('is_manual_override')->default(false);
            $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
            $table->unique(['survey_id', 'station']);
            $table->foreign('survey_id')->references('id')->on('survey_records')->cascadeOnDelete();
            $table->foreign('observation_id')->references('id')->on('draft_reading_observations')->nullOnDelete();
            $table->foreign('review_event_id')->references('id')->on('draft_reading_review_events')->nullOnDelete();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('draft_readings');
        Schema::dropIfExists('draft_reading_review_events');
        Schema::dropIfExists('draft_reading_observations');
        Schema::dropIfExists('survey_records');
        Schema::dropIfExists('hydrostatic_points');
        Schema::dropIfExists('vessels');
    }
};
