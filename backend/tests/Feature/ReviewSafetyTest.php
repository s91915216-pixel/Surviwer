<?php

namespace Tests\Feature;

use App\Models\SurveyRecord;
use App\Models\User;
use App\Models\Vessel;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ReviewSafetyTest extends TestCase
{
    use RefreshDatabase;

    public function test_firebase_admin_preflight_allows_the_requesting_origin_and_auth_headers(): void
    {
        $this->withHeaders([
            'Origin' => 'https://draft-reading.web.app',
            'Access-Control-Request-Method' => 'POST',
            'Access-Control-Request-Headers' => 'authorization,content-type,accept',
        ])->options('/api/v1/admin/login')->assertNoContent()
            ->assertHeader('Access-Control-Allow-Origin', 'https://draft-reading.web.app');
    }

    public function test_member_listing_includes_surveyor_approval_state(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        User::factory()->create(['role' => 'surveyor', 'approval_status' => 'pending']);
        $this->withToken($admin->createToken('review')->plainTextToken)
            ->getJson('/api/v1/admin/users')->assertOk()->assertJsonPath('users.0.approval_status', 'pending');
    }

    private function vessel(): Vessel
    {
        return Vessel::create(['id' => 'review-vessel', 'name' => 'Review vessel', 'imo_number' => '1234567', 'lbp_m' => 100, 'lbm_m' => 98, 'lightship_mt' => 1000]);
    }

    public function test_owner_cannot_approve_through_update_or_submit_without_calculation(): void
    {
        $user = User::factory()->create(['role' => 'surveyor']);
        $vessel = $this->vessel();
        $survey = SurveyRecord::create(['id' => 'review-survey', 'vessel_id' => $vessel->id, 'created_by' => $user->id, 'survey_date' => '2026-12-20', 'status' => 'draft']);
        $this->withToken($user->createToken('review')->plainTextToken)
            ->putJson('/api/v1/surveys/'.$survey->id, ['status' => 'approved'])->assertForbidden();
        $this->postJson('/api/v1/surveys/'.$survey->id.'/submit')->assertUnprocessable();
    }

    public function test_unassigned_accounts_cannot_read_other_vessel_history(): void
    {
        $owner = User::factory()->create();
        $viewer = User::factory()->create(['role' => 'user']);
        $vessel = $this->vessel();
        SurveyRecord::create(['id' => 'private-survey', 'vessel_id' => $vessel->id, 'created_by' => $owner->id, 'survey_date' => '2026-12-20', 'status' => 'draft']);
        $this->withToken($viewer->createToken('review')->plainTextToken)->getJson('/api/v1/surveys')->assertOk()->assertJsonCount(0, 'data');
        $this->getJson('/api/v1/surveys/private-survey')->assertForbidden();
    }

    public function test_dependencies_and_self_deletion_are_blocked_and_deletion_is_audited(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        $owner = User::factory()->create();
        $vessel = $this->vessel();
        SurveyRecord::create(['id' => 'dependent-survey', 'vessel_id' => $vessel->id, 'created_by' => $owner->id, 'survey_date' => '2026-12-20', 'status' => 'draft']);
        $this->withToken($admin->createToken('review')->plainTextToken)->deleteJson('/api/v1/admin/users/'.$owner->id)->assertConflict();
        $this->deleteJson('/api/v1/admin/users/'.$admin->id)->assertConflict();
        $this->deleteJson('/api/v1/vessels/'.$vessel->id)->assertConflict();
        $disposable = User::factory()->create();
        $this->deleteJson('/api/v1/admin/users/'.$disposable->id)->assertOk();
        $this->assertDatabaseHas('admin_audit_logs', ['entity_type' => 'user', 'entity_id' => (string) $disposable->id, 'actor_id' => (string) $admin->id, 'action' => 'delete']);
    }

    public function test_pending_surveyors_cannot_use_protected_routes(): void
    {
        $user = User::factory()->create(['role' => 'surveyor', 'approval_status' => 'pending']);
        $this->withToken($user->createToken('pending')->plainTextToken)->getJson('/api/v1/auth/me')->assertForbidden();
    }

    public function test_approved_pdf_uses_immutable_snapshot_and_is_access_controlled(): void
    {
        \Illuminate\Support\Facades\Storage::fake('public');
        $image = \Illuminate\Http\UploadedFile::fake()->image('mark.png', 24, 24);
        \Illuminate\Support\Facades\Storage::disk('public')->putFileAs('survey-evidence', $image, 'mark.png');
        $admin = User::factory()->create(['role'=>'admin']);
        $vessel = $this->vessel();
        $survey = SurveyRecord::create(['id'=>'report-test','vessel_id'=>$vessel->id,'created_by'=>$admin->id,'survey_date'=>'2026-12-20','status'=>'submitted','calculation_version'=>'test-v1','calculation_results'=>['cargo_mt'=>0,'vessel_snapshot'=>$vessel->toArray()]]);
        foreach (['FP','FS','MP','MS','AP','AS'] as $station) {
            \App\Models\DraftReading::create(['id'=>'report-test:'.$station,'survey_id'=>$survey->id,'station'=>$station,'reading_m'=>0,'captured_at'=>now()]);
        }
        \App\Models\DraftReadingObservation::create(['id'=>'report-image','survey_id'=>$survey->id,'station'=>'FP','captured_at'=>now(),'source'=>'camera','image_path'=>'/storage/survey-evidence/mark.png']);
        $token=$admin->createToken('reports')->plainTextToken;
        $this->withToken($token)->postJson('/api/v1/surveys/report-test/approve')->assertOk();
        $report=$this->getJson('/api/v1/surveys/report-test/report')->assertOk()->json('report');
        $this->assertSame('approved',$report['status']);
        $this->assertEquals(0,$report['readings']['FP']);
        $vessel->update(['name'=>'Changed after approval']);
        $this->getJson('/api/v1/surveys/report-test/report')->assertJsonPath('report.vessel.name','Review vessel');
        $pdf=$this->get('/api/v1/surveys/report-test/report.pdf')->assertOk()->assertHeader('Content-Type','application/pdf');
        $this->assertStringStartsWith('%PDF-', $pdf->getContent());
        $this->assertStringContainsString('/Subtype /Image', $pdf->getContent());
        $this->postJson('/api/v1/surveys/report-test/calculate')->assertConflict();
        $this->putJson('/api/v1/surveys/report-test',['remarks'=>'change approved record'])->assertConflict();
        $this->app['auth']->forgetGuards();
        $viewer=User::factory()->create(['role'=>'user']);
        $this->withToken($viewer->createToken('viewer')->plainTextToken)->get('/api/v1/surveys/report-test/report.pdf')->assertForbidden();
    }

    public function test_report_ignores_external_media_and_escapes_observation_text(): void
    {
        $user=User::factory()->create(['role'=>'surveyor']); $vessel=$this->vessel();
        $survey=SurveyRecord::create(['id'=>'safe-report','vessel_id'=>$vessel->id,'created_by'=>$user->id,'survey_date'=>'2026-12-20','status'=>'draft','calculation_results'=>['cargo_mt'=>0]]);
        foreach(['FP','FS','MP','MS','AP','AS'] as $station) \App\Models\DraftReading::create(['id'=>'safe-report:'.$station,'survey_id'=>$survey->id,'station'=>$station,'reading_m'=>0,'captured_at'=>now()]);
        \App\Models\DraftReadingObservation::create(['id'=>'unsafe-media','survey_id'=>$survey->id,'station'=>'FP','captured_at'=>now(),'source'=>'camera','image_path'=>'https://unapproved.example/storage/image.jpg','raw_ocr_text'=>'<script>alert("x")</script>']);
        $document=app(\App\Services\SurveyReport::class)->document($survey);
        $this->assertNull($document['evidence'][0]['image_url']);
        $html=view('reports.survey',['report'=>$document])->render();
        $this->assertStringNotContainsString('<script>', $html);
        $this->assertStringContainsString('&lt;script&gt;', $html);
    }

    public function test_corrections_invalidate_calculations_and_replayed_reviews_do_not_undo_newer_values(): void
    {
        $admin=User::factory()->create(['role'=>'admin']); $vessel=$this->vessel();
        $survey=SurveyRecord::create(['id'=>'corrections','vessel_id'=>$vessel->id,'created_by'=>$admin->id,'survey_date'=>'2026-12-20','status'=>'submitted','calculation_results'=>['cargo_mt'=>10,'calculation_inputs'=>['density'=>1.025,'deductables'=>[]]]]);
        \App\Models\DraftReading::create(['id'=>'corrections:FP','survey_id'=>$survey->id,'station'=>'FP','reading_m'=>1,'captured_at'=>now()]);
        \App\Models\DraftReadingObservation::create(['id'=>'correction-obs','survey_id'=>$survey->id,'station'=>'FP','source'=>'camera','captured_at'=>now()]);
        $first=['id'=>'review-first','station'=>'FP','action'=>'corrected','reviewed_reading_m'=>1.2,'correction_reason'=>'Waterline verified'];
        $this->withToken($admin->createToken('review')->plainTextToken)->postJson('/api/v1/draft-reading-observations/correction-obs/review',$first)->assertCreated();
        $this->assertNull($survey->fresh()->calculation_results);
        $this->postJson('/api/v1/surveys/corrections/approve')->assertUnprocessable();
        $this->postJson('/api/v1/draft-reading-observations/correction-obs/review',array_merge($first,['id'=>'review-second','reviewed_reading_m'=>1.3]))->assertCreated();
        $this->postJson('/api/v1/draft-reading-observations/correction-obs/review',$first)->assertCreated();
        $this->assertDatabaseHas('draft_readings',['id'=>'corrections:FP','reading_m'=>1.3]);
        $this->postJson('/api/v1/draft-reading-observations/correction-obs/review',array_merge($first,['reviewed_reading_m'=>2]))->assertConflict();
    }
}
