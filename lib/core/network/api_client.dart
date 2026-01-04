import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ApiClient {
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Future<dynamic> post(
    String url, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      debugPrint('POST Request to: $url');
      debugPrint('Body: $body');

      final response = await _client.post(
        Uri.parse(url),
        body: jsonEncode(body),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          ...?headers,
        },
      );

      debugPrint('Response Status: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      return _handleResponse(response);
    } catch (e) {
      debugPrint('Error in POST: $e');
      rethrow;
    }
  }

  Future<dynamic> get(String url, {Map<String, String>? headers}) async {
    try {
      debugPrint('GET Request to: $url');
      debugPrint('Headers: $headers');

      final response = await _client.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          ...?headers,
        },
      );

      debugPrint('Response Status: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      return _handleResponse(response);
    } catch (e) {
      debugPrint('Error in GET: $e');
      rethrow;
    }
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return {};
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      throw Exception('Credenciales incorrectas o sesión expirada (401)');
    } else if (response.statusCode == 400) {
      // Intentar extraer mensaje de error del backend si existe
      try {
        final body = jsonDecode(response.body);
        if (body is Map && body.containsKey('message')) {
          throw Exception(body['message']);
        }
      } catch (_) {}
      throw Exception('Solicitud incorrecta (400)');
    } else {
      throw Exception('Error del servidor: ${response.statusCode}');
    }
  }
}
