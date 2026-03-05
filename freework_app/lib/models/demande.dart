// lib/models/demande.dart
class Demande {
  final int id;
  final String description;
  final String statut;
  final double? budget;
  final String? deadline;
  final String datePublication;
  final Map<String, dynamic>? client;

  Demande({
    required this.id,
    required this.description,
    required this.statut,
    required this.datePublication,
    this.budget,
    this.deadline,
    this.client,
  });

  factory Demande.fromJson(Map<String, dynamic> json) {
    return Demande(
      id: json['id'],
      description: json['description'],
      statut: json['statut'],
      datePublication: json['date_publication'],
      budget: json['budget'] != null ? double.parse(json['budget'].toString()) : null,
      deadline: json['deadline'],
      client: json['client'],
    );
  }

  String get clientNom {
    return client?['utilisateur']?['nom'] ?? 'Client inconnu';
  }
}