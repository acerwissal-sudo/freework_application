<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('abonnement_freelancers', function (Blueprint $table) {
            $table->id();
            $table->foreignId('freelancer_id')
                  ->constrained('freelancers')
                  ->onDelete('cascade');
            $table->date('date_debut');
            $table->date('date_fin');
            $table->string('type_abonnement');
            $table->decimal('prix', 10, 2);
            $table->boolean('actif')->default(true);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('abonnement_freelancers');
    }
};