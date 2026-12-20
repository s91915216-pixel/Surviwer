<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class UserController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $users = User::query()
            ->with('defaultVessel:id,name,imo_number')
            ->when($request->string('search')->isNotEmpty(), function ($query) use ($request): void {
                $search = $request->string('search')->toString();
                $query->where(function ($inner) use ($search): void {
                    $inner->where('name', 'like', "%{$search}%")
                        ->orWhere('email', 'like', "%{$search}%")
                        ->orWhere('username', 'like', "%{$search}%");
                });
            })
            ->when($request->filled('role'), fn ($q) => $q->where('role', $request->string('role')))
            ->orderByDesc('id')
            ->get(['id', 'name', 'username', 'email', 'base_port', 'default_vessel_id', 'role', 'approval_status', 'is_active', 'created_at', 'last_active_at', 'updated_at']);

        return response()->json(['users' => $users]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:190'],
            'username' => ['nullable', 'string', 'max:80', 'unique:users,username'],
            'email' => ['required', 'email', 'max:190', 'unique:users,email'],
            'password' => ['required', 'string', 'min:8'],
            'base_port' => ['nullable', 'string', 'max:190'],
            'default_vessel_id' => ['nullable', 'exists:vessels,id'],
            'role' => ['required', Rule::in(['admin', 'surveyor', 'user'])],
            'approval_status' => ['sometimes', Rule::in(['pending', 'approved', 'rejected'])],
            'is_active' => ['nullable', 'boolean'],
        ]);

        $user = User::create([
            'name' => $data['name'],
            'username' => $data['username'] ?? null,
            'email' => $data['email'],
            'base_port' => $data['base_port'] ?? null,
            'default_vessel_id' => $data['default_vessel_id'] ?? null,
            'password' => $data['password'],
            'role' => $data['role'],
            'approval_status' => $data['approval_status'] ?? 'approved',
            'is_active' => $data['is_active'] ?? true,
        ]);

        return response()->json(['user' => $user], 201);
    }

    public function update(Request $request, User $user): JsonResponse
    {
        $data = $request->validate([
            'name' => ['sometimes', 'required', 'string', 'max:190'],
            'username' => ['nullable', 'string', 'max:80', Rule::unique('users', 'username')->ignore($user->id)],
            'email' => ['sometimes', 'required', 'email', 'max:190', Rule::unique('users', 'email')->ignore($user->id)],
            'password' => ['nullable', 'string', 'min:8'],
            'base_port' => ['sometimes', 'nullable', 'string', 'max:190'],
            'default_vessel_id' => ['sometimes', 'nullable', 'exists:vessels,id'],
            'role' => ['sometimes', 'required', Rule::in(['admin', 'surveyor', 'user'])],
            'approval_status' => ['sometimes', Rule::in(['pending', 'approved', 'rejected'])],
            'is_active' => ['sometimes', 'boolean'],
        ]);

        if (empty($data['password'])) {
            unset($data['password']);
        }

        if ((string) $user->id === (string) $request->user()->id &&
            (($data['role'] ?? $user->role) !== 'admin' || ($data['is_active'] ?? true) === false)) {
            return response()->json(['message' => 'You cannot remove your own administrator access.'], 409);
        }
        $user->update($data);

        return response()->json(['user' => $user->fresh()]);
    }

    public function destroy(Request $request, User $user): JsonResponse
    {
        if ($user->id === $request->user()->id) {
            return response()->json(['message' => 'You cannot delete your own active admin account.'], 409);
        }

        if (\App\Models\SurveyRecord::withTrashed()->where('created_by', $user->id)->exists()) {
            return response()->json(['message' => 'This account owns survey records. Deactivate the account to retain its audit history.'], 409);
        }
        \Illuminate\Support\Facades\DB::transaction(function () use ($user): void {
            \App\Services\AdminAudit::deletion('user', (string) $user->id);
            $user->tokens()->delete();
            $user->delete();
        });

        return response()->json(['deleted' => true]);
    }
}
