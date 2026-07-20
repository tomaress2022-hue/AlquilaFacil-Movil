import 'dart:convert';
import 'package:http/http.dart' as http;

/// Cambia esta URL si tu API está en otro lugar.
/// Ya apunta a tu API en producción (Railway).
const String kBaseUrl = 'https://alquiler.website/api';

class ApiService {
  ApiService._internal();
  static final ApiService instance = ApiService._internal();

  String? token;
  Map<String, dynamic>? currentUser;

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  bool get isAdmin => currentUser?['role'] == 'admin';
  bool get isLoggedIn => token != null;

  // ---------------------------------------------------------------
  // AUTH
  // ---------------------------------------------------------------

  Future<void> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$kBaseUrl/login'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );

    final data = jsonDecode(res.body);

    if (res.statusCode != 200) {
      throw ApiException(data['message'] ?? 'Error al iniciar sesión');
    }

    token = data['token'];
    currentUser = data['user'];
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$kBaseUrl/register'),
      headers: _headers,
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      }),
    );

    final data = jsonDecode(res.body);

    if (res.statusCode != 201) {
      final errors = data['errors'];
      final firstError = errors != null
          ? (errors.values.first as List).first
          : (data['message'] ?? 'Error al registrarse');
      throw ApiException(firstError.toString());
    }

    token = data['token'];
    currentUser = data['user'];
  }

  Future<void> logout() async {
    try {
      await http.post(Uri.parse('$kBaseUrl/logout'), headers: _headers);
    } catch (_) {
      // Si falla la petición igual cerramos sesión localmente.
    }
    token = null;
    currentUser = null;
  }

  // ---------------------------------------------------------------
  // CATALOGO
  // ---------------------------------------------------------------

  Future<List<dynamic>> getEquipment({String? categoryId, String? search}) async {
    final params = <String, String>{};
    if (categoryId != null) params['category_id'] = categoryId;
    if (search != null && search.isNotEmpty) params['search'] = search;

    final uri = Uri.parse('$kBaseUrl/equipment').replace(queryParameters: params);
    final res = await http.get(uri, headers: _headers);
    _throwIfError(res);
    return jsonDecode(res.body)['data'];
  }

  Future<List<dynamic>> getCategories() async {
    final res = await http.get(Uri.parse('$kBaseUrl/categories'), headers: _headers);
    _throwIfError(res);
    return jsonDecode(res.body)['data'];
  }

  // ---------------------------------------------------------------
  // ALQUILERES (CLIENTE)
  // ---------------------------------------------------------------

  Future<List<dynamic>> getMyRentals() async {
    final res = await http.get(Uri.parse('$kBaseUrl/rentals'), headers: _headers);
    _throwIfError(res);
    return jsonDecode(res.body)['data'];
  }

  Future<void> createRental({
    required String startDate,
    required String endDate,
    required List<int> equipmentIds,
    String? notes,
  }) async {
    final res = await http.post(
      Uri.parse('$kBaseUrl/rentals'),
      headers: _headers,
      body: jsonEncode({
        'start_date': startDate,
        'end_date': endDate,
        'equipment_ids': equipmentIds,
        'notes': notes,
      }),
    );
    _throwIfError(res, successCode: 201);
  }

  Future<void> cancelRental(int rentalId) async {
    final res = await http.patch(
      Uri.parse('$kBaseUrl/rentals/$rentalId/cancel'),
      headers: _headers,
    );
    _throwIfError(res);
  }

  // ---------------------------------------------------------------
  // ADMIN
  // ---------------------------------------------------------------

  Future<Map<String, dynamic>> getAdminDashboard() async {
    final res = await http.get(Uri.parse('$kBaseUrl/admin/dashboard'), headers: _headers);
    _throwIfError(res);
    return jsonDecode(res.body);
  }

  Future<List<dynamic>> getAdminRentals({String? status}) async {
    final params = <String, String>{};
    if (status != null) params['status'] = status;
    final uri = Uri.parse('$kBaseUrl/admin/rentals').replace(queryParameters: params);
    final res = await http.get(uri, headers: _headers);
    _throwIfError(res);
    return jsonDecode(res.body)['data'];
  }

  Future<void> approveRental(int rentalId) async {
    final res = await http.patch(
      Uri.parse('$kBaseUrl/admin/rentals/$rentalId/approve'),
      headers: _headers,
    );
    _throwIfError(res);
  }

  Future<void> returnRental(int rentalId) async {
    final res = await http.patch(
      Uri.parse('$kBaseUrl/admin/rentals/$rentalId/return'),
      headers: _headers,
    );
    _throwIfError(res);
  }

  // ---------------------------------------------------------------
  void _throwIfError(http.Response res, {int successCode = 200}) {
    if (res.statusCode != successCode) {
      final data = jsonDecode(res.body);
      throw ApiException(data['message'] ?? 'Error inesperado (${res.statusCode})');
    }
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}
