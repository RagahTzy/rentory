# PROGRESS.md — Status Rentory v2

> Terakhir diperbarui: **2026-12-17** (branch `ragah`, setelah "selesaikan semua phase")
> Log harian per tugas ada di `LOGS.md`. File ini = gambaran besar: apa yang sudah, apa yang belum, apa yang menghalangi.

---

## 1. Langkah manual yang WAJIB dilakukan dulu (belum ada akun)

Belum ada satu pun akun Mola API untuk Rentory. `test_accounts.json` (commit `5096ae1`) adalah hasil
percobaan register lewat script, tapi **semua 6 respons berupa halaman HTML anti-bot
("One moment, please...")**, bukan JSON akun → tidak ada akun yang terbentuk, tidak ada ID.
API-nya sendiri normal (dicek 2026-12-16: `GET /products` & `/categories` → 200 JSON), jadi
register lewat **aplikasi** seharusnya jalan.

> **Cara kerja role di proyek ini:** Mola API tidak punya role "pemilik toko" — SEMUA akun hasil
> Daftar berrole `customer` → di aplikasi jadi **penyewa**. Akun baru menjadi **pengusaha** karena
> ID-nya ditautkan ke sebuah toko (`AuthService.userFromMola` → `VendorService.findByUserId`):
> lewat `userId` di `vendor_mock.dart` (cara A, dipakai di tabel ini) atau lewat tombol
> "Daftar Toko Sekarang" di Profil (cara B: toko tersimpan di Hive *browser/HP itu saja*, status
> *menunggu* sampai admin menyetujui di Verifikasi Toko; lalu tombol **Cek Status**).
> Satu akun = satu toko. Pakai akun **terpisah** untuk toko supaya akun penyewa tetap bisa dipakai tes booking.

| # | Langkah | Hasil |
|---|---------|-------|
| 1 | `flutter run` → layar Login → **Daftar** | |
| 2 | Daftar akun biasa **baru** (email berbeda) untuk tiap toko di `vendor_mock.dart`: Sewa Kamera Jaya (`vnd_001`), Tenda & Outdoor (`vnd_002`), TechRent (`vnd_003`, status *menunggu*), Roda Bebas (`vnd_004`). Awalnya akun ini penyewa — itu normal. Minimal 1 akun (vnd_001) sudah cukup untuk mulai | 1–4 akun |
| 3 | Buat 1 akun penyewa biasa untuk tes booking | 1 akun |
| 4 | Logout → login ulang tiap akun (**cek akun benar-benar tersimpan di Mola API**) → Profil → catat **ID Akun** | ID mis. `14`, `15`, … |
| 5 | Isi `userId` di `lib/data/mock/vendor_mock.dart` dengan ID tadi (string, mis. `'14'`) → hot restart | |
| 6 | Login akun toko → harus masuk **Dashboard Toko** → ikon ⚙ → **Profil Toko** | P0 selesai |

Catatan:
- Simpan password akun di tempat pribadi, **jangan** di-commit ke repo.
- Admin: daftar akun biasa, lalu masukkan ID-nya ke `lib/data/mock/admin_mock.dart` (`adminUserIds`), sama seperti `userId` toko. Role di API tetap `customer`, jadi CRUD `/products` & `/categories` (butuh admin API) tetap ditolak server.
- `booking_mock.dart` memakai `userId: '16'` sebagai penyewa contoh. Setelah tahu ID akun penyewa,
  data contoh itu baru muncul jika ID-nya cocok (atau ganti `'16'` di mock).
- Kalau langkah 4 gagal login (akun tidak tersimpan), berarti API tidak menyimpan register →
  minta akun ke pengelola API.
- **Akun yang sempat kena error saat Daftar** (`TypeError: Null is not a subtype of Map...`,
  sebelum fix 2026-12-16) kemungkinan **sudah terbuat** di server. Untuk email itu coba **Masuk**
  dulu; daftar ulang hanya jika login bilang email/password salah.
- Setelah tarik perubahan model (`api_models.dart`), **stop lalu `flutter run` ulang**, bukan hot reload.

### Status langkah (isi sambil jalan)

