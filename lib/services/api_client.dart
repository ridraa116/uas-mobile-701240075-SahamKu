import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// Kesalahan yang pesannya boleh ditampilkan ke pengguna.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Satu pintu untuk semua permintaan ke API PHP.
Future<Map<String, dynamic>> apiRequest(
  String method,
  String path, {
  Map<String, dynamic>? body,
  String? token,
}) async {
  try {
    final request = http.Request(method, Uri.parse('$apiBaseUrl/$path'));
    request.headers['Content-Type'] = 'application/json';
    if (token != null) request.headers['X-Token'] = token;
    if (body != null) request.body = jsonEncode(body);

    final client = http.Client();
    try {
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode >= 300) {
        throw ApiException(data['message'] as String);
      }
      return data;
    } finally {
      client.close();
    }
  } on ApiException {
    rethrow;
  } on TimeoutException {
    throw const ApiException('Server tidak merespons. Periksa Wi-Fi dan XAMPP.');
  } on FormatException {
    throw const ApiException('Jawaban server tidak valid. Periksa alamat API.');
  } catch (_) {
    throw const ApiException('Tidak bisa terhubung ke server.');
  }
}
