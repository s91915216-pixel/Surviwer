<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\LoginOtpChallenge;
use App\Models\User;
use App\Notifications\LoginOtpNotification;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\DB;
use Throwable;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Notification;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use RuntimeException;

class AuthController extends Controller
{
    public function login(Request $request): JsonResponse
    {
        return $this->issueToken($request, false);
    }

    public function adminLogin(Request $request): JsonResponse
    {
        return $this->issueToken($request, true);
    }

    public function register(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:190'],
            'email' => ['required', 'email', 'max:190', 'unique:users,email'],
            'username' => ['nullable', 'string', 'max:80', 'unique:users,username'],
            'phone' => ['nullable', 'string', 'max:32', 'unique:users,phone'],
            'password' => ['required', 'string', 'min:8', 'max:255'],
            'device_name' => ['nullable', 'string', 'max:120'],
        ]);

        $user = User::create([
            'name' => $data['name'],
            'email' => $data['email'],
            'username' => $data['username'] ?? null,
            'phone' => $data['phone'] ?? null,
            'password' => $data['password'],
            'role' => 'user',
            'is_active' => true,
        ]);

        return $this->tokenResponse($user, $data['device_name'] ?? 'mobile-registration', 201);
    }

    public function requestOtp(Request $request): JsonResponse
    {
        $data = $request->validate([
            'identifier' => ['required', 'string', 'max:190'],
            'purpose' => ['nullable', 'in:login,password_reset'],
        ]);
        $identifier = trim($data['identifier']);
        $user = $this->findUser($identifier);

        if (! $user || ! $user->is_active) {
            return response()->json(['message' => 'If the account exists, a verification code has been sent.'], 202);
        }

        $code = (string) random_int(100000, 999999);
        $challenge = LoginOtpChallenge::create([
            'id' => (string) Str::uuid(),
            'user_id' => $user->id,
            'identifier' => $identifier,
            'purpose' => $data['purpose'] ?? 'login',
            'code_hash' => Hash::make($code),
            'expires_at' => now()->addMinutes(10),
        ]);
        try {
            $this->sendLoginOtp($user, $code);
        } catch (Throwable $error) {
            $challenge->delete();
            report($error);
            return response()->json(['message' => 'Verification code delivery is unavailable. Please try again later.'], 503);
        }

        $payload = [
            'message' => 'If the account exists, a verification code has been sent.',
            'challenge_id' => $challenge->id,
            'expires_in' => 600,
        ];
        if (app()->environment('testing')) {
            $payload['test_code'] = $code;
        }

        return response()->json($payload, 202);
    }

    public function verifyOtp(Request $request): JsonResponse
    {
        $data = $request->validate([
            'challenge_id' => ['required', 'string', 'exists:login_otp_challenges,id'],
            'code' => ['required', 'digits:6'],
            'device_name' => ['nullable', 'string', 'max:120'],
        ]);
        $challenge = LoginOtpChallenge::with('user')->findOrFail($data['challenge_id']);
        if ($challenge->purpose !== 'login' || $challenge->consumed_at || $challenge->expires_at->isPast() || $challenge->attempts >= 5) {
            throw ValidationException::withMessages(['code' => ['This verification code is no longer valid.']]);
        }
        $challenge->increment('attempts');
        if (! Hash::check($data['code'], $challenge->code_hash)) {
            throw ValidationException::withMessages(['code' => ['The verification code is incorrect.']]);
        }
        $challenge->update(['consumed_at' => now()]);

        return $this->tokenResponse($challenge->user, $data['device_name'] ?? 'mobile-otp');
    }

    public function resetPasswordWithOtp(Request $request): JsonResponse
    {
        $data = $request->validate([
            'challenge_id' => ['required', 'string', 'exists:login_otp_challenges,id'],
            'code' => ['required', 'digits:6'],
            'new_password' => ['required', 'string', 'min:8', 'max:255'],
        ]);
        $challenge = LoginOtpChallenge::with('user')->findOrFail($data['challenge_id']);
        if (! $challenge->user?->is_active || $challenge->purpose !== 'password_reset' || $challenge->consumed_at || $challenge->expires_at->isPast() || $challenge->attempts >= 5) {
            throw ValidationException::withMessages(['code' => ['This reset code is no longer valid.']]);
        }
        $challenge->increment('attempts');
        if (! Hash::check($data['code'], $challenge->code_hash)) {
            throw ValidationException::withMessages(['code' => ['The reset code is incorrect.']]);
        }
        $challenge->update(['consumed_at' => now()]);
        $challenge->user->update(['password' => $data['new_password']]);
        $challenge->user->tokens()->delete();

        return response()->json(['reset' => true]);
    }

    public function me(Request $request): JsonResponse
    {
        return response()->json(['user' => $request->user()->load('defaultVessel')]);
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()?->currentAccessToken()?->delete();

        return response()->json(['message' => 'Signed out successfully.']);
    }

    public function updateProfile(Request $request): JsonResponse
    {
        $user = $request->user();
        $data = $request->validate([
            'name' => ['sometimes', 'required', 'string', 'max:190'],
            'username' => ['sometimes', 'nullable', 'string', 'max:80', 'unique:users,username,'.$user->id],
            'email' => ['sometimes', 'required', 'email', 'max:190', 'unique:users,email,'.$user->id],
            'phone' => ['sometimes', 'nullable', 'string', 'max:32', 'unique:users,phone,'.$user->id],
            'profile_description' => ['sometimes', 'nullable', 'string', 'max:2000'],
            'photo_url' => ['prohibited'],
            'default_vessel_id' => ['sometimes', 'nullable', 'exists:vessels,id'],
            'current_password' => ['nullable', 'string', 'max:255'],
            'new_password' => ['nullable', 'string', 'min:8', 'max:255'],
        ]);

        if (! empty($data['new_password'])) {
            if (empty($data['current_password']) || ! Hash::check($data['current_password'], $user->password)) {
                throw ValidationException::withMessages([
                    'current_password' => ['The current password is incorrect.'],
                ]);
            }
            $data['password'] = $data['new_password'];
        }
        unset($data['current_password'], $data['new_password']);

        $user->update($data);

        return response()->json(['user' => $user->fresh()->load('defaultVessel')]);
    }

    public function deleteProfile(Request $request): JsonResponse
    {
        $data = $request->validate([
            'password' => ['required', 'string', 'max:255'],
        ]);
        $user = $request->user();
        if (! Hash::check($data['password'], $user->password)) {
            throw ValidationException::withMessages([
                'password' => ['The password is incorrect.'],
            ]);
        }
        if (\App\Models\SurveyRecord::withTrashed()->where('created_by', $user->id)->exists()) {
            return response()->json(['message' => 'This account owns survey audit records. Contact an administrator for account deactivation and the retention process.'], 409);
        }
        \Illuminate\Support\Facades\DB::transaction(function () use ($user): void {
            \App\Services\AdminAudit::deletion('account', (string) $user->id);
            $user->tokens()->delete();
            $user->delete();
        });

        $previousPath = parse_url((string) $user->photo_url, PHP_URL_PATH);
        $this->deleteOwnedProfilePhoto($user, is_string($previousPath) ? $previousPath : null);

        return response()->json(['deleted' => true]);
    }

    public function updateProfilePhoto(Request $request): JsonResponse
    {
        $request->validate([
            'photo' => ['required', 'image', 'mimes:jpg,jpeg,png,webp', 'max:5120'],
        ]);

        $user = $request->user();
        $disk = Storage::disk('public');
        $path = $request->file('photo')->store('profile-photos/'.$user->id, 'public');
        if (! is_string($path) || $path === '') {
            throw new RuntimeException('Could not store the profile photo. Please retry.');
        }

        try {
            $previousPath = DB::transaction(function () use ($user, $disk, $path): ?string {
                $locked = User::query()->lockForUpdate()->findOrFail($user->id);
                $previous = parse_url((string) $locked->photo_url, PHP_URL_PATH);
                $locked->photo_url = $disk->url($path);
                if (! $locked->save()) {
                    throw new RuntimeException('Could not update the profile photo. Please retry.');
                }
                return is_string($previous) ? $previous : null;
            });
        } catch (Throwable $error) {
            try { $disk->delete($path); } catch (Throwable $cleanupError) { report($cleanupError); }
            throw $error;
        }

        $this->deleteOwnedProfilePhoto($user, $previousPath);

        return response()->json(['user' => $user->fresh()->load('defaultVessel')]);
    }

    private function deleteOwnedProfilePhoto(User $user, ?string $previousPath): void
    {
        // Legacy/unowned URLs cannot authorize deletion of another stored file.
        if ($previousPath && str_starts_with($previousPath, '/storage/profile-photos/'.$user->id.'/')) {
            try { Storage::disk('public')->delete(substr($previousPath, strlen('/storage/'))); }
            catch (Throwable $cleanupError) { report($cleanupError); }
        }
    }

    private function issueToken(Request $request, bool $adminOnly): JsonResponse
    {
        $credentials = $request->validate([
            'identifier' => ['required', 'string', 'max:190'],
            'password' => ['required', 'string', 'max:255'],
            'device_name' => ['nullable', 'string', 'max:120'],
        ]);

        $identifier = $credentials['identifier'];
        $user = $this->findUser($identifier);

        if (! $user || ! $user->is_active || ! Hash::check($credentials['password'], $user->password)) {
            throw ValidationException::withMessages([
                'identifier' => ['The provided credentials are invalid.'],
            ]);
        }

        if ($adminOnly && ! $user->isAdmin()) {
            throw ValidationException::withMessages([
                'identifier' => ['Administrator credentials are required.'],
            ]);
        }

        return $this->tokenResponse($user, $credentials['device_name'] ?? ($adminOnly ? 'admin-web' : 'mobile-app'));
    }

    private function findUser(string $identifier): ?User
    {
        return User::query()
            ->where(function ($query) use ($identifier): void {
                $query->where('email', $identifier)
                    ->orWhere('username', $identifier)
                    ->orWhere('phone', $identifier);
            })
            ->first();
    }

    private function sendLoginOtp(User $user, string $code): void
    {
        $brevoKey = (string) config('services.brevo.key');
        if ($brevoKey !== '') {
            $response = Http::acceptJson()
                ->withHeaders(['api-key' => $brevoKey])
                ->timeout(15)
                ->post((string) config('services.brevo.endpoint'), [
                    'sender' => [
                        'email' => (string) config('mail.from.address'),
                        'name' => (string) config('mail.from.name'),
                    ],
                    'to' => [
                        ['email' => $user->email],
                    ],
                    'subject' => 'Your Vessel Draft Survey login code',
                    'textContent' => "Your one-time login code is {$code}. This code expires in 10 minutes and can be used only once. If you did not request this code, contact your administrator.",
                    'htmlContent' => '<p>Your one-time login code is <strong>'.e($code).'</strong>.</p><p>This code expires in 10 minutes and can be used only once.</p><p>If you did not request this code, contact your administrator.</p>',
                ]);

            if ($response->failed()) {
                Log::error('Brevo OTP delivery failed', [
                    'status' => $response->status(),
                    'response' => $response->json(),
                ]);
                throw new RuntimeException('Unable to send the verification code.');
            }

            return;
        }

        Notification::route('mail', $user->email)->notify(new LoginOtpNotification($code));
    }

    private function tokenResponse(User $user, string $deviceName, int $status = 200): JsonResponse
    {
        if (! $user->is_active || ($user->role === 'surveyor' && $user->approval_status !== 'approved')) {
            throw ValidationException::withMessages(['identifier' => ['This account is not active or approved for sign-in.']]);
        }
        $abilities = $user->isAdmin() ? ['admin'] : [$user->role === 'user' ? 'user' : 'surveyor'];
        $token = $user->createToken(
            $deviceName,
            $abilities,
        );

        return response()->json([
            'token' => $token->plainTextToken,
            'token_type' => 'Bearer',
            'user' => $user->load('defaultVessel'),
        ], $status);
    }
}