| Akun | Untuk | ID Akun | Status |
|------|-------|---------|--------|
| Akun pertama (penguji) | penyewa | (lihat Profil) | ✅ Tersimpan di server — bisa Masuk (2026-12-16). Dipakai sebagai akun penyewa |
| Toko `vnd_001` Sewa Kamera Jaya | pengusaha | `72` | ✅ diisi di vendor_mock (2026-12-17) |
| Toko `vnd_002` Tenda & Outdoor | pengusaha | `73` | ✅ diisi di vendor_mock (2026-12-17) |
| Toko `vnd_003` TechRent | pengusaha (menunggu) | `75` | ✅ diisi — tertahan di /vendor/pending (wajar) |
| Toko `vnd_004` Roda Bebas | pengusaha | `76` | ✅ login → Dashboard Toko berhasil (2026-12-17) |
| Penyewa | penyewa | – | ✅ pakai akun pertama di atas |
| Admin Rentory | admin (lokal) | `78` | ✅ diisi di `admin_mock.dart` (2026-12-17); di API tetap `customer` |

---

## 2. Validasi catatan progres dari teman (Hermes Agent)

Secara umum **valid**: semua baris yang dirujuk (`'16'` hardcoded, `vendorId: ''`, TODO PDF/share,
`verifiedBy: 'admin'`, route typo, placeholder screens) cocok dengan kode. Koreksi/tambahan:

| Catatan | Kenyataan di kode |
|---------|-------------------|
| `VendorBookingsScreen` "kosong" | Yang di-route (`vendor/vendor_bookings_screen.dart`) memang placeholder, tapi ada **versi lain 306 baris** di `vendor/bookings/` yang tidak di-route |
| `vendor_products_screen.dart:106` | Baris itu ada di `vendor/products/` (tidak di-route). Yang di-route = placeholder 27 baris |
| `VendorPaymentsScreen` "kosong" | Ada `vendor/payments/vendor_payments_screen.dart` (452 baris) tidak di-route, dan **berisi 16 error compile** (semua error `flutter analyze` berasal dari file ini) |
| `StoreProfileScreen` placeholder | Benar; ada juga draf di `vendor/store_profile/` yang buggy → **sudah diganti & dihapus** (2026-12-16) |
| Tidak disebut | `EditProfileScreen` & `SwitchRoleScreen` juga masih placeholder |
| Tidak disebut | `VendorRegisterScreen` tidak bisa dibuka user yang login & simpan ke Hive selalu gagal → **sudah diperbaiki** |
| Tidak disebut | Layar Daftar (penyewa) selalu error "Session not found" setelah register sukses → **sudah diperbaiki** |
| Tidak disebut | Daftar & Login akun **baru** crash `TypeError: Null is not a subtype of Map<String, dynamic>` karena akun baru belum punya profil (`"profile": null`) tapi model mewajibkannya → **sudah diperbaiki** (profil opsional + login otomatis jika /register tanpa token; `test/register_test.dart`) |
| Tidak disebut | Beranda crash `TypeError: JSArray is not a subtype of Map` setelah login: respons asli `/products` beda dari dokumentasi (data = list, pagination di luar data, harga berupa teks, tanpa `category_id`) & server mengabaikan `per_page` (maks 10/halaman) → **sudah diperbaiki** (`test/product_parsing_test.dart`) |
| "Kategori mapping" P3 | Lebih penting dari itu: `molaCategories` **kosong** → Beranda kosong total → **sudah diisi** 2026-12-16 (lihat bagian 4) |
| Tidak disebut | `test/app_flow_test.dart` 5 test gagal: masih pakai fake DummyJSON padahal app sudah ke Mola API → **sudah diperbaiki** (fake Mola) |

---

## 3. Progres per phase

```
Phase 0: Setup & Foundation        ████████████████████ 100%
Phase 1: Auth & Role               ████████████████████ 100%  ← semua role punya akun (admin lokal ID 78)
Phase 2: Katalog & Produk          ████████████████████ 100%  ← + favorit, rating asli, takedown/perbaikan
Phase 3: Booking                   ████████████████████ 100%  ← + alamat & jarak antar, blacklist toko
Phase 4: Transaksi Sewa            ███████████████████░  95%  ← jarak antar diisi manual (tanpa GPS)
Phase 5: Pembayaran                ████████████████████ 100%  ← struk PDF unduh/cetak/bagikan
Phase 6: Interaksi                 ████████████████████ 100%  ← chat, notifikasi, ulasan + balasan, sengketa
Phase 7: Dashboard & Pelengkap     ███████████████████░  95%  ← semua layar terisi; batas API lihat bagian 5
```
(estimasi dari isi kode, branch `ragah` 2026-12-17; tidak ada layar placeholder tersisa)

