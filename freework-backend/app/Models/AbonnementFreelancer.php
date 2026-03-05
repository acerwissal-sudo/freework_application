<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AbonnementFreelancer extends Model
{
    protected $table = 'abonnements_freelancer';
    
    protected $fillable = [
        'freelancer_id', 'date_debut', 'date_fin',
        'type_abonnement', 'prix', 'actif',
    ];

    protected $casts = [
        'date_debut' => 'date',
        'date_fin' => 'date',
        'actif' => 'boolean',
    ];

    public function freelancer()
    {
        return $this->belongsTo(Freelancer::class, 'freelancer_id');
    }
}