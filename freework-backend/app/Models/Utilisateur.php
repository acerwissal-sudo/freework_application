<?php

namespace App\Models;

use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens; // Added this

class Utilisateur extends Authenticatable
{
    use HasApiTokens, Notifiable; // Added HasApiTokens

    protected $table = 'utilisateurs';

    protected $fillable = [
        'nom',
        'prenom',
        'email',
        'mot_de_passe',
        'role',
        'date_inscription',
    ];

    protected $hidden = [
        'mot_de_passe',
    ];

    public function client()
    {
        return $this->hasOne(Client::class, 'utilisateur_id');
    }

    public function freelancer()
    {
        return $this->hasOne(Freelancer::class, 'utilisateur_id');
    }
}