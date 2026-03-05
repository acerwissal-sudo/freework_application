<?php

namespace App\Models;

use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class Utilisateur extends Authenticatable
{
    use HasApiTokens, Notifiable;

    // Tell Laravel this model uses the 'utilisateurs' table
    protected $table = 'utilisateurs';

    // These fields can be mass-assigned
    protected $fillable = [
        'nom',
        'email',
        'mot_de_passe',
        'role',
        'date_inscription',
    ];

    // These fields NEVER appear in JSON responses (security!)
    protected $hidden = [
        'mot_de_passe',
    ];

    // Tell Laravel 'mot_de_passe' is the password field
    public function getAuthPassword()
    {
        return $this->mot_de_passe;
    }

    // Relationships
    public function client()
    {
        return $this->hasOne(Client::class, 'utilisateur_id');
    }

    public function freelancer()
    {
        return $this->hasOne(Freelancer::class, 'utilisateur_id');
    }

    public function administrateur()
    {
        return $this->hasOne(Administrateur::class, 'utilisateur_id');
    }
}