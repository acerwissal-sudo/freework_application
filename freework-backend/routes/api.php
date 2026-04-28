<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\API\AuthController;
use App\Http\Controllers\API\DemandeController;
use App\Http\Controllers\API\PropositionController;
use App\Http\Controllers\API\FreelancerController;
use App\Http\Controllers\API\EvaluationController;
use App\Http\Controllers\API\AbonnementController;

Route::get('/login', fn() => response()->json(['message' => 'Unauthenticated.'], 401))->name('login');

Route::post('/login', [AuthController::class, 'login']);
Route::post('/register', [AuthController::class, 'register']);

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::apiResource('demandes', DemandeController::class);

    // Propositions - Updated routes for Composite Keys
    Route::post('/propositions', [PropositionController::class, 'store']);
    Route::post('/propositions/accept', [PropositionController::class, 'accept']); 
    Route::get('/propositions/my', [PropositionController::class, 'myPropositions']);

    Route::get('/freelancers', [FreelancerController::class, 'index']);
    Route::get('/freelancers/{id}', [FreelancerController::class, 'show']);
    Route::post('/freelancers/photo', [FreelancerController::class, 'uploadPhoto']);
    Route::put('/freelancers/profile', [FreelancerController::class, 'updateProfile']);
    Route::post('/freelancers/specialites', [FreelancerController::class, 'addSpecialites']);

    // Evaluations
    Route::post('/evaluations', [EvaluationController::class, 'store']);
    Route::get('/evaluations/user/{id}', [EvaluationController::class, 'freelancerEvaluations']);

    Route::apiResource('abonnements', AbonnementController::class);
});