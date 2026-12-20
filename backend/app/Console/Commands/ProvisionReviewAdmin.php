<?php

namespace App\Console\Commands;

use App\Models\User;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Hash;

class ProvisionReviewAdmin extends Command
{
    protected $signature = 'review:provision-admin';
    protected $description = 'Provision the explicitly configured review-only administrator without changing existing accounts';

    public function handle(): int
    {
        $email = (string) getenv('REVIEW_QA_ADMIN_EMAIL');
        $username = (string) getenv('REVIEW_QA_ADMIN_USERNAME');
        $password = (string) getenv('REVIEW_QA_ADMIN_PASSWORD');
        if ($email === '' && $username === '' && $password === '') {
            $this->info('No review administrator requested.');
            return self::SUCCESS;
        }
        if (! preg_match('/^qa_review_admin_[a-f0-9]{8}@example[.]com$/', $email)
            || $email !== $username.'@example.com' || strlen($password) < 24) {
            $this->error('Invalid review-account provisioning inputs.');
            return self::FAILURE;
        }
        $user = User::firstOrCreate(['email' => $email], [
            'name' => 'Client Review Test Admin', 'username' => $username,
            'password' => $password, 'role' => 'admin',
            'approval_status' => 'approved', 'is_active' => true,
        ]);
        if (! $user->isAdmin() || ! $user->is_active || $user->username !== $username
            || ! Hash::check($password, $user->password)) {
            $this->error('Refusing to modify an existing account.');
            return self::FAILURE;
        }
        $this->info('Review administrator ready.');
        return self::SUCCESS;
    }
}
