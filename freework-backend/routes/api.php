<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\API\AuthController;
use App\Http\Controllers\API\DemandeController;
use App\Http\Controllers\API\PropositionController;
use App\Http\Controllers\API\FreelancerController;
use App\Http\Controllers\API\EvaluationController;
use App\Http\Controllers\API\AbonnementController;
use App\Http\Controllers\API\AdminController;

// ── PUBLIC ROUTES (no token needed) ──────────────────────────────────
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login',    [AuthController::class, 'login']);

// Browse
Route::get('/freelancers',                        [FreelancerController::class, 'index']);
Route::get('/freelancers/{id}',                   [FreelancerController::class, 'show']);
Route::get('/demandes',                           [DemandeController::class, 'index']);
Route::get('/demandes/{id}',                      [DemandeController::class, 'show']);
Route::get('/evaluations/freelancer/{id}',        [EvaluationController::class, 'freelancerEvaluations']);

// ── PROTECTED ROUTES (token required) ────────────────────────────────
Route::middleware('auth:sanctum')->group(function () {

    // Auth
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me',      [AuthController::class, 'me']);

    // Demandes
    Route::post('/demandes',        [DemandeController::class, 'store']);
    Route::put('/demandes/{id}',    [DemandeController::class, 'update']);
    Route::delete('/demandes/{id}', [DemandeController::class, 'destroy']);

    // Propositions
    Route::post('/propositions',             [PropositionController::class, 'store']);
    Route::post('/propositions/{id}/accept', [PropositionController::class, 'accept']);
    Route::get('/propositions/my',           [PropositionController::class, 'myPropositions']);

    // Freelancer profile
    Route::post('/freelancers/photo',        [FreelancerController::class, 'uploadPhoto']);
    Route::put('/freelancers/profile',       [FreelancerController::class, 'updateProfile']);
    Route::post('/freelancers/specialites',  [FreelancerController::class, 'addSpecialites']);

    // Evaluations
    Route::post('/evaluations', [EvaluationController::class, 'store']);

    // Abonnements
    Route::get('/abonnements',        [AbonnementController::class, 'index']);
    Route::post('/abonnements/payer', [AbonnementController::class, 'payer']);

    // Admin
    Route::prefix('admin')->group(function () {
        Route::get('/utilisateurs',                  [AdminController::class, 'gererUtilisateurs']);
        Route::put('/utilisateurs/{id}/valider',     [AdminController::class, 'validerIdentite']);
        Route::get('/statistiques',                  [AdminController::class, 'consulterStatistiques']);
    });
});