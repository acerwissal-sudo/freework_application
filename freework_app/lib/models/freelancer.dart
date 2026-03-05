// lib/models/freelancer.dart
import 'utilisateur.dart';

class Freelancer {
  final int id;
  final double noteMoyenne;
  final String? portfolio;
  final String? bio;
  final String? photoProfil;
  final String? photoUrl;
  final Utilisateur utilisateur;
  final List<dynamic> specialites;

  Freelancer({
    required this.id,
    required this.noteMoyenne,
    required this.utilisateur,
    this.portfolio,
    this.bio,
    this.photoProfil,
    this.photoUrl,
    this.specialites = const [],
  });

  factory Freelancer.fromJson(Map<String, dynamic> json) {
    return Freelancer(
      id: json['id'],
      noteMoyenne: (json['note_moyenne'] ?? 0).toDouble(),
      portfolio: json['portfolio'],
      bio: json['bio'],
      photoProfil: json['photo_profil'],
      photoUrl: json['photo_url'],
      utilisateur: Utilisateur.fromJson(json['utilisateur']),
      specialites: json['specialites'] ?? [],
    );
  }

  String get nom => utilisateur.nom;
}