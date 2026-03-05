<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\Utilisateur;
use App\Models\Client;
use App\Models\Freelancer;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    // REGISTER
    public function register(Request $request)
    {
        // 1. Validate the incoming data
        $validated = $request->validate([
            'nom' => 'required|string|max:255',
            'email' => 'required|email|unique:utilisateurs,email',
            'mot_de_passe' => 'required|string|min:6',
            'role' => 'required|in:client,freelancer',
            // Client-specific fields (optional at registration)
            'prenom' => 'nullable|string',
            'num_tel' => 'nullable|string',
            'adresse' => 'nullable|string',
        ]);

        // 2. Create the base user
        $user = Utilisateur::create([
            'nom' => $request->nom,
            'email' => $request->email,
            'mot_de_passe' => Hash::make($request->mot_de_passe),
            'role' => $request->role,
            'date_inscription' => now(),
        ]);

        // 3. Create the role-specific profile record
        if ($request->role === 'client') {
            Client::create([
                'utilisateur_id' => $user->id,
                'prenom' => $request->prenom,
                'num_tel' => $request->num_tel,
                'adresse' => $request->adresse,
            ]);
        } elseif ($request->role === 'freelancer') {
            Freelancer::create([
                'utilisateur_id' => $user->id,
                'note_moyenne' => 0,
            ]);
        }

        // 4. Create and return the Sanctum token
        $token = $user->createToken('freework_token')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Compte créé avec succès',
            'token' => $token,
            'user' => $user->load('client', 'freelancer'),
        ], 201);
    }

    // LOGIN
    public function login(Request $request)
    {
        $request->validate([
            'email' => 'required|email',
            'mot_de_passe' => 'required|string',
        ]);

        // Find the user by email
        $user = Utilisateur::where('email', $request->email)->first();

        // Check user exists AND password matches
        if (!$user || !Hash::check($request->mot_de_passe, $user->mot_de_passe)) {
            return response()->json([
                'success' => false,
                'message' => 'Email ou mot de passe incorrect',
            ], 401);
        }

        // Delete old tokens (enforces single-device login)
        $user->tokens()->delete();

        // Issue new token
        $token = $user->createToken('freework_token')->plainTextToken;

        return response()->json([
            'success' => true,
            'token' => $token,
            'user' => $user->load('client', 'freelancer'),
        ]);
    }

    // LOGOUT
    public function logout(Request $request)
    {
        // Delete only the current device's token
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'success' => true,
            'message' => 'Déconnecté avec succès',
        ]);
    }

    // GET CURRENT USER
    public function me(Request $request)
    {
        return response()->json([
            'success' => true,
            'user' => $request->user()->load('client', 'freelancer'),
        ]);
    }
}