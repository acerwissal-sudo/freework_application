<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\Freelancer;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class FreelancerController extends Controller
{
    // GET /api/freelancers --- list all freelancers
    public function index()
    {
        $freelancers = Freelancer::with(['utilisateur', 'specialites'])
            ->orderBy('note_moyenne', 'desc')
            ->paginate(20);

        return response()->json($freelancers);
    }

    // GET /api/freelancers/{id} --- get one freelancer profile
    public function show($id)
    {
        $freelancer = Freelancer::with([
            'utilisateur',
            'specialites',
            'evaluations.client.utilisateur',
        ])->findOrFail($id);

        // Add the full photo URL to the response
        if ($freelancer->photo_profil) {
            $freelancer->photo_url = asset('storage/' . $freelancer->photo_profil);
        }

        return response()->json($freelancer);
    }

    // POST /api/freelancers/photo --- upload profile photo
    public function uploadPhoto(Request $request)
    {
        $request->validate([
            'photo' => 'required|image|mimes:jpeg,png,jpg|max:2048',
        ]);

        $freelancer = $request->user()->freelancer;

        if (!$freelancer) {
            return response()->json(['message' => 'Profil freelancer introuvable'], 404);
        }

        // Step 1: Delete the old photo to save disk space
        if ($freelancer->photo_profil) {
            Storage::disk('public')->delete($freelancer->photo_profil);
        }

        // Step 2: Store the new file
        $path = $request->file('photo')->store('photos/freelancers', 'public');
        
        // Step 3: Save the path in the database
        $freelancer->update(['photo_profil' => $path]);

        // Step 4: Return the full accessible URL to Flutter
        return response()->json([
            'success' => true,
            'photo_url' => asset('storage/' . $path),
        ]);
    }

    // PUT /api/freelancers/profile --- update profile info
    public function updateProfile(Request $request)
    {
        $freelancer = $request->user()->freelancer;

        if (!$freelancer) {
            return response()->json(['message' => 'Profil freelancer introuvable'], 404);
        }

        $freelancer->update($request->only(['portfolio', 'bio']));
        
        // Update base user info too
        $request->user()->update($request->only(['nom']));

        return response()->json([
            'success' => true,
            'freelancer' => $freelancer->load('utilisateur', 'specialites'),
        ]);
    }

    // POST /api/freelancers/specialites --- add specialities to profile
    public function addSpecialites(Request $request)
    {
        $request->validate([
            'specialite_ids' => 'required|array',
            'specialite_ids.*' => 'exists:specialites,id',
        ]);

        $freelancer = $request->user()->freelancer;
        
        // sync() replaces all specialities with the new list
        $freelancer->specialites()->sync($request->specialite_ids);

        return response()->json([
            'success' => true,
            'specialites' => $freelancer->specialites,
        ]);
    }
}