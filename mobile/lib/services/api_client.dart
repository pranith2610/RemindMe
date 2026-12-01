import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/storage/secure_storage.dart';

class ApiException implements Exception {
  ApiException(this.statusCode, this.message, {this.details});
  final int statusCode;
  final String message;
  final Map<String, dynamic>? details;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  ApiClient({
    required SecureSessionStorage storage,
    String? baseUrl,
    http.Client? client,
  })  : _storage = storage,
        _baseUrl = baseUrl ??
            const String.fromEnvironment(
              'REMINDME_API_URL',
              defaultValue: 'http://10.0.2.2:4000/api/v1',
            ),
        _client = client ?? http.Client();

  final SecureSessionStorage _storage;
  final String _baseUrl;
  final http.Client _client;

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = true,
  }) async {
    return _send('POST', path, body: body, authenticated: authenticated);
  }

  Future<Map<String, dynamic>> patch(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = true,
  }) async {
    return _send('PATCH', path, body: body, authenticated: authenticated);
  }

  Future<Map<String, dynamic>> get(
    String path, {
    bool authenticated = true,
  }) async {
    return _send('GET', path, authenticated: authenticated);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    required bool authenticated,
  }) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (authenticated) {
      final token = await _storage.getAccessToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    final uri = Uri.parse('$_baseUrl$path');
    late http.Response response;
    if (method == 'GET') {
      response = await _client.get(uri, headers: headers);
    } else if (method == 'PATCH') {
      response = await _client.patch(uri, headers: headers, body: jsonEncode(body ?? {}));
    } else {
      response = await _client.post(uri, headers: headers, body: jsonEncode(body ?? {}));
    }

    final decoded = response.body.isNotEmpty
        ? jsonDecode(response.body) as Map<String, dynamic>
        : <String, dynamic>{};

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    throw ApiException(
      response.statusCode,
      (decoded['error'] as String?) ?? 'Request failed',
      details: decoded['details'] as Map<String, dynamic>?,
    );
  }
}
