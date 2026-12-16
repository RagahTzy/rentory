// lib/data/services/api_client.dart
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/api_constants.dart';
import 'token_storage.dart';

/// Error dari API, dengan pesan yang siap ditampilkan ke pengguna.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, {this.statusCode});

  bool get isUnauthorized => statusCode == 401 || statusCode == 403;
  bool get isNotFound => statusCode == 404;

  @override
  String toString() => message;
}

/// Pembungkus `package:http` untuk Mola Store API:
/// - Menyisipkan header `api-key` di SEMUA request
/// - Menyisipkan `Authorization: Bearer {token}` untuk endpoint privat
/// - Menangani response wrapper `{success, message, data}` — mengembalikan `data` langsung
/// - Memetakan error HTTP ke `ApiException`
class ApiClient {
  static http.Client _client = http.Client();

  /// Untuk test: ganti client dengan `MockClient`.
  static set client(http.Client c) => _client = c;

  static Future<dynamic> get(String path, {Map<String, String>? query, bool auth = true}) =>
      _send('GET', path, query: query, auth: auth);

  /// GET untuk endpoint berhalaman (list produk, kategori).
  /// Mola mengirim `{success, message, data: [...], pagination: {...}}` —
  /// `pagination` ada DI LUAR `data`, jadi `get()` (yang hanya mengembalikan
  /// `data`) membuangnya. Method ini mengembalikan seluruh body.
  static Future<Map<String, dynamic>> getPage(String path, {Map<String, String>? query, bool auth = true}) async {
    final body = await _send('GET', path, query: query, auth: auth, envelope: true);
    return body is Map<String, dynamic> ? body : {'data': body};
  }

  static Future<dynamic> post(String path, {Object? body, bool auth = true}) =>
      _send('POST', path, body: body, auth: auth);

  static Future<dynamic> put(String path, {Object? body, bool auth = true}) =>
      _send('PUT', path, body: body, auth: auth);

  static Future<dynamic> delete(String path, {bool auth = true}) =>
      _send('DELETE', path, auth: auth);

  /// Khusus upload file (multipart/form-data) — jangan set Content-Type JSON.
  static Future<dynamic> postMultipart(
    String path, {
    required Map<String, String> fields,
    required List<http.MultipartFile> files,
    bool auth = true,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$path');
    final headers = <String, String>{
      'Accept': 'application/json',
      'api-key': ApiConstants.apiKey,
    };

    if (auth) {
      final token = await TokenStorage.getAccessToken();
      if (token == null) {
        throw const ApiException('Sesi berakhir, silakan login kembali', statusCode: 401);
      }
      headers['Authorization'] = 'Bearer $token';
    }

    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll(headers)
      ..fields.addAll(fields)
      ..files.addAll(files);

    final http.Response response;
    try {
      final streamed = await _client.send(request).timeout(ApiConstants.timeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw const ApiException('Koneksi timeout, periksa jaringan Anda');
    } on http.ClientException {
      throw const ApiException('Tidak dapat terhubung ke server, periksa koneksi internet Anda');
    }

    return _decodeMolaResponse(response);
  }

  static Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    bool auth = true,
    bool envelope = false,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$path').replace(queryParameters: query);
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'api-key': ApiConstants.apiKey,
    };

    if (auth) {
      final token = await TokenStorage.getAccessToken();
      if (token == null) {
        throw const ApiException('Sesi berakhir, silakan login kembali', statusCode: 401);
      }
      headers['Authorization'] = 'Bearer $token';
    }

    final request = http.Request(method, uri)..headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);

    final http.Response response;
    try {
      final streamed = await _client.send(request).timeout(ApiConstants.timeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw const ApiException('Koneksi timeout, periksa jaringan Anda');
    } on http.ClientException {
      throw const ApiException('Tidak dapat terhubung ke server, periksa koneksi internet Anda');
    }

    // Mola API tidak punya refresh token endpoint.
    // Jika 401, langsung lempar error — caller handle logout.
    return _decodeMolaResponse(response, envelope: envelope);
  }

  /// Decode response Mola API: `{success: bool, message: String, data: dynamic}`.
  /// Sukses: kembalikan `data` (atau seluruh body jika [envelope]).
  /// Gagal: lempar `ApiException` dengan `message` dari server.
  static dynamic _decodeMolaResponse(http.Response response, {bool envelope = false}) {
    dynamic raw;
    if (response.body.isNotEmpty) {
      try {
        raw = jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        raw = null;
      }
    }

    // HTTP 2xx tapi response body kosong / bukan JSON valid
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (raw == null) {
        // Beberapa endpoint (logout, delete) bisa return body kosong
        return null;
      }

      // Response wrapper Mola: {success, message, data}
      if (raw is Map<String, dynamic>) {
        final success = raw['success'] == true;
        final message = raw['message'] as String?;
        final data = raw['data'];

        if (success) {
          if (envelope) return raw;
          return data; // Kembalikan data langsung (bisa null, Map, List, dll)
        } else {
          throw ApiException(message ?? 'Request gagal', statusCode: response.statusCode);
        }
      }

      // Fallback: response tidak pakai wrapper (seharusnya tidak terjadi di Mola API)
      return raw;
    }

    // HTTP error (4xx, 5xx)
    String? serverMessage;
    if (raw is Map<String, dynamic>) {
      serverMessage = raw['message'] as String?;
      // Beberapa error mungkin tidak pakai wrapper, coba ambil 'error' atau 'errors'
      serverMessage ??= raw['error'] as String?;
      if (raw['errors'] is Map) {
        final errors = raw['errors'] as Map;
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          serverMessage = firstError.first.toString();
        }
      }
    }

    throw ApiException(
      serverMessage ?? 'Request gagal (HTTP ${response.statusCode})',
      statusCode: response.statusCode,
    );
  }
}
