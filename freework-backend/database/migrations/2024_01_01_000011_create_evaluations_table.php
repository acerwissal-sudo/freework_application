<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void {
        Schema::create('evaluations', function (Blueprint $table) {
            $table->foreignId('from_user_id')->constrained('utilisateurs')->onDelete('cascade');
            $table->foreignId('to_user_id')->constrained('utilisateurs')->onDelete('cascade');
            $table->integer('note');
            $table->text('commentaire')->nullable();
            $table->date('date_evaluation');
            $table->timestamps();

            // Set Composite Primary Key
            $table->primary(['from_user_id', 'to_user_id']);
        });
    }

    public function down(): void {
        Schema::dropIfExists('evaluations');
    }
};