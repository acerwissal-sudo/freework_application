// lib/models/proposition.dart
class Proposition {
  final int id;
  final bool accepted;
  final String? message;
  final double? prixPropose;
  final String dateProposition;
  final Map<String, dynamic>? freelancer;
  final Map<String, dynamic>? demande;

  Proposition({
    required this.id,
    required this.accepted,
    required this.dateProposition,
    this.message,
    this.prixPropose,
    this.freelancer,
    this.demande,
  });

  factory Proposition.fromJson(Map<String, dynamic> json) {
    return Proposition(
      id: json['id'],
      accepted: json['accepted'] == true || json['accepted'] == 1,
      message: json['message'],
      prixPropose: json['prix_propose']?.toDouble(),
      dateProposition: json['date_proposition'],
      freelancer: json['freelancer'],
      demande: json['demande'],
    );
  }
}