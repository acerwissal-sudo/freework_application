<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\Evaluation;
use App\Models\Freelancer;
use Illuminate\Http\Request;

class EvaluationController extends Controller
{
    // POST /api/evaluations --- client rates a freelancer
    public function store(Request $request)
    {
        $request->validate([
            'freelancer_id' => 'required|exists:freelancers,id',
            'note' => 'required|integer|min:1|max:5',
            'commentaire' => 'nullable|string',
        ]);

        $client = $request->user()->client;

        if (!$client) {
            return response()->json(['message' => 'Seuls les clients peuvent évaluer'], 403);
        }

        $evaluation = Evaluation::create([
            'client_id' => $client->id,
            'freelancer_id' => $request->freelancer_id,
            'note' => $request->note,
            'commentaire' => $request->commentaire,
            'date_evaluation' => now()->toDateString(),
        ]);

        // Recalculate the freelancer's average rating automatically
        $freelancer = Freelancer::find($request->freelancer_id);
        $newAverage = Evaluation::where('freelancer_id', $request->freelancer_id)
            ->avg('note');
        $freelancer->update(['note_moyenne' => round($newAverage, 2)]);

        return response()->json(['success' => true, 'evaluation' => $evaluation], 201);
    }

    // GET /api/evaluations/freelancer/{id} --- get all ratings for a freelancer
    public function freelancerEvaluations($freelancerId)
    {
        $evaluations = Evaluation::with('client.utilisateur')
            ->where('freelancer_id', $freelancerId)
            ->latest()
            ->get();

        return response()->json($evaluations);
    }
}