import 'package:flutter/material.dart';
import '../services/api_service.dart';

class Utilisateur {
  final int id;
  final String nom, email, role;
  final Map<String, dynamic>? client;
  final Map<String, dynamic>? freelancer;

  Utilisateur({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
    this.client,
    this.freelancer,
  });

  bool get isFreelancer => role == 'freelancer';
  bool get isClient => role == 'client';
  int? get freelancerId => freelancer?['id'];
  int? get clientId => client?['id'];

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    final u = json['user'] ?? json;
    return Utilisateur(
      id: u['id'],
      nom: u['nom'],
      email: u['email'],
      role: u['role'],
      client: u['client'],
      freelancer: u['freelancer'],
    );
  }
}

class AuthProvider extends ChangeNotifier {
  Utilisateur? _user;
  bool _loading = false;
  String? _error;

  Utilisateur? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _loading;
  String? get error => _error;
  bool get isFreelancer => _user?.isFreelancer ?? false;
  bool get isClient => _user?.isClient ?? false;

  Future<void> checkAuth() async {
    _loading = true;
    notifyListeners();

    try {
      final token = await ApiService.getToken();
      if (token != null) {
        final data = await ApiService.getMe();
        _user = Utilisateur.fromJson(data);
      }
    } catch (_) {
      _user = null;
    }

    _loading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String motDePasse) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await ApiService.login(email: email, motDePasse: motDePasse);
      await ApiService.saveToken(data['token']);
      _user = Utilisateur.fromJson(data);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String nom,
    required String email,
    required String motDePasse,
    required String role,
    String? prenom,
    String? numTel,
    String? adresse,
    String? bio,
    String? portfolio,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await ApiService.register(
        nom: nom,
        email: email,
        motDePasse: motDePasse,
        role: role,
        prenom: prenom,
        numTel: numTel,
      );

      await ApiService.saveToken(data['token']);
      _user = Utilisateur.fromJson(data);

      // If freelancer, update bio/portfolio right after register
      if (role == 'freelancer' && (bio != null || portfolio != null)) {
        await ApiService.updateFreelancerProfile(bio: bio, portfolio: portfolio);
      }

      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await ApiService.logout();
    } catch (_) {}
    await ApiService.deleteToken();
    _user = null;
    notifyListeners();
  }
}