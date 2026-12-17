// lib/data/mock/admin_mock.dart
//
// Akun admin — TAMBAHAN aplikasi (sama seperti `userId` di vendor_mock.dart
// untuk pengusaha). Semua akun hasil "Daftar" di Mola Store API berrole
// `customer` dan role-nya tidak bisa diubah dari aplikasi, jadi ID user Mola
// yang tercantum di sini diperlakukan sebagai **admin** oleh aplikasi.
//
// Cara menambah admin:
//   1. Jalankan app → "Daftar" → buat akun baru khusus admin.
//   2. Login → buka Profil → catat baris "ID Akun" (mis. 77).
//   3. Tambahkan ID itu sebagai string di bawah: '77'.
//   4. Stop app → `flutter run` lagi → login: langsung masuk Dashboard Admin.
// Jangan pakai ID yang sama dengan toko di vendor_mock.dart (admin menang).

/// ID user Mola API yang berperan admin di aplikasi.
const Set<String> adminUserIds = {
  '78', // akun admin Rentory (didaftarkan 2026-12-17)
};

/// True jika user Mola ini admin versi aplikasi.
bool isLocalAdmin(String userId) => adminUserIds.contains(userId);
