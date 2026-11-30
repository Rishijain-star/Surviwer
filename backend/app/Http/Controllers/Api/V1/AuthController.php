<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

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

    public function me(Request $request): JsonResponse
    {
        return response()->json(['user' => $request->user()]);
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()?->currentAccessToken()?->delete();

        return response()->json(['message' => 'Signed out successfully.']);
    }

    private function issueToken(Request $request, bool $adminOnly): JsonResponse
    {
        $credentials = $request->validate([
            'identifier' => ['required', 'string', 'max:190'],
            'password' => ['required', 'string', 'max:255'],
            'device_name' => ['nullable', 'string', 'max:120'],
        ]);

        $identifier = $credentials['identifier'];
        $user = User::query()
            ->when(
                filter_var($identifier, FILTER_VALIDATE_EMAIL),
                fn ($query) => $query->where('email', $identifier),
                fn ($query) => $query->where('username', $identifier),
            )
            ->first();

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

        $abilities = $user->isAdmin() ? ['admin'] : ['surveyor'];
        $token = $user->createToken(
            $credentials['device_name'] ?? ($adminOnly ? 'admin-web' : 'mobile-app'),
            $abilities,
        );

        return response()->json([
            'token' => $token->plainTextToken,
            'token_type' => 'Bearer',
            'user' => $user,
        ]);
    }
}
