<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\Proposition;
use Illuminate\Http\Request;

class PropositionController extends Controller
{
    public function store(Request $request) {
        $request->validate(['demande_id' => 'required|exists:demandes,id']);

        $freelancer = $request->user()->freelancer;
        if (!$freelancer) return response()->json(['message' => 'Freelancers only'], 403);

        $proposition = Proposition::updateOrCreate(
            ['freelancer_id' => $freelancer->id, 'demande_id' => $request->demande_id],
            ['date_proposition' => now(), 'accepted' => false]
        );

        return response()->json(['success' => true, 'proposition' => $proposition], 201);
    }

    public function accept(Request $request) {
        $request->validate([
            'freelancer_id' => 'required|exists:freelancers,id',
            'demande_id'    => 'required|exists:demandes,id'
        ]);

        $proposition = Proposition::where('freelancer_id', $request->freelancer_id)
            ->where('demande_id', $request->demande_id)
            ->firstOrFail();

        $proposition->update(['accepted' => true]);
        $proposition->demande->update(['statut' => 'en_cours']);

        return response()->json(['success' => true, 'proposition' => $proposition]);
    }

    public function myPropositions(Request $request) {
        $freelancer = $request->user()->freelancer;
        $propositions = Proposition::with('demande.client.utilisateur')
            ->where('freelancer_id', $freelancer->id)
            ->latest()
            ->get();
        return response()->json($propositions);
    }
}