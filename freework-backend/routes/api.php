<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\API\AuthController;
use App\Http\Controllers\API\DemandeController;
use App\Http\Controllers\API\PropositionController;
use App\Http\Controllers\API\FreelancerController;
use App\Http\Controllers\API\EvaluationController;
use App\Http\Controllers\API\AbonnementController;

// Test route
Route::get('/test', function() {
    return response()->json(['message' => 'API is working!']);
});

// ── PUBLIC ROUTES (no token needed) ─────────────────────
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// Browse (anyone can see freelancers and open demandes)
Route::get('/freelancers', [FreelancerController::class, 'index']);
Route::get('/freelancers/{id}', [FreelancerController::class, 'show']);
Route::get('/demandes', [DemandeController::class, 'index']);
Route::get('/demandes/{id}', [DemandeController::class, 'show']);
Route::get('/evaluations/freelancer/{id}', [EvaluationController::class, 'freelancerEvaluations']);

// ── PROTECTED ROUTES (token required) ───────────────────
Route::middleware('auth:sanctum')->group(function () {
    // Auth
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [AuthController::class, 'me']);
    
    // Demandes (clients create/edit, freelancers read)
    Route::post('/demandes', [DemandeController::class, 'store']);
    Route::put('/demandes/{id}', [DemandeController::class, 'update']);
    Route::delete('/demandes/{id}', [DemandeController::class, 'destroy']);
    
    // Propositions (freelancers apply, clients accept)
    Route::post('/propositions', [PropositionController::class, 'store']);
    Route::post('/propositions/{id}/accept', [PropositionController::class, 'accept']);
    Route::get('/propositions/my', [PropositionController::class, 'myPropositions']);
    
    // Freelancer profile management
    Route::post('/freelancers/photo', [FreelancerController::class, 'uploadPhoto']);
    Route::put('/freelancers/profile', [FreelancerController::class, 'updateProfile']);
    Route::post('/freelancers/specialites', [FreelancerController::class, 'addSpecialites']);
    
    // Evaluations
    Route::post('/evaluations', [EvaluationController::class, 'store']);
    
    // Abonnements
    Route::get('/abonnements', [AbonnementController::class, 'index']);
    Route::post('/abonnements', [AbonnementController::class, 'store']);
});