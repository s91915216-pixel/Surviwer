<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class ProvisionReviewAdminTest extends TestCase
{
    use RefreshDatabase;

    private function configure(?string $password = null): void
    {
        putenv('REVIEW_QA_ADMIN_EMAIL=qa_review_admin_1234abcd@example.com');
        putenv('REVIEW_QA_ADMIN_USERNAME=qa_review_admin_1234abcd');
        putenv('REVIEW_QA_ADMIN_PASSWORD='.($password ?? 'Testing-Only!'.str_repeat('x', 16)));
    }

    protected function tearDown(): void
    {
        foreach (['EMAIL', 'USERNAME', 'PASSWORD'] as $key) {
            putenv('REVIEW_QA_ADMIN_'.$key);
        }
        parent::tearDown();
    }

    public function test_provisioning_is_explicit_hashed_and_idempotent(): void
    {
        $this->configure();
        $this->artisan('review:provision-admin')->assertSuccessful();
        $this->artisan('review:provision-admin')->assertSuccessful();
        $this->assertDatabaseCount('users', 1);
        $user = User::firstOrFail();
        $this->assertSame('admin', $user->role);
        $this->assertSame('approved', $user->approval_status);
        $this->assertTrue(Hash::check((string) getenv('REVIEW_QA_ADMIN_PASSWORD'), $user->password));
        $this->configure('A-different-password!'.str_repeat('z', 12));
        $this->artisan('review:provision-admin')->assertFailed();
        $this->assertTrue(Hash::check('Testing-Only!'.str_repeat('x', 16), $user->fresh()->password));
    }

    public function test_existing_normal_account_is_never_promoted(): void
    {
        $this->configure();
        User::factory()->create(['email' => (string) getenv('REVIEW_QA_ADMIN_EMAIL'), 'role' => 'user']);
        $this->artisan('review:provision-admin')->assertFailed();
        $this->assertSame('user', User::firstOrFail()->role);
    }

    public function test_missing_or_incomplete_configuration_creates_no_account(): void
    {
        $this->artisan('review:provision-admin')->assertSuccessful();
        $this->configure('short');
        $this->artisan('review:provision-admin')->assertFailed();
        $this->assertDatabaseCount('users', 0);
    }
}
