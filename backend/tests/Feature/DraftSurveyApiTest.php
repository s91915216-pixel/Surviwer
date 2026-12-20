<?php

namespace Tests\Feature;

use App\Models\DraftReadingObservation;
use App\Models\HydrostaticPoint;
use App\Models\SurveyRecord;
use App\Models\User;
use App\Models\Vessel;
use App\Notifications\LoginOtpNotification;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Notification;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Tests\TestCase;

class DraftSurveyApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_api_guard_returns_unauthorized_json_without_a_browser_redirect(): void
    {
        $this->get('/api/v1/admin/summary')
            ->assertUnauthorized();
    }

    public function test_inactive_user_tokens_cannot_use_authenticated_api(): void
    {
        $user = User::factory()->create(['is_active' => false]);
        $token = $user->createToken('inactive')->plainTextToken;

        $this->withToken($token)->getJson('/api/v1/auth/me')
            ->assertForbidden()
            ->assertJsonPath('message', 'Your account is inactive.');
    }

    public function test_admin_login_issues_an_admin_scoped_token(): void
    {
        $admin = User::factory()->create([
            'username' => 'captain.admin',
            'email' => 'admin@example.test',
            'password' => 'secret-password',
            'role' => 'admin',
        ]);

        $response = $this->postJson('/api/v1/admin/login', [
            'identifier' => 'admin@example.test',
            'password' => 'secret-password',
            'device_name' => 'test-browser',
        ]);

        $response->assertOk()
            ->assertJsonPath('user.id', $admin->id)
            ->assertJsonPath('user.role', 'admin');
        $this->assertDatabaseCount('personal_access_tokens', 1);
    }

    public function test_mobile_number_can_be_used_as_login_identifier(): void
    {
        User::factory()->create([
            'phone' => '+919876543210',
            'password' => 'secret-password',
        ]);

        $this->postJson('/api/v1/auth/login', [
            'identifier' => '+919876543210',
            'password' => 'secret-password',
        ])->assertOk()->assertJsonPath('token_type', 'Bearer');
    }

    public function test_mobile_user_can_register_and_is_issued_a_user_token(): void
    {
        $response = $this->postJson('/api/v1/auth/register', [
            'name' => 'Deck User',
            'email' => 'deck-user@example.test',
            'password' => 'strong-password',
            'device_name' => 'test-mobile',
        ]);

        $response->assertCreated()
            ->assertJsonPath('user.role', 'user')
            ->assertJsonPath('token_type', 'Bearer');
        $this->assertDatabaseHas('users', [
            'email' => 'deck-user@example.test',
            'role' => 'user',
            'is_active' => 1,
        ]);
    }

    public function test_otp_login_is_single_use_and_expires_by_challenge_rules(): void
    {
        Notification::fake();
        $user = User::factory()->create(['email' => 'otp@example.test']);

        $requested = $this->postJson('/api/v1/auth/request-otp', [
            'identifier' => 'otp@example.test',
        ]);
        $requested->assertStatus(202)->assertJsonStructure(['challenge_id', 'expires_in', 'test_code']);
        Notification::assertSentOnDemand(LoginOtpNotification::class);

        $verified = $this->postJson('/api/v1/auth/verify-otp', [
            'challenge_id' => $requested->json('challenge_id'),
            'code' => $requested->json('test_code'),
            'device_name' => 'otp-test',
        ]);
        $verified->assertOk()->assertJsonPath('user.id', $user->id);

        $this->postJson('/api/v1/auth/verify-otp', [
            'challenge_id' => $requested->json('challenge_id'),
            'code' => $requested->json('test_code'),
        ])->assertStatus(422);
    }

    public function test_password_can_be_reset_with_a_password_reset_otp(): void
    {
        Notification::fake();
        $user = User::factory()->create(['email' => 'reset@example.test', 'password' => 'old-password']);
        $requested = $this->postJson('/api/v1/auth/request-otp', [
            'identifier' => $user->email,
            'purpose' => 'password_reset',
        ]);

        $this->postJson('/api/v1/auth/reset-password', [
            'challenge_id' => $requested->json('challenge_id'),
            'code' => $requested->json('test_code'),
            'new_password' => 'new-reset-password',
        ])->assertOk()->assertJsonPath('reset', true);
        $this->assertTrue(password_verify('new-reset-password', $user->fresh()->password));
    }

    public function test_surveyor_cannot_use_admin_login_or_review_readings(): void
    {
        $surveyor = User::factory()->create([
            'email' => 'surveyor@example.test',
            'password' => 'secret-password',
            'role' => 'surveyor',
        ]);
        $vessel = $this->createVesselWithTable();
        $survey = SurveyRecord::create([
            'id' => 'survey-1',
            'vessel_id' => $vessel->id,
            'created_by' => $surveyor->id,
            'survey_date' => '2026-11-30',
        ]);
        $observation = DraftReadingObservation::create([
            'id' => 'observation-1',
            'survey_id' => $survey->id,
            'station' => 'FP',
            'captured_at' => now(),
            'suggested_reading_m' => 9.4,
            'confidence' => 96,
        ]);

        $this->postJson('/api/v1/admin/login', [
            'identifier' => 'surveyor@example.test',
            'password' => 'secret-password',
        ])->assertStatus(422);

        $token = $surveyor->createToken('test')->plainTextToken;
        $this->withToken($token)->postJson(
            "/api/v1/draft-reading-observations/{$observation->id}/review",
            ['station' => 'FP', 'action' => 'accepted', 'reviewed_reading_m' => 9.4],
        )->assertForbidden();
    }

    public function test_admin_review_materializes_a_reading_without_mutating_observation(): void
    {
        $admin = User::factory()->create([
            'email' => 'admin@example.test',
            'password' => 'secret-password',
            'role' => 'admin',
        ]);
        $surveyor = User::factory()->create(['email' => 'surveyor@example.test']);
        $vessel = $this->createVesselWithTable();
        $survey = SurveyRecord::create([
            'id' => 'survey-review',
            'vessel_id' => $vessel->id,
            'created_by' => $surveyor->id,
            'survey_date' => '2026-11-30',
        ]);
        $observation = DraftReadingObservation::create([
            'id' => 'observation-review',
            'survey_id' => $survey->id,
            'station' => 'FP',
            'captured_at' => now(),
            'raw_ocr_text' => '9.40',
            'suggested_reading_m' => 9.4,
            'confidence' => 96,
            'model_version' => 'test-model',
        ]);
        $token = $admin->createToken('test-admin', ['admin'])->plainTextToken;

        $response = $this->withToken($token)->postJson(
            "/api/v1/draft-reading-observations/{$observation->id}/review",
            [
                'id' => 'review-1',
                'station' => 'FP',
                'action' => 'corrected',
                'reviewed_reading_m' => 9.42,
                'correction_reason' => 'Waterline mark manually confirmed.',
            ],
        );

        $response->assertCreated();
        $this->assertDatabaseHas('draft_reading_observations', [
            'id' => $observation->id,
            'suggested_reading_m' => 9.4,
        ]);
        $this->assertDatabaseHas('draft_readings', [
            'survey_id' => $survey->id,
            'station' => 'FP',
            'reading_m' => 9.42,
            'is_manual_override' => 1,
        ]);
    }

    public function test_surveyor_can_sync_immutable_observation_and_review_once(): void
    {
        $surveyor = User::factory()->create();
        $vessel = $this->createVesselWithTable();
        $survey = SurveyRecord::create([
            'id' => 'survey-sync-review',
            'vessel_id' => $vessel->id,
            'created_by' => $surveyor->id,
            'survey_date' => '2026-11-30',
        ]);
        $token = $surveyor->createToken('mobile')->plainTextToken;

        $this->withToken($token)->postJson('/api/v1/sync/draft-reading-observations', [
            'id' => 'observation-sync',
            'survey_id' => $survey->id,
            'station' => 'FP',
            'captured_at' => now()->toIso8601String(),
            'suggested_reading_m' => 8.25,
            'confidence' => 93,
            'source' => 'camera',
        ])->assertCreated();

        $review = $this->withToken($token)->postJson('/api/v1/sync/draft-reading-reviews', [
            'id' => 'review-sync',
            'observation_id' => 'observation-sync',
            'survey_id' => $survey->id,
            'station' => 'FP',
            'action' => 'accepted',
            'reviewed_reading_m' => 8.25,
            'reviewed_at' => now()->toIso8601String(),
        ]);

        $review->assertCreated();
        $this->assertDatabaseHas('draft_readings', ['survey_id' => $survey->id, 'station' => 'FP', 'reading_m' => 8.25]);
        $this->withToken($token)->postJson('/api/v1/sync/draft-reading-reviews', [
            'id' => 'review-sync',
            'observation_id' => 'observation-sync',
            'survey_id' => $survey->id,
            'station' => 'FP',
            'action' => 'accepted',
            'reviewed_reading_m' => 8.25,
            'reviewed_at' => now()->toIso8601String(),
        ])->assertCreated();
        $this->assertDatabaseCount('draft_reading_review_events', 1);
    }

    public function test_calculation_uses_vessel_hydrostatics_and_persists_versioned_results(): void
    {
        $surveyor = User::factory()->create();
        $vessel = $this->createVesselWithTable();
        $survey = SurveyRecord::create([
            'id' => 'survey-calc',
            'vessel_id' => $vessel->id,
            'created_by' => $surveyor->id,
            'survey_date' => '2026-11-30',
        ]);
        $token = $surveyor->createToken('test')->plainTextToken;

        $response = $this->withToken($token)->postJson(
            "/api/v1/surveys/{$survey->id}/calculate",
            [
                'readings' => [
                    'FP' => 9.40,
                    'FS' => 9.42,
                    'MP' => 9.48,
                    'MS' => 9.50,
                    'AP' => 9.55,
                    'AS' => 9.58,
                ],
                'density' => 1.0185,
                'deductables' => [100, 50, 25],
            ],
        );

        $response->assertOk()
            ->assertJsonPath('results.calculation_version', 'federal-dart-v2')
            ->assertJsonPath('results.mean_forward_m', 9.41)
            ->assertJsonPath('results.quarter_mean_draft_m', 9.497)
            ->assertJsonPath('results.hog_sag', '0.4 cm Sag')
            ->assertJsonPath('results.density_correction_mt', -447.261)
            ->assertJsonPath('results.final_displacement_mt', 70082.393)
            ->assertJsonPath('results.net_displacement_mt', 69907.393);
        $this->assertNotNull($survey->fresh()->calculation_results);
    }

    public function test_admin_can_crud_users_vessels_hydrostatics_and_surveys(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        $token = $admin->createToken('admin-web', ['admin'])->plainTextToken;

        $createUser = $this->withToken($token)->postJson('/api/v1/admin/users', [
            'name' => 'Capt. Vikram',
            'username' => 'vikram',
            'email' => 'vikram@example.com',
            'password' => 'secret123',
            'role' => 'surveyor',
        ]);
        $createUser->assertCreated();
        $userId = $createUser->json('user.id');

        $this->withToken($token)->putJson("/api/v1/admin/users/{$userId}", [
            'is_active' => false,
        ])->assertOk()->assertJsonPath('user.is_active', false);

        $createVessel = $this->withToken($token)->postJson('/api/v1/vessels', [
            'name' => 'MV Arabian Sea',
            'imo_number' => '9911223',
            'lbp_m' => 210,
            'lbm_m' => 200,
        ]);
        $createVessel->assertCreated();
        $vesselId = $createVessel->json('vessel.id');

        $this->withToken($token)->postJson("/api/v1/vessels/{$vesselId}/hydrostatics", [
            'points' => [
                ['draft_m' => 5.0, 'displacement_mt' => 15000, 'tpc_mt_per_cm' => 30, 'lcf_m' => 1.0, 'mtc_mt_m' => 220],
                ['draft_m' => 10.0, 'displacement_mt' => 35000, 'tpc_mt_per_cm' => 40, 'lcf_m' => 1.5, 'mtc_mt_m' => 320],
            ],
        ])->assertOk()->assertJsonPath('vessel.hydrostatic_points_count', 2);

        $this->withToken($token)->postJson("/api/v1/vessels/{$vesselId}/hydrostatics", [
            'points' => [
                ['draft_m' => 5.0, 'displacement_mt' => 15000, 'tpc_mt_per_cm' => 30, 'lcf_m' => 1.0, 'mtc_mt_m' => 220],
                ['draft_m' => 5.0, 'displacement_mt' => 15100, 'tpc_mt_per_cm' => 30, 'lcf_m' => 1.0, 'mtc_mt_m' => 220],
            ],
        ])->assertUnprocessable()->assertJsonValidationErrors(['points']);

        $this->withToken($token)->deleteJson("/api/v1/vessels/{$vesselId}")->assertOk();
        $this->withToken($token)->deleteJson("/api/v1/admin/users/{$userId}")->assertOk();
    }

    public function test_admin_hydrostatic_upload_preserves_extended_table_columns(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        $vessel = $this->createVesselWithTable();
        $token = $admin->createToken('admin-web', ['admin'])->plainTextToken;

        $this->withToken($token)->postJson("/api/v1/vessels/{$vessel->id}/hydrostatics", [
            'points' => [
                [
                    'draft_m' => 1.5,
                    'volume_m3' => 5231.67,
                    'displacement_mt' => 5362.47,
                    'tpc_mt_per_cm' => 38.08,
                    'lcb_m' => -3.68,
                    'lcf_m' => -3.53,
                    'mtc_mt_m' => 417.15,
                    'tkm_m' => 30.55,
                    'vcb_m' => 0.76,
                    'lkm_m' => 1544.8,
                    'disp_mt' => 5276.22,
                    'ext_m' => 1.5,
                ],
                [
                    'draft_m' => 1.51,
                    'volume_m3' => 5268.82,
                    'displacement_mt' => 5400.54,
                    'tpc_mt_per_cm' => 38.09,
                    'lcb_m' => -3.68,
                    'lcf_m' => -3.53,
                    'mtc_mt_m' => 417.45,
                    'tkm_m' => 30.37,
                    'vcb_m' => 0.76,
                    'lkm_m' => 1535.51,
                    'disp_mt' => 5314.18,
                    'ext_m' => 1.51,
                ],
            ],
        ])->assertOk();

        $point = HydrostaticPoint::query()
            ->where('vessel_id', $vessel->id)
            ->where('draft_m', 1.5)
            ->firstOrFail();
        $this->assertSame(5231.67, (float) $point->volume_m3);
        $this->assertSame(-3.68, (float) $point->lcb_m);
        $this->assertSame(5276.22, (float) $point->disp_mt);
        $this->assertSame(1.5, (float) $point->ext_m);
    }

    public function test_authenticated_api_activity_is_recorded_for_admin_user_listing(): void
    {
        $member = User::factory()->create(['role' => 'user']);
        $memberToken = $member->createToken('mobile')->plainTextToken;

        $this->withToken($memberToken)->getJson('/api/v1/auth/me')->assertOk();
        $this->assertNotNull($member->fresh()->last_active_at);

        $admin = User::factory()->create(['role' => 'admin']);
        $adminToken = $admin->createToken('admin-web', ['admin'])->plainTextToken;
        // This test changes identities in one application instance. FPM starts
        // a fresh guard for each real request; reset the cached test guard too.
        $this->app['auth']->forgetGuards();
        $response = $this->withToken($adminToken)->getJson('/api/v1/admin/users')->assertOk();
        $memberRow = collect($response->json('users'))->firstWhere('id', $member->id);

        $this->assertNotNull($memberRow['last_active_at']);
    }

    public function test_user_can_update_profile_and_password_without_leaking_password(): void
    {
        $vessel = $this->createVesselWithTable();
        $surveyor = User::factory()->create([
            'email' => 'profile@example.test',
            'password' => 'old-password',
        ]);
        $token = $surveyor->createToken('mobile')->plainTextToken;

        $response = $this->withToken($token)->putJson('/api/v1/auth/profile', [
            'name' => 'Updated Surveyor',
            'phone' => '+919999999999',
            'profile_description' => 'Deck survey team',
            'default_vessel_id' => $vessel->id,
            'current_password' => 'old-password',
            'new_password' => 'new-password-123',
        ]);

        $response->assertOk()
            ->assertJsonPath('user.name', 'Updated Surveyor')
            ->assertJsonPath('user.default_vessel_id', $vessel->id)
            ->assertJsonPath('user.default_vessel.name', 'M.V. Federal Dart')
            ->assertJsonMissingPath('user.password');
        $this->assertTrue(password_verify('new-password-123', $surveyor->fresh()->password));
    }

    public function test_user_can_delete_own_account_after_password_confirmation(): void
    {
        $surveyor = User::factory()->create(['password' => 'delete-password']);
        $token = $surveyor->createToken('mobile')->plainTextToken;

        $this->withToken($token)->deleteJson('/api/v1/auth/profile', [
            'password' => 'delete-password',
        ])->assertOk()->assertJsonPath('deleted', true);
        $this->assertDatabaseMissing('users', ['id' => $surveyor->id]);
    }

    public function test_user_can_replace_profile_photo(): void
    {
        Storage::fake('public');
        $user = User::factory()->create();
        $token = $user->createToken('photo-test')->plainTextToken;

        $response = $this->withToken($token)->post('/api/v1/auth/profile/photo', [
            'photo' => UploadedFile::fake()->image('profile.png'),
        ]);

        $response->assertOk()->assertJsonPath('user.id', $user->id);
        $path = $user->fresh()->photo_url;
        $this->assertStringContainsString('/storage/profile-photos/', $path);
        Storage::disk('public')->assertExists(
            str_replace('/storage/', '', (string) parse_url($path, PHP_URL_PATH)),
        );
    }

    public function test_survey_history_is_shared_by_assignment_but_mutations_are_scoped(): void
    {
        $owner = User::factory()->create(['role' => 'surveyor']);
        $viewer = User::factory()->create(['role' => 'surveyor']);
        $vessel = $this->createVesselWithTable();
        $survey = SurveyRecord::create([
            'id' => 'shared-survey',
            'vessel_id' => $vessel->id,
            'created_by' => $owner->id,
            'survey_date' => '2026-12-01',
            'port' => 'Mumbai Port',
            'status' => 'submitted',
        ]);
        $viewer->update(['default_vessel_id' => $vessel->id]);
        $token = $viewer->createToken('history')->plainTextToken;

        $this->withToken($token)->getJson('/api/v1/surveys?vessel_id='.$vessel->id)
            ->assertOk()
            ->assertJsonPath('data.0.id', $survey->id);
        $this->withToken($token)->getJson('/api/v1/surveys/'.$survey->id)
            ->assertOk()
            ->assertJsonPath('survey.id', $survey->id);
        $this->withToken($token)->putJson('/api/v1/surveys/'.$survey->id, [
            'remarks' => 'Should not be editable by another surveyor',
        ])->assertForbidden();
    }

    private function createVesselWithTable(): Vessel
    {
        $vessel = Vessel::create([
            'id' => 'vessel-'.Str::lower(Str::random(8)),
            'name' => 'M.V. Federal Dart',
            'imo_number' => '9805245-'.Str::random(4),
            'lbp_m' => 200,
            'lbm_m' => 180,
            'lightship_mt' => 10_000,
            'forward_mark_distance_m' => 18,
            'mid_mark_distance_m' => 9,
            'aft_mark_distance_m' => -3.6,
        ]);

        foreach (range(8, 11) as $draft) {
            HydrostaticPoint::create([
                'id' => $vessel->id.':'.$draft,
                'vessel_id' => $vessel->id,
                'draft_m' => $draft,
                'displacement_mt' => 70_000 + (($draft - 9) * 1_000),
                'tpc_mt_per_cm' => 20 + ($draft * 0.5),
                'lcf_m' => 10 + $draft,
                'mtc_mt_m' => 100 + ($draft * 2),
            ]);
        }

        return $vessel;
    }
}
