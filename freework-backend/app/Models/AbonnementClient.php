<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AbonnementClient extends Model
{
    protected $table = 'abonnements_client';
    
    protected $fillable = [
        'client_id', 'date_debut', 'date_fin',
        'type_abonnement', 'prix', 'actif',
    ];

    protected $casts = [
        'date_debut' => 'date',
        'date_fin' => 'date',
        'actif' => 'boolean',
    ];

    public function client()
    {
        return $this->belongsTo(Client::class, 'client_id');
    }
}