<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\Proposition;
use App\Models\Demande;
use Illuminate\Http\Request;

class PropositionController extends Controller
{
    // POST /api/propositions --- freelancer applies to a job
    public function store(Request $request)
    {
        $request->validate([
            'demande_id' => 'required|exists:demandes,id',
            'message' => 'nullable|string',
            'prix_propose' => 'nullable|numeric|min:0',
        ]);

        $freelancer = $request->user()->freelancer;

        if (!$freelancer) {
            return response()->json(['message' => 'Accès refusé: freelancers uniquement'], 403);
        }

        // Prevent double-applying
        $alreadyApplied = Proposition::where('freelancer_id', $freelancer->id)
            ->where('demande_id', $request->demande_id)
            ->exists();

        if ($alreadyApplied) {
            return response()->json(['message' => 'Vous avez déjà postulé'], 422);
        }

        $proposition = Proposition::create([
            'freelancer_id' => $freelancer->id,
            'demande_id' => $request->demande_id,
            'date_proposition' => now()->toDateString(),
            'message' => $request->message,
            'prix_propose' => $request->prix_propose,
            'accepted' => false,
        ]);

        return response()->json([
            'success' => true,
            'proposition' => $proposition->load('freelancer.utilisateur'),
        ], 201);
    }

    // POST /api/propositions/{id}/accept --- client accepts a freelancer
    public function accept(Request $request, $id)
    {
        $proposition = Proposition::with('demande')->findOrFail($id);
        
        // Mark this proposition as accepted
        $proposition->update(['accepted' => true]);
        
        // Mark the demande as in-progress and close it to new proposals
        $proposition->demande->update(['statut' => 'en_cours']);

        return response()->json([
            'success' => true,
            'proposition' => $proposition,
        ]);
    }

    // GET /api/propositions/my --- freelancer sees their own applications
    public function myPropositions(Request $request)
    {
        $freelancer = $request->user()->freelancer;
        
        $propositions = Proposition::with('demande.client.utilisateur')
            ->where('freelancer_id', $freelancer->id)
            ->latest()
            ->get();

        return response()->json($propositions);
    }
}