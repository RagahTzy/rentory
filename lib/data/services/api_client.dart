import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/api_constants.dart';
import 'token_storage.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, {this.statusCode});

  bool get isUnauthorized => statusCode == 401 || statusCode == 403;
  bool get isNotFound => statusCode == 404;

  @override
  String toString() => message;
}

class ApiClient {
  static http.Client _client = http.Client();

  static set client(http.Client c) => _client = c;

  static Future<dynamic> get(String path, {Map<String, String>? query, bool auth = true}) =>
      _send('GET', path, query: query, auth: auth);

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

    return _decodeMolaResponse(response, envelope: envelope);
  }

  static dynamic _decodeMolaResponse(http.Response response, {bool envelope = false}) {
    dynamic raw;
    if (response.body.isNotEmpty) {
      try {
        raw = jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        raw = null;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (raw == null) {
        return null;
      }

      if (raw is Map<String, dynamic>) {
        final success = raw['success'] == true;
        final message = raw['message'] as String?;
        final data = raw['data'];

        if (success) {
          if (envelope) return raw;
          return data;
        } else {
          throw ApiException(message ?? 'Request gagal', statusCode: response.statusCode);
        }
      }

      return raw;
    }

    String? serverMessage;
    if (raw is Map<String, dynamic>) {
      serverMessage = raw['message'] as String?;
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
