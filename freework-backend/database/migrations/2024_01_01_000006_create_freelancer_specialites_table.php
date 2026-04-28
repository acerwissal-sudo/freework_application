<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void {
        Schema::create('freelancer_specialites', function (Blueprint $table) {
            $table->foreignId('freelancer_id')->constrained('freelancers')->onDelete('cascade');
            $table->foreignId('specialite_id')->constrained('specialites')->onDelete('cascade');
            $table->timestamps();

            $table->primary(['freelancer_id', 'specialite_id']);
        });
    }

    public function down(): void {
        Schema::dropIfExists('freelancer_specialites');
    }
};