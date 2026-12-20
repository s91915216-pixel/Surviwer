<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\SurveyController;
use App\Http\Controllers\Api\V1\UserController;
use App\Http\Controllers\Api\V1\VesselController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function (): void {
    Route::post('/auth/login', [AuthController::class, 'login'])->middleware('throttle:6,1');
    Route::post('/auth/register', [AuthController::class, 'register'])->middleware('throttle:5,10');
    Route::post('/auth/request-otp', [AuthController::class, 'requestOtp'])->middleware('throttle:3,10');
    Route::post('/auth/verify-otp', [AuthController::class, 'verifyOtp'])->middleware('throttle:8,10');
    Route::post('/auth/reset-password', [AuthController::class, 'resetPasswordWithOtp'])->middleware('throttle:8,10');
    Route::post('/admin/login', [AuthController::class, 'adminLogin'])->middleware('throttle:6,1');

    Route::middleware(['auth:sanctum', 'active'])->group(function (): void {
        Route::post('/auth/logout', [AuthController::class, 'logout']);
        Route::get('/auth/me', [AuthController::class, 'me']);
        Route::put('/auth/profile', [AuthController::class, 'updateProfile']);
        Route::post('/auth/profile/photo', [AuthController::class, 'updateProfilePhoto']);
        Route::delete('/auth/profile', [AuthController::class, 'deleteProfile']);

        Route::get('/vessels', [VesselController::class, 'index']);
        Route::get('/vessels/{vessel}', [VesselController::class, 'show']);

        Route::get('/surveys', [SurveyController::class, 'index']);
        Route::post('/surveys', [SurveyController::class, 'store']);
        Route::get('/surveys/{survey}', [SurveyController::class, 'show']);
        Route::get('/surveys/{survey}/report', [SurveyController::class, 'report']);
        Route::get('/surveys/{survey}/report.pdf', [SurveyController::class, 'reportPdf']);
        Route::match(['put', 'patch'], '/surveys/{survey}', [SurveyController::class, 'update']);
        Route::delete('/surveys/{survey}', [SurveyController::class, 'destroy']);
        Route::post('/surveys/{survey}/calculate', [SurveyController::class, 'calculate']);
        Route::post('/surveys/{survey}/submit', [SurveyController::class, 'submit']);
        Route::post('/sync/draft-reading-observations', [SurveyController::class, 'storeObservation']);
        Route::post('/sync/draft-reading-reviews', [SurveyController::class, 'storeReview']);
        Route::post('/surveys/{survey}/observations/{observation}/media', [SurveyController::class, 'uploadObservationMedia']);

        Route::middleware('admin')->group(function (): void {
            Route::get('/admin/survey-data/backup', [\App\Http\Controllers\Api\V1\SurveyDataMaintenanceController::class, 'backup'])->middleware('throttle:3,1');
            Route::delete('/admin/survey-data/backups/{backup}/evidence', [\App\Http\Controllers\Api\V1\SurveyDataMaintenanceController::class, 'cleanup'])->whereUuid('backup');
            Route::post('/vessels', [VesselController::class, 'store']);
            Route::match(['put', 'patch'], '/vessels/{vessel}', [VesselController::class, 'update']);
            Route::delete('/vessels/{vessel}', [VesselController::class, 'destroy']);
            Route::post('/vessels/{vessel}/hydrostatics', [VesselController::class, 'syncHydrostatics']);

            Route::get('/admin/users', [UserController::class, 'index']);
            Route::post('/admin/users', [UserController::class, 'store']);
            Route::match(['put', 'patch'], '/admin/users/{user}', [UserController::class, 'update']);
            Route::delete('/admin/users/{user}', [UserController::class, 'destroy']);

            Route::post('/draft-reading-observations/{observation}/review', [SurveyController::class, 'reviewObservation']);
            Route::post('/surveys/{survey}/approve', [SurveyController::class, 'approve']);
            Route::get('/admin/accuracy/summary', [SurveyController::class, 'accuracySummary']);
            Route::get('/admin/summary', [SurveyController::class, 'adminSummary']);
        });
    });
});
