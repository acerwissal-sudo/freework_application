<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class Abonnement extends Model
{
    use HasFactory;

    // Explicitly set the table name to match your database migration
    protected $table = 'abonnements';

    protected $fillable = [
        'utilisateur_id',
        'user_type',      // 'client' or 'freelancer'
        'type',           // e.g., 'mensuel', 'annuel'
        'date_debut',
        'date_fin',
        'prix',
        'actif',
        'recu_image',     // Path for the payment receipt scan
        'statut_paiement', // 'en_attente', 'valide', 'refuse'
    ];

    protected $casts = [
        'date_debut' => 'date',
        'date_fin'   => 'date',
        'actif'      => 'boolean',
        'prix'       => 'decimal:2',
    ];

    /**
     * Get the user that owns the subscription.
     */
    public function utilisateur()
    {
        return $this->belongsTo(Utilisateur::class, 'utilisateur_id');
    }

    /**
     * Scope a query to only include active subscriptions.
     * This helps the "Invisible Navbar" logic check if the user is allowed to see certain features.
     */
    public function scopeActive($query)
    {
        return $query->where('actif', true)
                     ->where('date_fin', '>=', now())
                     ->where('statut_paiement', 'valide');
    }
}