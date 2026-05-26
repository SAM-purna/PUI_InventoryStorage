import 'dart:convert';
import 'package:http/http.dart' as http;
import 'constants.dart';
import 'storage_service.dart';

class ApiService {
  // ─── Headers ──────────────────────────────────────────
  static Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = {'Content-Type': 'application/json'};
    if (auth) {
      final token = await StorageService.getAccessToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // ─── GET ──────────────────────────────────────────────
  static Future<dynamic> get(String endpoint,
      {Map<String, String>? params}) async {
    var uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
    if (params != null) uri = uri.replace(queryParameters: params);
    final res = await http.get(uri, headers: await _headers());
    return _handle(res);
  }

  // ─── POST ─────────────────────────────────────────────
  static Future<dynamic> post(String endpoint, Map<String, dynamic> body,
      {bool auth = true}) async {
    final res = await http.post(
      Uri.parse('${AppConstants.baseUrl}$endpoint'),
      headers: await _headers(auth: auth),
      body: jsonEncode(body),
    );
    return _handle(res);
  }

  // ─── PUT ──────────────────────────────────────────────
  static Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    final res = await http.put(
      Uri.parse('${AppConstants.baseUrl}$endpoint'),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _handle(res);
  }

  // ─── DELETE ───────────────────────────────────────────
  static Future<dynamic> delete(String endpoint) async {
    final res = await http.delete(
      Uri.parse('${AppConstants.baseUrl}$endpoint'),
      headers: await _headers(),
    );
    return _handle(res);
  }

  // ─── Response Handler ─────────────────────────────────
  static dynamic _handle(http.Response res) {
    final body = jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    final msg = body['error'] ?? body['message'] ?? 'Terjadi kesalahan';
    throw ApiException(msg, res.statusCode);
  }

  // ─── Auth ─────────────────────────────────────────────
  static Future<Map<String, dynamic>> login(String email, String password) async {
    return await post(AppConstants.loginEndpoint, {
      'email': email,
      'password': password,
    }, auth: false);
  }

  static Future<void> logout() async {
    try {
      final refresh = await StorageService.getRefreshToken();
      await post(AppConstants.logoutEndpoint, {'refreshToken': refresh ?? ''});
    } catch (_) {}
    await StorageService.clearAll();
  }

  // ─── Items ────────────────────────────────────────────
  static Future<List<dynamic>> getItems({Map<String, String>? params}) async =>
      await get(AppConstants.itemsEndpoint, params: params);

  static Future<List<dynamic>> getLowStock() async =>
      await get(AppConstants.lowStockEndpoint);

  static Future<dynamic> createItem(Map<String, dynamic> data) async =>
      await post(AppConstants.itemsEndpoint, data);

  static Future<dynamic> updateItem(int id, Map<String, dynamic> data) async =>
      await put('${AppConstants.itemsEndpoint}/$id', data);

  static Future<dynamic> deleteItem(int id) async =>
      await delete('${AppConstants.itemsEndpoint}/$id');

  // ─── Categories ───────────────────────────────────────
  static Future<List<dynamic>> getCategories() async =>
      await get(AppConstants.categoriesEndpoint);

  static Future<dynamic> createCategory(String name) async =>
      await post(AppConstants.categoriesEndpoint, {'name': name});

  static Future<dynamic> updateCategory(int id, String name) async =>
      await put('${AppConstants.categoriesEndpoint}/$id', {'name': name});

  static Future<dynamic> deleteCategory(int id) async =>
      await delete('${AppConstants.categoriesEndpoint}/$id');

  // ─── Suppliers ────────────────────────────────────────
  static Future<List<dynamic>> getSuppliers() async =>
      await get(AppConstants.suppliersEndpoint);

  static Future<dynamic> createSupplier(Map<String, dynamic> data) async =>
      await post(AppConstants.suppliersEndpoint, data);

  static Future<dynamic> updateSupplier(int id, Map<String, dynamic> data) async =>
      await put('${AppConstants.suppliersEndpoint}/$id', data);

  static Future<dynamic> deleteSupplier(int id) async =>
      await delete('${AppConstants.suppliersEndpoint}/$id');

  // ─── Transactions ─────────────────────────────────────
  static Future<List<dynamic>> getTransactions({Map<String, String>? params}) async =>
      await get(AppConstants.transactionsEndpoint, params: params);

  static Future<dynamic> createTransaction(Map<String, dynamic> data) async =>
      await post(AppConstants.transactionsEndpoint, data);
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}
