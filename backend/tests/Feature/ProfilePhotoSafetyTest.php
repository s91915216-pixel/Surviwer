<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class ProfilePhotoSafetyTest extends TestCase
{
    use RefreshDatabase;

    public function test_replacing_a_photo_removes_only_the_previous_owned_photo_after_commit(): void
    {
        Storage::fake('public');
        $user = User::factory()->create();
        $old = 'profile-photos/'.$user->id.'/old.png';
        Storage::disk('public')->put($old, 'old photo');
        $user->update(['photo_url' => '/storage/'.$old]);
        $token = $user->createToken('photo')->plainTextToken;
        $this->withToken($token)->post('/api/v1/auth/profile/photo', [
            'photo' => UploadedFile::fake()->image('new.png'),
        ])->assertOk();
        Storage::disk('public')->assertMissing($old);
        $new = substr(parse_url($user->fresh()->photo_url, PHP_URL_PATH), strlen('/storage/'));
        $this->assertStringStartsWith('profile-photos/'.$user->id.'/', $new);
        Storage::disk('public')->assertExists($new);
    }

    public function test_database_failure_preserves_old_photo_and_removes_uncommitted_upload(): void
    {
        Storage::fake('public');
        $user = User::factory()->create();
        $old = 'profile-photos/'.$user->id.'/old.png';
        Storage::disk('public')->put($old, 'old photo');
        $user->update(['photo_url' => '/storage/'.$old]);
        $token = $user->createToken('photo')->plainTextToken;
        $dispatcher = User::getEventDispatcher();
        User::setEventDispatcher(clone $dispatcher);
        try {
            User::updating(function (User $model): void {
                if ($model->isDirty('photo_url')) throw new \RuntimeException('Simulated profile write failure');
            });
            $this->withToken($token)->post('/api/v1/auth/profile/photo', [
                'photo' => UploadedFile::fake()->image('new.png'),
            ])->assertStatus(500);
        } finally { User::setEventDispatcher($dispatcher); }
        $this->assertSame('/storage/'.$old, $user->fresh()->photo_url);
        $this->assertSame([$old], Storage::disk('public')->allFiles('profile-photos'));
    }

    public function test_profile_cannot_assign_arbitrary_photo_urls_or_delete_unowned_files(): void
    {
        Storage::fake('public');
        $user = User::factory()->create();
        $unowned = 'profile-photos/another-account/keep.png';
        Storage::disk('public')->put($unowned, 'keep');
        $token = $user->createToken('photo')->plainTextToken;
        $this->withToken($token)->putJson('/api/v1/auth/profile', [
            'photo_url' => 'https://example.test/storage/'.$unowned,
        ])->assertUnprocessable()->assertJsonValidationErrors('photo_url');
        // A legacy reference must not authorize a destructive file operation.
        $user->update(['photo_url' => '/storage/'.$unowned]);
        $this->withToken($token)->post('/api/v1/auth/profile/photo', [
            'photo' => UploadedFile::fake()->image('new.png'),
        ])->assertOk();
        Storage::disk('public')->assertExists($unowned);
    }

    public function test_acknowledged_account_deletion_cleans_its_owned_profile_photo(): void
    {
        Storage::fake('public');
        $user = User::factory()->create(['password' => 'delete-password']);
        $old = 'profile-photos/'.$user->id.'/old.png';
        Storage::disk('public')->put($old, 'old photo');
        $user->update(['photo_url' => '/storage/'.$old]);
        $token = $user->createToken('photo')->plainTextToken;
        $this->withToken($token)->deleteJson('/api/v1/auth/profile', ['password' => 'delete-password'])->assertOk();
        Storage::disk('public')->assertMissing($old);
        $this->assertDatabaseMissing('personal_access_tokens', ['tokenable_id' => $user->id]);
    }
}