---

## 4. Sudah selesai

| Area | Isi |
|------|-----|
| Auth | Login, Register, Lupa Password, Daftar Toko, restore sesi, guard role (`app_router.dart`) |
| Katalog | Home (filter, toko terdekat/Haversine), Detail, Search, CRUD produk API |
| Booking | Buat booking (cek bentrok inklusif), Booking Saya, Detail (batal/bayar DP hanya pemilik), Booking Masuk vendor (konfirmasi → Sewa otomatis, tolak wajib alasan) |
| Sewa | Sewa Saya, Sewa vendor, Detail, Serah terima, Pengembalian (denda = tarif toko), Perpanjangan, Bayar denda |
| Pembayaran | Pilih DP/pelunasan → upload bukti → verifikasi vendor → `totalPaid` naik; Struk (tampilan) |
| Interaksi | Chat penyewa ↔ toko, notifikasi (tap → layar terkait), ulasan + balasan toko, favorit, laporan masalah → sengketa |
| Vendor | Dashboard Toko, Profil Toko, Produk, Pembayaran, Pelanggan (catatan/blacklist), Perbaikan, Ulasan, Laporan + PDF, Menunggu Verifikasi (Cek Status) |
| Admin | Dashboard (+ notifikasi & badge), Verifikasi Toko, Moderasi (produk/ulasan/pengguna), Sengketa, Kategori |
| Data | Booking/sewa/bayar/review/notif di Hive (`RentalHiveService`); toko = `vendor_mock` + Hive (`VendorService.vendorById/allVendors`) |
| Tests | 111 lolos: `app_flow_test.dart` (fake Mola), `booking_payment_flow_test.dart`, `roles_and_images_test.dart`, `screens_layout_test.dart` (35 layar, HP 360 dp, huruf 100/130%), dll. |

## 5. Belum / placeholder

| Prioritas | Task |
|-----------|------|
| P0 | **Merge dengan `tia`**: `ragah` bercabang dari `138ad11`, belum berisi kerja `tia` (`1aaf523`, `70a4714`, `4e66427`; fix gambar web `4e66427` sudah disalin manual ke `ragah`). 14+ file sama-sama diubah → pasti konflik |
| Batas | Tanpa GPS: lokasi penyewa tetap (Bandung), jarak antar diisi lewat slider |
| Batas | Mola API tidak punya daftar user → admin melihat pengguna dari "buku kontak" lokal (yang pernah login di perangkat itu) + penyewa di booking |
| Batas | Admin lokal (role API `customer`) tidak bisa CRUD `/categories` & `/products` di server → Kelola Kategori mengatur pemetaan sewa secara lokal |
| Batas | Semua data Rentory (booking, chat, sengketa, dll.) di Hive **per perangkat/browser**, tidak tersinkron antar HP |
| P3 | 17 warning analyze lama (variabel tak terpakai) di file lama; 0 error |
| P3 | Data contoh Hive (booking/sewa/bayar/notif/chat) untuk user `'16'`; foto bukti contoh masih URL example.com |
| P3 | Foto disimpan sebagai path lokal (web: blob URL, hilang setelah refresh) |

## 6. Keputusan yang masih terbuka

| # | Pertanyaan |
|---|-----------|
| 1 | Verifikasi pembayaran sekarang oleh **vendor** (rekening milik vendor). Admin perlu ikut? |
| 2 | ~~Toko yang baru disetujui admin perlu login ulang~~ → tombol **Cek Status** di `/vendor/pending` (2026-12-17) |
| 3 | Data API aneh: "Langganan Weverse BTS" di kategori Elektronik dengan harga sangat tinggi → tarif Rp10 juta/hari. Biarkan, atau sembunyikan produk tertentu? |

