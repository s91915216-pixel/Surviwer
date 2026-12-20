<?php
namespace Tests\Feature;
use App\Models\User;
use App\Models\Vessel;
use App\Models\SurveyRecord;
use App\Services\SurveyDatasetMaintenance;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;
class SurveyDatasetMaintenanceTest extends TestCase {
 use RefreshDatabase;
 private function fixture(): array {
  Storage::fake('public');
  $admin=User::factory()->create(['role'=>'admin','password'=>'admin-password']);
  $vessel=Vessel::create(['id'=>'old-vessel','name'=>'Old QA vessel']);
  $owner=User::factory()->create(['default_vessel_id'=>$vessel->id]);
  $survey=SurveyRecord::create(['id'=>'old-survey','vessel_id'=>$vessel->id,'created_by'=>$owner->id,'survey_date'=>'2026-12-20','status'=>'draft']);$survey->delete();
  Storage::disk('public')->put('survey-evidence/old-survey/photo.png','evidence-bytes');
  Storage::disk('public')->put('survey-evidence/orphan.bin','orphan-evidence');
  Storage::disk('public')->put('profile-photos/'.$owner->id.'/keep.png','profile-bytes');
  $admin->createToken('admin-session');$owner->createToken('mobile-session');
  return [$admin,$owner,$vessel];
 }
 public function test_export_includes_archived_surveys_and_orphan_evidence_without_credentials(): void {
  [$admin]=$this->fixture();$data=app(SurveyDatasetMaintenance::class)->export($admin->id);
  $this->assertSame(1,$data['counts']['survey_records']);$this->assertNotNull($data['tables']['survey_records'][0]['deleted_at']);$this->assertCount(2,$data['media']);
  foreach($data['media'] as $file)$this->assertSame($file['sha256'],hash('sha256',base64_decode($file['base64'],true)));
  $this->assertArrayNotHasKey('users',$data['tables']);$this->assertArrayNotHasKey('personal_access_tokens',$data['tables']);
 }
 public function test_reset_requires_confirmation_and_an_unchanged_matching_backup(): void {
  [$admin,,$vessel]=$this->fixture();$service=app(SurveyDatasetMaintenance::class);$backup=$service->export($admin->id);
  $this->artisan('survey-data:reset',['--backup'=>$backup['backup_id'],'--checksum'=>$backup['dataset_sha256']])->assertExitCode(1);
  $vessel->update(['name'=>'Changed after export']);
  $this->artisan('survey-data:reset',['--backup'=>$backup['backup_id'],'--checksum'=>$backup['dataset_sha256'],'--confirm'=>SurveyDatasetMaintenance::CONFIRMATION])->assertExitCode(1);
  $this->assertDatabaseCount('vessels',1);$this->assertDatabaseCount('survey_records',1);
 }
 public function test_reset_keeps_users_sessions_profiles_and_does_not_repeat_on_restart(): void {
  [$admin,$owner]=$this->fixture();$service=app(SurveyDatasetMaintenance::class);
  $users=DB::table('users')->orderBy('id')->get()->map(fn($u)=>(array)$u)->all();$tokens=DB::table('personal_access_tokens')->orderBy('id')->get()->map(fn($t)=>(array)$t)->all();
  $backup=$service->export($admin->id);$service->reset($backup['backup_id'],$backup['dataset_sha256'],SurveyDatasetMaintenance::CONFIRMATION);
  foreach(SurveyDatasetMaintenance::TABLES as $table)$this->assertDatabaseCount($table,0);
  $this->assertSame($tokens,DB::table('personal_access_tokens')->orderBy('id')->get()->map(fn($t)=>(array)$t)->all());
  foreach($users as $user){$user['default_vessel_id']=null;$this->assertEquals($user,(array)DB::table('users')->find($user['id']));}
  $service->cleanupEvidence($backup['backup_id']);$this->assertSame([],Storage::disk('public')->allFiles('survey-evidence'));
  Storage::disk('public')->assertExists('profile-photos/'.$owner->id.'/keep.png');
  Vessel::create(['id'=>'new-vessel','name'=>'New QA vessel']);
  $service->reset($backup['backup_id'],$backup['dataset_sha256'],SurveyDatasetMaintenance::CONFIRMATION);$service->cleanupEvidence($backup['backup_id']);
  $this->assertDatabaseHas('vessels',['id'=>'new-vessel']);
 }
 public function test_export_is_admin_only_and_cleanup_requires_password(): void {
  [$admin,$owner]=$this->fixture();$this->withToken($owner->createToken('normal')->plainTextToken)->getJson('/api/v1/admin/survey-data/backup')->assertForbidden();
  $this->app['auth']->forgetGuards();
  $token=$admin->createToken('operator')->plainTextToken;$backup=$this->withToken($token)->getJson('/api/v1/admin/survey-data/backup')->assertOk()->json();
  $this->withToken($token)->deleteJson('/api/v1/admin/survey-data/backups/'.$backup['backup_id'].'/evidence',['password'=>'wrong'])->assertUnprocessable();
  Storage::disk('public')->assertExists('survey-evidence/old-survey/photo.png');
 }
 public function test_changed_evidence_stops_cleanup(): void {
  [$admin,$owner]=$this->fixture();$service=app(SurveyDatasetMaintenance::class);$backup=$service->export($admin->id);
  $service->reset($backup['backup_id'],$backup['dataset_sha256'],SurveyDatasetMaintenance::CONFIRMATION);
  Storage::disk('public')->put('survey-evidence/old-survey/photo.png','changed');
  try{$service->cleanupEvidence($backup['backup_id']);$this->fail('Changed media must stop cleanup');}catch(\RuntimeException $error){$this->assertStringContainsString('changed',$error->getMessage());}
  Storage::disk('public')->assertExists('survey-evidence/old-survey/photo.png');Storage::disk('public')->assertExists('profile-photos/'.$owner->id.'/keep.png');
 }
}
