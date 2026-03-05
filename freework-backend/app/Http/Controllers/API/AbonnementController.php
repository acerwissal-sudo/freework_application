<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class AbonnementController extends Controller
{
    // GET /api/abonnements
    public function index()
    {
        // This is a placeholder - implement according to your needs
        return response()->json(['message' => 'Abonnements endpoint']);
    }

    // POST /api/abonnements
    public function store(Request $request)
    {
        // This is a placeholder - implement according to your needs
        return response()->json(['message' => 'Store abonnement endpoint']);
    }
}