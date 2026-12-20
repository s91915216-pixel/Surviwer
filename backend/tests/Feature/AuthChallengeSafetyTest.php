<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Notification;
use Tests\TestCase;

class AuthChallengeSafetyTest extends TestCase
{
    use RefreshDatabase;

    public function test_expired_and_attempt_limited_codes_cannot_sign_in(): void
    {
        Notification::fake();
        $user = User::factory()->create();
        $issued = $this->postJson('/api/v1/auth/request-otp', ['identifier' => $user->email])->assertStatus(202);
        $this->travel(11)->minutes();
        $this->postJson('/api/v1/auth/verify-otp', ['challenge_id' => $issued['challenge_id'], 'code' => $issued['test_code']])->assertUnprocessable();
        $this->travelBack();
        $issued = $this->postJson('/api/v1/auth/request-otp', ['identifier' => $user->email])->assertStatus(202);
        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/v1/auth/verify-otp', ['challenge_id' => $issued['challenge_id'], 'code' => '000000'])->assertUnprocessable();
        }
        $this->postJson('/api/v1/auth/verify-otp', ['challenge_id' => $issued['challenge_id'], 'code' => $issued['test_code']])->assertUnprocessable();
        $this->assertSame(0, $user->tokens()->count());
    }

    public function test_deactivated_or_unapproved_accounts_cannot_redeem_an_existing_login_code(): void
    {
        Notification::fake();
        $user = User::factory()->create();
        $issued = $this->postJson('/api/v1/auth/request-otp', ['identifier' => $user->email])->assertStatus(202);
        $user->update(['is_active' => false]);
        $this->postJson('/api/v1/auth/verify-otp', ['challenge_id' => $issued['challenge_id'], 'code' => $issued['test_code']])->assertUnprocessable();
        $this->assertSame(0, $user->tokens()->count());
    }

    public function test_delivery_failure_does_not_report_success_or_leave_a_live_challenge(): void
    {
        config(['services.brevo.key' => 'test-only-key', 'services.brevo.endpoint' => 'https://mail.example.test/send']);
        Http::fake(['mail.example.test/*' => Http::response(['message' => 'Unavailable'], 503)]);
        $user = User::factory()->create();
        $this->postJson('/api/v1/auth/request-otp', ['identifier' => $user->email])
            ->assertStatus(503)->assertJsonMissingPath('challenge_id')->assertJsonMissingPath('test_code');
        $this->assertDatabaseCount('login_otp_challenges', 0);
    }

    public function test_reset_revokes_existing_sessions_and_cannot_be_reused(): void
    {
        Notification::fake();
        $user = User::factory()->create();
        $user->createToken('old-session');
        $issued = $this->postJson('/api/v1/auth/request-otp', ['identifier' => $user->email, 'purpose' => 'password_reset'])->assertStatus(202);
        $payload = ['challenge_id' => $issued['challenge_id'], 'code' => $issued['test_code'], 'new_password' => 'new-password-123'];
        $this->postJson('/api/v1/auth/reset-password', $payload)->assertOk();
        $this->assertSame(0, $user->tokens()->count());
        $this->postJson('/api/v1/auth/reset-password', $payload)->assertUnprocessable();
    }
}
