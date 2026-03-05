// lib/services/api_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // ── BASE URL ─────────────────────────────────────────────────────────
  // Android emulator: use 10.0.2.2 (maps to your PC's localhost)
  // Physical device: use your PC's WiFi IP like 192.168.1.x
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // ── TOKEN HELPERS ────────────────────────────────────────────────────
  // Save the token after login (persists between app restarts)
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // Read the saved token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Delete the token on logout
  static Future<void> deleteToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  // ── HEADERS ─────────────────────────────────────────────────────────
  // Headers WITHOUT token (for login, register)
  static Map<String, String> get publicHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Headers WITH token (for protected routes)
  static Future<Map<String, String>> get authHeaders async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ══════════════════════════════════════════════════════════════════════
  // AUTH ENDPOINTS
  // ══════════════════════════════════════════════════════════════════════

  // POST /api/register
  static Future<Map<String, dynamic>> register({
    required String nom,
    required String email,
    required String motDePasse,
    required String role,
    String? prenom,
    String? numTel,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: publicHeaders,
      body: jsonEncode({
        'nom': nom,
        'email': email,
        'mot_de_passe': motDePasse,
        'role': role,
        if (prenom != null) 'prenom': prenom,
        if (numTel != null) 'num_tel': numTel,
      }),
    );
    return _handleResponse(response);
  }

  // POST /api/login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String motDePasse,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: publicHeaders,
      body: jsonEncode({
        'email': email,
        'mot_de_passe': motDePasse,
      }),
    );
    return _handleResponse(response);
  }

  // POST /api/logout
  static Future<Map<String, dynamic>> logout() async {
    final response = await http.post(
      Uri.parse('$baseUrl/logout'),
      headers: await authHeaders,
    );
    await deleteToken();
    return _handleResponse(response);
  }

  // GET /api/me
  static Future<Map<String, dynamic>> getMe() async {
    final response = await http.get(
      Uri.parse('$baseUrl/me'),
      headers: await authHeaders,
    );
    return _handleResponse(response);
  }

  // ══════════════════════════════════════════════════════════════════════
  // FREELANCER ENDPOINTS
  // ══════════════════════════════════════════════════════════════════════

  // GET /api/freelancers?page=1
  static Future<Map<String, dynamic>> getFreelancers({int page = 1}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/freelancers?page=$page'),
      headers: publicHeaders,
    );
    return _handleResponse(response);
  }

  // GET /api/freelancers/{id}
  static Future<Map<String, dynamic>> getFreelancer(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/freelancers/$id'),
      headers: publicHeaders,
    );
    return _handleResponse(response);
  }

  // PUT /api/freelancers/profile
  static Future<Map<String, dynamic>> updateFreelancerProfile({
    String? bio,
    String? portfolio,
    String? nom,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/freelancers/profile'),
      headers: await authHeaders,
      body: jsonEncode({
        if (bio != null) 'bio': bio,
        if (portfolio != null) 'portfolio': portfolio,
        if (nom != null) 'nom': nom,
      }),
    );
    return _handleResponse(response);
  }

  // POST /api/freelancers/photo --- multipart file upload
  static Future<Map<String, dynamic>> uploadPhoto(File imageFile) async {
    final token = await getToken();
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/freelancers/photo'),
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';

    request.files.add(await http.MultipartFile.fromPath('photo', imageFile.path));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return _handleResponse(response);
  }

  // ══════════════════════════════════════════════════════════════════════
  // DEMANDE ENDPOINTS
  // ══════════════════════════════════════════════════════════════════════

  // GET /api/demandes?page=1
  static Future<Map<String, dynamic>> getDemandes({int page = 1}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/demandes?page=$page'),
      headers: publicHeaders,
    );
    return _handleResponse(response);
  }

  // GET /api/demandes/{id}
  static Future<Map<String, dynamic>> getDemande(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/demandes/$id'),
      headers: publicHeaders,
    );
    return _handleResponse(response);
  }

  // POST /api/demandes
  static Future<Map<String, dynamic>> createDemande({
    required String description,
    double? budget,
    String? deadline,
    String? dateExpiration,  // ← ADDED THIS PARAMETER
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/demandes'),
      headers: await authHeaders,
      body: jsonEncode({
        'description': description,
        if (budget != null) 'budget': budget,
        if (deadline != null) 'deadline': deadline,
        if (dateExpiration != null) 'date_expiration': dateExpiration,  // ← ADDED THIS LINE
      }),
    );
    return _handleResponse(response);
  }

  // ══════════════════════════════════════════════════════════════════════
  // PROPOSITION ENDPOINTS
  // ══════════════════════════════════════════════════════════════════════

  // POST /api/propositions --- freelancer applies
  static Future<Map<String, dynamic>> createProposition({
    required int demandeId,
    String? message,
    double? prixPropose,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/propositions'),
      headers: await authHeaders,
      body: jsonEncode({
        'demande_id': demandeId,
        if (message != null) 'message': message,
        if (prixPropose != null) 'prix_propose': prixPropose,
      }),
    );
    return _handleResponse(response);
  }

  // POST /api/propositions/{id}/accept --- client accepts
  static Future<Map<String, dynamic>> acceptProposition(int id) async {
    final response = await http.post(
      Uri.parse('$baseUrl/propositions/$id/accept'),
      headers: await authHeaders,
    );
    return _handleResponse(response);
  }

  // GET /api/propositions/my --- freelancer's own applications
  static Future<List<dynamic>> getMyPropositions() async {
    final response = await http.get(
      Uri.parse('$baseUrl/propositions/my'),
      headers: await authHeaders,
    );
    final data = _handleResponse(response);
    return data as List<dynamic>;
  }

  // ══════════════════════════════════════════════════════════════════════
  // EVALUATION ENDPOINTS
  // ══════════════════════════════════════════════════════════════════════

  // POST /api/evaluations
  static Future<Map<String, dynamic>> createEvaluation({
    required int freelancerId,
    required int note,
    String? commentaire,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/evaluations'),
      headers: await authHeaders,
      body: jsonEncode({
        'freelancer_id': freelancerId,
        'note': note,
        if (commentaire != null) 'commentaire': commentaire,
      }),
    );
    return _handleResponse(response);
  }

  // GET /api/evaluations/freelancer/{id}
  static Future<List<dynamic>> getFreelancerEvaluations(int freelancerId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/evaluations/freelancer/$freelancerId'),
      headers: publicHeaders,
    );
    return jsonDecode(response.body) as List<dynamic>;
  }

  // ══════════════════════════════════════════════════════════════════════
  // RESPONSE HANDLER
  // ══════════════════════════════════════════════════════════════════════
  static Map<String, dynamic> _handleResponse(http.Response response) {
    final body = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    final message = body['message'] ?? 'Une erreur est survenue';
    throw ApiException(message, response.statusCode, body['errors']);
  }
}

// ── CUSTOM EXCEPTION CLASS ───────────────────────────────
class ApiException implements Exception {
  final String message;
  final int statusCode;
  final Map<String, dynamic>? errors;

  ApiException(this.message, this.statusCode, this.errors);

  @override
  String toString() => message;

  String? fieldError(String field) {
    if (errors == null) return null;
    final fieldErrors = errors![field];
    if (fieldErrors is List && fieldErrors.isNotEmpty) {
      return fieldErrors.first.toString();
    }
    return null;
  }
}