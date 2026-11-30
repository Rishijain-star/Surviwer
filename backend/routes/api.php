<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\SurveyController;
use App\Http\Controllers\Api\V1\VesselController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function (): void {
    Route::post('/auth/login', [AuthController::class, 'login'])->middleware('throttle:6,1');
    Route::post('/admin/login', [AuthController::class, 'adminLogin'])->middleware('throttle:6,1');

    Route::middleware('auth:sanctum')->group(function (): void {
        Route::post('/auth/logout', [AuthController::class, 'logout']);
        Route::get('/auth/me', [AuthController::class, 'me']);

        Route::get('/vessels', [VesselController::class, 'index']);
        Route::get('/vessels/{vessel}', [VesselController::class, 'show']);

        Route::get('/surveys', [SurveyController::class, 'index']);
        Route::post('/surveys', [SurveyController::class, 'store']);
        Route::get('/surveys/{survey}', [SurveyController::class, 'show']);
        Route::post('/surveys/{survey}/calculate', [SurveyController::class, 'calculate']);
        Route::post('/surveys/{survey}/submit', [SurveyController::class, 'submit']);
        Route::post('/sync/draft-reading-observations', [SurveyController::class, 'storeObservation']);

        Route::middleware('admin')->group(function (): void {
            Route::post('/draft-reading-observations/{observation}/review', [SurveyController::class, 'reviewObservation']);
            Route::post('/surveys/{survey}/approve', [SurveyController::class, 'approve']);
            Route::get('/admin/accuracy/summary', [SurveyController::class, 'accuracySummary']);
            Route::get('/admin/summary', [SurveyController::class, 'adminSummary']);
        });
    });
});
