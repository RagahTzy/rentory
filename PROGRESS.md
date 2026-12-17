# PROGRESS.md — Status Rentory v2

> Terakhir diperbarui: **2026-12-17** (branch `tia`)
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
> *menunggu*, tertahan di `/vendor/pending` karena layar verifikasi admin belum ada).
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
- Admin tidak bisa dibuat dari aplikasi (role default API = `customer`); perlu diubah di backend Mola.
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
| Tidak disebut | `test/app_flow_test.dart` 5 test gagal: masih pakai fake DummyJSON padahal app sudah ke Mola API |

---

## 3. Progres per phase

```
Phase 0: Setup & Foundation        ████████████████████ 100%
Phase 1: Auth & Role               ████████████████████ 100%  ← akun toko asli sudah ditautkan (2026-12-17)
Phase 2: Katalog & Produk          ████████████████████ 100%  ← mapping kategori dicek ulang ke API (20 dari 29 produk disewakan)
Phase 3: Booking                   ██████████████████░░  90%  ← penyewa & toko jalan (konfirmasi/tolak); data masih in-memory
Phase 4: Transaksi Sewa            ████████████████░░░░  80%  ← Sewa Saya & Transaksi Sewa toko ada; perpanjangan belum dicek ulang
Phase 5: Pembayaran                ██████████░░░░░░░░░░  50%  ← upload bukti & struk ada; PaymentScreen, verifikasi, PDF belum
Phase 6: Interaksi                 █░░░░░░░░░░░░░░░░░░░   5%  ← chat/notif/review: model & layar belum ada
Phase 7: Dashboard & Pelengkap     ████████░░░░░░░░░░░░  40%  ← dashboard vendor (tombol sewa aktif kini berfungsi), Profil Toko, Kelola Produk
```
(estimasi kasar dari isi kode, bukan hasil hitung otomatis)

---

## 4. Sudah selesai

| Area | Isi |
|------|-----|
| Auth | Login, Register, Lupa Password, Daftar Toko, restore sesi, guard role (`app_router.dart`) |
| Katalog | Home (filter, toko terdekat/Haversine), Detail, Search, CRUD produk API (`/api-products`) |
| Peta kategori | `rental_catalog.dart`: 1 Elektronik & 4 Aksesoris → Sewa Kamera Jaya (vnd_001), 5 Olahraga → Tenda & Outdoor (vnd_002), 3 Peralatan Rumah & 6 Dekorasi Rumah → Roda Bebas (vnd_004). TechRent (vnd_003) belum punya kategori. 20 dari 29 produk API tampil (dicek ulang 2026-12-17) |
| Booking (penyewa) | Buat booking (pakai akun login, cek bentrok qty vs stok), Booking Saya, Detail booking. Menu "Booking Saya" & "Sewa Saya" di Profil |
| Booking (toko) | **Kelola Booking** (Menunggu/Dikonfirmasi/Riwayat, konfirmasi + cek stok, tolak + alasan). `BookingService` memfilter `vendorId` |
| Sewa | **Sewa Saya** (penyewa), **Transaksi Sewa** (toko: Perlu Diserahkan/Sedang Disewa/Selesai), Detail sewa, Serah terima, Pengembalian (denda, status → selesai), Perpanjangan |
| Pembayaran | Upload bukti, Struk, `PaymentService` (mock) |
| Vendor | Dashboard Toko (layout HP sudah diperbaiki 2026-12-17), Profil Toko, **Kelola Produk** (stok sewa & tersedia/tidak, Hive `product_stock`), Menunggu Verifikasi |
| Data | Model Freezed, `booking_mock.dart`, `vendor_mock.dart`, `VendorService` (Hive) |

## 5. Belum / placeholder

| Prioritas | Task |
|-----------|------|
| ~~P1~~ | ~~Kelola Booking, Sewa Saya, Transaksi Sewa, Kelola Produk, ganti `'16'`~~ → **selesai 2026-12-17** (lihat LOGS.md) |
| P2 | Simpan booking/sewa/pembayaran ke Hive (sekarang in-memory: hilang saat app ditutup) |
| P2 | Verifikasi pembayaran di Dashboard Toko (tombol masih TODO) |
| P2 | `PaymentScreen`, `VendorPaymentsScreen` (perbaiki/hapus versi rusak di `vendor/payments/`), verifikasi pembayaran, PDF & share struk |
| P2 | `EditProfileScreen`, `SwitchRoleScreen` |
| ~~P3~~ | ~~Satukan sumber toko, kosmetik HP 360 dp + huruf 130%, cek mapping kategori~~ → **selesai 2026-12-17** (lihat LOGS.md). 20 layar dicek otomatis (`test/screens_layout_test.dart`) |
| P3 | Tombol "Lihat Semua" di Toko Terdekat (Beranda) belum ada tujuannya; daftar toko belum disaring radius "Dekat Saya" |
| P3 | Kartu booking di Dashboard Toko masih menulis "Produk ID: 13" (belum nama/foto produk seperti di Kelola Booking) |
| P2 | Perbarui `test/app_flow_test.dart` ke Mola API |
| P4 | Chat, Notifikasi, Review (model + mock + layar) |
| P4 | Admin: dashboard, verifikasi toko, moderasi, sengketa, kategori |

## 6. Keputusan yang masih terbuka

| # | Pertanyaan |
|---|-----------|
| ~~1~~ | ~~Toko: Hive vs mock?~~ → **diputuskan 2026-12-17**: satu sumber `VendorService.allVendors()/vendorById()` — vendor_mock ditimpa salinan Hive (id sama) + toko baru dari Hive. Semua layar penyewa & transaksi memakainya |
| 2 | Siapa yang verifikasi pembayaran: admin, vendor, atau keduanya? |
| ~~3~~ | ~~Booking → Sewa~~ → **diputuskan**: sewa dibuat saat toko mengonfirmasi; serah terima mengisi tanggal mulai |
| 4 | Toko baru dari "Daftar Toko" berstatus *menunggu* dan tidak bisa aktif sampai ada layar verifikasi admin |
| 5 | Data API aneh: "Langganan Weverse BTS" di kategori Elektronik dengan harga sangat tinggi → tarif Rp10 juta/hari. Biarkan, atau sembunyikan produk tertentu? |
