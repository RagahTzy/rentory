import 'package:flutter_test/flutter_test.dart';
import 'package:rentory/core/auth/auth_state.dart';
import 'package:rentory/core/routing/app_router.dart';
import 'package:rentory/data/models/user.dart';

User _user({required String role, String status = 'aktif'}) => User(
      id: 'usr_test',
      email: 'test@rentory.com',
      nama: 'Test',
      noHp: '0800',
      role: role,
      isVerified: status == 'aktif',
      status: status,
    );

/// Ikuti rantai redirect sampai berhenti; gagal jika berputar (loop).
String _resolve(AuthState auth, String location) {
  final visited = <String>{location};
  var current = location;
  while (true) {
    final next = authRedirect(auth, current);
    if (next == null) return current;
    expect(visited.add(next), isTrue, reason: 'Redirect loop: $visited -> $next');
    current = next;
  }
}

void main() {
  final penyewa = Authenticated(_user(role: 'penyewa'));
  final admin = Authenticated(_user(role: 'admin'));
  final vendorAktif = Authenticated(_user(role: 'pengusaha'));
  final vendorPending = Authenticated(_user(role: 'pengusaha', status: 'menunggu_verifikasi'));

  const locations = [
    '/splash',
    '/auth/login',
    '/auth/forgot-password',
    '/auth/vendor-register',
    '/home',
    '/product/121',
    '/vendor/dashboard',
    '/vendor/pending',
    '/vendor/products',
    '/vendor/store-profile',
    '/admin/dashboard',
    '/admin/disputes',
  ];

  test('tidak ada redirect loop untuk semua kombinasi role x halaman', () {
    for (final auth in [const Unauthenticated(), penyewa, admin, vendorAktif, vendorPending]) {
      for (final loc in locations) {
        _resolve(auth, loc);
      }
    }
  });

  test('belum login diarahkan ke /auth/login (kecuali splash & auth)', () {
    expect(_resolve(const Unauthenticated(), '/home'), '/auth/login');
    expect(_resolve(const Unauthenticated(), '/vendor/dashboard'), '/auth/login');
    expect(_resolve(const Unauthenticated(), '/splash'), '/splash');
    expect(_resolve(const Unauthenticated(), '/auth/forgot-password'), '/auth/forgot-password');
  });

  test('sudah login & buka halaman auth -> halaman awal sesuai role', () {
    expect(_resolve(penyewa, '/auth/login'), '/home');
    expect(_resolve(admin, '/auth/login'), '/admin/dashboard');
    expect(_resolve(vendorAktif, '/auth/login'), '/vendor/dashboard');
    expect(_resolve(vendorPending, '/auth/login'), '/vendor/pending');
  });

  test('vendor belum terverifikasi tertahan di /vendor/pending', () {
    expect(_resolve(vendorPending, '/vendor/pending'), '/vendor/pending');
    expect(_resolve(vendorPending, '/vendor/dashboard'), '/vendor/pending');
    expect(_resolve(vendorPending, '/vendor/products'), '/vendor/pending');
  });

  test('vendor aktif tidak bisa membuka /vendor/pending', () {
    expect(_resolve(vendorAktif, '/vendor/pending'), '/vendor/dashboard');
    expect(_resolve(vendorAktif, '/vendor/products'), '/vendor/products');
  });

  test('daftar toko: hanya penyewa yang sudah login', () {
    expect(_resolve(penyewa, '/auth/vendor-register'), '/auth/vendor-register');
    expect(_resolve(const Unauthenticated(), '/auth/vendor-register'), '/auth/login');
    expect(_resolve(vendorAktif, '/auth/vendor-register'), '/vendor/dashboard');
    expect(_resolve(vendorPending, '/auth/vendor-register'), '/vendor/pending');
    expect(_resolve(admin, '/auth/vendor-register'), '/admin/dashboard');
  });

  test('profil toko: hanya pengusaha terverifikasi', () {
    expect(_resolve(vendorAktif, '/vendor/store-profile'), '/vendor/store-profile');
    expect(_resolve(vendorPending, '/vendor/store-profile'), '/vendor/pending');
    expect(_resolve(penyewa, '/vendor/store-profile'), '/home');
  });

  test('guard role: penyewa tidak bisa ke vendor/admin, vendor tidak bisa ke admin', () {
    expect(_resolve(penyewa, '/vendor/dashboard'), '/home');
    expect(_resolve(penyewa, '/vendor/pending'), '/home');
    expect(_resolve(penyewa, '/admin/dashboard'), '/home');
    expect(_resolve(vendorAktif, '/admin/dashboard'), '/vendor/dashboard');
    expect(_resolve(admin, '/admin/disputes'), '/admin/disputes');
  });
}
