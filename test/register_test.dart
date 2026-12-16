import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rentory/data/services/api_client.dart';
import 'package:rentory/data/services/auth_service.dart';
import 'package:rentory/data/services/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _ok(Object? data) => http.Response(
      jsonEncode({'success': true, 'message': 'ok', 'data': data}),
      200,
      headers: {'content-type': 'application/json'},
    );

const _user = {'id': 21, 'name': 'Akun Baru', 'email': 'baru@rentory.test', 'phone': '081234567890', 'role': 'customer'};

/// Server tiruan Mola: /register → [registerData], /login → token,
/// /profile → user dengan "profile": null (akun baru, profil belum diisi).
MockClient _server(Object? registerData, List<String> calls) => MockClient((req) async {
      calls.add('${req.method} ${req.url.path}');
      return switch (req.url.path) {
        '/api/register' => _ok(registerData),
        '/api/login' => _ok({'user': _user, 'token': '21|dari-login', 'token_type': 'Bearer'}),
        '/api/profile' => _ok({'user': _user, 'profile': null}),
        _ => http.Response('{}', 404),
      };
    });

Future<AuthSession> _register() => AuthService.register(
      name: 'Akun Baru',
      email: 'baru@rentory.test',
      phone: '081234567890',
      password: 'rahasia123',
      passwordConfirmation: 'rahasia123',
    );

void main() {
  late Directory hiveDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    // Role ditentukan dari toko milik user → VendorService membuka Hive.
    hiveDir = await Directory.systemTemp.createTemp('rentory_register_test');
    Hive.init(hiveDir.path);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await Hive.close();
    await hiveDir.delete(recursive: true);
  });

  test('register: profil null (akun baru) tidak crash', () async {
    final calls = <String>[];
    ApiClient.client = _server({'user': _user, 'token': '21|dari-register', 'token_type': 'Bearer'}, calls);

    final session = await _register();

    expect(session.user.id, '21');
    expect(session.user.nama, 'Akun Baru'); // fallback ke user.name
    expect(session.user.role, 'penyewa');
    expect(session.profileApi, isNull);
    expect(await TokenStorage.getAccessToken(), '21|dari-register');
    expect(calls, ['POST /api/register', 'GET /api/profile']);
  });

  test('register: respons tanpa token → otomatis login', () async {
    final calls = <String>[];
    ApiClient.client = _server({'user': _user}, calls);

    final session = await _register();

    expect(session.user.id, '21');
    expect(await TokenStorage.getAccessToken(), '21|dari-login');
    expect(calls, ['POST /api/register', 'POST /api/login', 'GET /api/profile']);
  });

  test('register: respons tanpa data sama sekali → otomatis login', () async {
    final calls = <String>[];
    ApiClient.client = _server(null, calls);

    final session = await _register();
    expect(session.user.email, 'baru@rentory.test');
    expect(calls, contains('POST /api/login'));
  });
}
