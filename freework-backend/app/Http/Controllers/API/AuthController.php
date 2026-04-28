<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\Utilisateur;
use App\Models\Client;
use App\Models\Freelancer;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Auth;

class AuthController extends Controller
{
    public function register(Request $request)
    {
        $request->validate([
            'nom'          => 'required|string|max:255',
            'prenom'       => 'nullable|string|max:255',
            'email'        => 'required|email|unique:utilisateurs,email',
            'mot_de_passe' => 'required|string|min:6',
            'role'         => 'required|in:client,freelancer',
        ]);

        $user = Utilisateur::create([
            'nom'              => $request->nom,
            'prenom'           => $request->prenom,
            'email'            => $request->email,
            'mot_de_passe'     => Hash::make($request->mot_de_passe),
            'role'             => $request->role,
            'date_inscription' => now(),
        ]);

        if ($request->role === 'client') {
            Client::create(['utilisateur_id' => $user->id]);
        } elseif ($request->role === 'freelancer') {
            Freelancer::create([
                'utilisateur_id' => $user->id,
                'note_moyenne'   => 0,
            ]);
        }

        // Web Logic: Logs in the session
        Auth::login($user);

        // App Logic: Generates the token
        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Compte créé avec succès',
            'token'   => $token,
            'user'    => $user->load('client', 'freelancer'),
        ], 201);
    }

    public function login(Request $request)
    {
        $request->validate([
            'email'        => 'required|email',
            'mot_de_passe' => 'required|string',
        ]);

        $user = Utilisateur::where('email', $request->email)->first();

        if (!$user || !Hash::check($request->mot_de_passe, $user->mot_de_passe)) {
            return response()->json([
                'success' => false,
                'message' => 'Email ou mot de passe incorrect',
            ], 401);
        }

        // 1. Session-based Auth (Next.js Cookies)
        Auth::login($user);
        $request->session()->regenerate();

        // 2. Token-based Auth (Mobile Apps)
        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'success' => true,
            'token'   => $token,
            'user'    => $user->load('client', 'freelancer'),
        ]);
    }

    public function logout(Request $request)
    {
        // Delete current token if used
        if ($request->user()->currentAccessToken()) {
            $request->user()->currentAccessToken()->delete();
        }

        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return response()->json([
            'success' => true,
            'message' => 'Déconnecté avec succès',
        ]);
    }

    public function me(Request $request)
    {
        return response()->json([
            'success' => true,
            'user'    => $request->user()->load('client', 'freelancer'),
        ]);
    }
}