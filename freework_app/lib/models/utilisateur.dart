// lib/models/utilisateur.dart
class Utilisateur {
  final int id;
  final String nom;
  final String email;
  final String role;
  final String? dateInscription;

  Utilisateur({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
    this.dateInscription,
  });

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    return Utilisateur(
      id: json['id'],
      nom: json['nom'],
      email: json['email'],
      role: json['role'],
      dateInscription: json['date_inscription'],
    );
  }
}