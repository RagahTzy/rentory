# LOGS.md — Rentory v2 Development Logs

> **Format**: `YYYY-MM-DD` | `Phase/Task` | `Description` | `Status`

---

## 2025-11-22

| Phase | Task | Description | Status |
|-------|------|-------------|--------|
| 0 | Project Init | Flutter project created dengan `flutter create` | ✅ Done |
| 0 | Dependencies | pubspec.yaml configured: Riverpod, GoRouter, Freezed, Hive, intl, pdf, flutter_map, phosphor_flutter | ✅ Done |
| 0 | Folder Structure | Feature-first structure dibuat (core, data, presentation) | ✅ Done |
| 0 | Dummy JSON | `users.json` (6 users), `categories.json` (6 cats), `products.json` (12 products) | ✅ Done |
| 0 | Models | Freezed models: User, Product, Category, Vendor, BankAccount, Booking, Rental, RentalItem, Payment, Extension, Maintenance, Review, VendorBlacklist, Message, Dispute, Notification, VendorDocument | ✅ Done |
| 0 | Services | `AuthService` (login/register dari users.json), `ProductService` (CRUD dari products.json) | ✅ Done |
| 0 | Mock Data | `vendor_mock.dart` (4 vendors + Haversine), `booking_mock.dart`, `rental_mock.dart`, `payment_mock.dart`, `review_mock.dart`, `chat_mock.dart`, `notification_mock.dart`, `dispute_mock.dart`, `blacklist_mock.dart`, `vendor_document_mock.dart` | ✅ Done |
| 0 | Core Utils | `location_utils.dart` (Haversine), `format_utils.dart` (currency, date, relative time), `validation_utils.dart` (email, phone, price, coordinate) | ✅ Done |
| 0 | Theme | `app_theme.dart` — Light/Dark Material 3 dengan Phosphor icons | ✅ Done |
| 0 | Routing | `app_router.dart` — GoRouter dengan auth guards (redirect by role) | ✅ Done |
| 0 | Main Entry | `main.dart` — ProviderScope, Hive init, locale init, services init | ✅ Done |
| 1 | Auth Screens | `LoginScreen` (demo accounts), `RegisterScreen` (penyewa), `RoleSelectScreen`, `VendorRegisterScreen` (full form + rekening + koordinat), `ForgotPasswordScreen`, `VendorPendingScreen` | ✅ Done |
| 2 | Home & Product | `HomeScreen` (katalog, category chips, nearby vendors horizontal, product grid), `ProductSearchScreen` (search, filter kategori/harga/radius/sort), `ProductDetailScreen` (image gallery, price options, vendor info, bottom bar chat/sewa) | ✅ Done |
| 3 | Booking (Placeholder) | `BookingCreateScreen` — date picker, qty, pickup option, price breakdown | 🔄 Placeholder |
| - | Docs | `DESIGN.md` (full spec), `AGENTS.md` (project instructions), `README.md` (project overview) | ✅ Done |
| 0 | Build Runner | `flutter pub run build_runner build --delete-conflicting-outputs` — Freezed/JSON serializable generated | ✅ Done |
| 0 | Meta Dep | Added `meta: ^1.10.0` to pubspec for `@immutable` annotation | ✅ Done |

---

## Next Up (Phase 3 — Booking Flow)

| Priority | Task | Notes |
|----------|------|-------|
| 1 | `BookingRepository` wrap `booking_mock.dart` | Add conflict check logic |
| 2 | `MyBookingsScreen` | List user bookings dengan status badge |
| 3 | `BookingDetailScreen` | Detail + aksi (batalkan, bayar DP, chat) |
| 4 | `VendorBookingsScreen` | List booking masuk + konfirmasi/tolak dengan alasan |
| 5 | Integrasi `BookingCreateScreen` → repository | Validasi bentrok jadwal real |
| 6 | Notifikasi booking (create, confirm, reject) | Via `notification_mock.dart` |

---

## Known Issues / Technical Debt

| Date | Issue | Severity | Plan |
|------|-------|----------|------|
| 2025-11-22 | Mock data tidak persist (Hive/SharedPreferences) | Medium | Add `LocalStorageService` + persist mock boxes |
| 2025-11-22 | Placeholder screens banyak (rental, payment, profile, vendor, admin, chat, notif) | Medium | Implementasi bertahap per phase |
| 2025-11-22 | Unit tests belum ada untuk utils | Low | Add test file untuk haversine, format, validation |
| 2025-11-22 | `VendorRegisterScreen` upload dokumen mock only | Low | Integrasi `image_picker` + mock document storage |
| 2025-11-22 | `flutter analyze` warnings (deprecated APIs, unused imports) | Low | Cleanup gradual per file |

---

## Commands Log

```bash
# 2025-11-22 13:30 — Project setup
cd /d/Ragah_Mujahidin/kampus/catatan_semester_5/mola/rentory
flutter create --org com.rentory --platforms=android,ios,web .
flutter pub get

# 2025-11-22 14:00 — Dependencies & structure
flutter pub get
mkdir -p lib/core/{constants,utils,errors,theme,routing} lib/data/{dummy,models,services,mock,repositories} lib/presentation/{auth,home,product,booking,rental,payment,profile,vendor,admin,chat,notifications,shared} assets/{logos,products,images}

# 2025-11-22 15:00 — Generate code
flutter pub run build_runner build --delete-conflicting-outputs
flutter run

# 2025-11-22 16:30 — Fix build errors
# - Fix AuthNotifier constructor (const → super)
# - Move AuthState to separate file (lib/core/auth/auth_state.dart)
# - Fix vendor screen imports (create missing files)
# - Fix payment_mock.dart import (mockRentals)
# - Fix rental_mock.dart import (Maintenance model)
# - Add meta dependency
# - Clean build_runner cache & rebuild

# 2025-11-22 17:00 — Final verify
flutter analyze  # Only warnings, no errors
flutter pub run build_runner build --delete-conflicting-outputs  # Success
```

---

## 2026-11-23 — CRUD API, Authentication DummyJSON & SharedPreferences

| Phase | Task | Description | Status |
|-------|------|-------------|--------|
| 4 | HTTP client | + `http`; `ApiClient` (GET/POST/PUT/DELETE, decode JSON, `ApiException`, Bearer token otomatis dari SharedPreferences, auto-refresh saat 401). + izin `INTERNET` di AndroidManifest | ✅ Done |
| 4 | Auth DummyJSON | Login pakai username/password → `POST /auth/login`; profil via `GET /auth/me` (Bearer). Role API dipetakan: admin→admin, moderator→pengusaha, user→penyewa | ✅ Done |
| 4 | Token storage | `TokenStorage` (SharedPreferences): simpan access/refresh token saat login, dibaca di tiap request, dihapus saat logout. Splash memulihkan sesi (cek `exp` JWT → refresh → `/auth/me`) sehingga tidak perlu login ulang | ✅ Done |
| 4 | Profile & Logout | `ProfileScreen` menampilkan data `/auth/me` (foto, nama, email, HP, alamat, pekerjaan), pull-to-refresh, logout dengan konfirmasi. Tombol Profil ditambahkan di dashboard vendor/admin/pending | ✅ Done |
| 4 | CRUD Produk | `/api-products` (`ApiProductsScreen`): GET list + search + paginasi, POST tambah, PUT edit, DELETE hapus ke `/auth/products` (wajib token) | ✅ Done |
| 4 | Hapus registrasi | `RegisterScreen`, `RoleSelectScreen`, `VendorRegisterScreen`, route-nya, tombol "Daftar" & `AuthService.register` dihapus — DummyJSON tidak bisa membuat akun yang bisa login, jadi semua akun berasal dari DummyJSON | ✅ Done |
| 4 | Tautan akun → toko | `AuthService.dummyJsonAccountLinks`: akun DummyJSON ditautkan ke user lokal (emilys→usr_001, oliviaw→usr_002/vnd_001, alexanderj→usr_003/vnd_002, avat→usr_005/vnd_003 pending, averyp→usr_004). Identitas dari API; role, status & toko (rekening, lokasi) dari data lokal. Akun tanpa tautan: admin→admin, lainnya→penyewa. Kartu "Data Toko" di Profil | ✅ Done |
| 4 | Login pakai email | `/auth/login` DummyJSON hanya menerima username → email dicari dulu via `GET /users/filter?key=email`, lalu login dengan username-nya. Field Login = Email (validateEmail) | ✅ Done |
| 4 | Auth & Products murni API | Hapus `users.json`, `products.json`, `categories.json` (+ folder `lib/data/dummy`). Beranda/Cari/Detail/Booking pakai `catalogProvider` → `GET /auth/products` & `/auth/products/categories`. Tambahan sewa di `rental_catalog.dart` (kategori→toko, tarif Rp/hari = 1% harga × Rp16.000, aturan). Role: admin API → admin, pemilik toko → pengusaha, lainnya → penyewa | ✅ Done |
| 4 | Hapus file tak terpakai | 9 mock (booking, rental, payment, review, chat, notification, dispute, blacklist, vendor_document), model `booking.dart` & `others.dart`, folder `assets/` (isinya hanya .gitkeep), `data_loading_test.dart` | ✅ Done |
| - | Tests | `api_auth_crud_test.dart` (MockClient: login, token, restore/refresh/expired, logout, CRUD) & `api_screens_test.dart` (Profil + CRUD di 360x740) | ✅ 34 passed |

---

## 2026-11-23 — Fix build & runtime (Flutter 3.47.5 / Dart 3.13)

| Phase | Task | Description | Status |
|-------|------|-------------|--------|
| 0 | Upgrade deps | Semua paket ke versi mayor terbaru (freezed 4, freezed_annotation 3, riverpod 3, go_router 18, intl 0.20, flutter_map 8, dst). `hive_generator` (discontinued, tidak dipakai) dikeluarkan karena mengunci analyzer lama. + `cupertino_icons` (dibutuhkan cupertino_ui dari go_router 18) | ✅ Done |
| 0 | Freezed 4 | Kode lama hasil freezed 2 memakai `final` di parameter konstruktor (ilegal sejak Dart 3.13). Model jadi `abstract class`, regenerate. `AuthState` duplikat di `user.dart` dihapus | ✅ Done |
| 0 | JSON snake_case | `build.yaml` → `field_rename: snake`; dulu `User.fromJson` crash (no_hp vs noHp) → app crash sebelum `runApp` | ✅ Done |
| 0 | Ikon | `phosphor_flutter` 2.1.0 tidak bisa dikompilasi (IconData final). Diganti `AppIcons` (const IconData, font Phosphor yang sama). 3 nama ikon tidak valid diperbaiki | ✅ Done |
| 1 | Router | GoRouter dibuat sekali + `refreshListenable` (dulu reset ke splash tiap login); redirect tanpa loop `/vendor/pending`; admin → `/admin/dashboard`; `homePathFor()` | ✅ Done |
| 1 | Auth | `StateNotifier` → `Notifier` (Riverpod 3); vendor `menunggu_verifikasi` bisa login → `/vendor/pending`; cek `mounted` setelah `await` | ✅ Done |
| 2 | UI | Overflow kartu "Toko Terdekat" & tombol "Tanya" di HP 360px; sort "Terdekat" + radius di search diimplementasi; search tidak lagi menampilkan barang non-tersedia | ✅ Done |
| - | Tests | `test/`: router guard (anti-loop), parsing JSON dummy, alur splash→login→dashboard, smoke test layar di 800x600 & 360x740 | ✅ 16 passed |
| - | Verify | `flutter analyze` → No issues; `flutter build web` → OK. Android belum diverifikasi (Android SDK tidak terpasang di mesin ini) | ✅ Done |

---

## 2026-12-16 — P0: Profil Toko, route toko & persiapan akun pengusaha

| Phase | Task | Description | Status |
|-------|------|-------------|--------|
| 7 | StoreProfileScreen | `/vendor/store-profile` — edit info toko, alamat + koordinat, kontak/jam, rekening, kebijakan (denda, DP%), opsi pengambilan (ambil di toko wajib). Validasi `validation_utils`, simpan ke Hive | ✅ Done |
| 7 | Route typo | Router `/vendor/profile` → `/vendor/store-profile` (sesuai tombol di dashboard). File yatim `vendor/store_profile/vendor_store_profile_screen.dart` dihapus | ✅ Done |
| 1 | Satu sumber toko | `VendorService.findByUserId` (Hive dulu, lalu `vendor_mock`) + `currentVendorProvider`; dipakai auth, dashboard, profil, Profil Toko | ✅ Done |
| 1 | Fix Hive vendor | `saveVendor` dulu selalu gagal (`rekening` objek BankAccount tanpa adapter) & baca ulang crash (Map bersarang dynamic). `generateVendorId` dulu bentrok dengan `vnd_001` mock | ✅ Done |
| 1 | Fix guard daftar toko | `/auth/vendor-register` dulu tidak bisa dibuka user yang sudah login (dilempar ke home). Sekarang: penyewa login → boleh; belum login → login | ✅ Done |
| 1 | Fix logout tak sengaja | `ref.invalidate(authStateProvider)` di pull-to-refresh dashboard & setelah daftar toko me-reset sesi → user terlempar ke login. Diganti refresh provider toko / `refreshProfile()` | ✅ Done |
| 1 | Fix Register | Setelah `POST /register` sukses, layar Daftar selalu error "Session not found" (state login tidak diisi). Sekarang langsung masuk sesuai role | ✅ Done |
| 1 | Fix crash Daftar/Login akun baru | "TypeError: Null is not a subtype of Map<String, dynamic>": akun baru → `GET /profile` berisi `"profile": null`, padahal `ProfileData.profile` & `MolaProfile.fullName` wajib. Keduanya dibuat nullable (+ build_runner). `register()` kini login otomatis jika respons /register tidak berisi token. `test/register_test.dart` (3 skenario) | ✅ Done |
| 2 | Fix crash Beranda (katalog) | "TypeError: JSArray is not a subtype of Map<String, dynamic>" setelah login. Respons asli `GET /products` beda dari dokumentasi: `data` = **list** (bukan `{products, pagination}`), `pagination` di luar `data`, tanpa `category_id` (ada `category{id,name,slug}`), `price`/`weight` berupa teks (`"149000.00"`), URL gambar di `image_url`. Fix: `ApiClient.getPage()` (kembalikan seluruh body), `ProductService.parsePage()`, `MolaProduct` toleran (readValue/fromJson) + build_runner | ✅ Done |
| 2 | Ambil semua halaman | Server **mengabaikan `per_page`** (selalu 10/halaman): produk 26 = 3 halaman, kategori 14 = 2 halaman. Katalog & `fetchCategories()` kini loop sampai `last_page`. Log debug daftar kategori + jumlah produk | ✅ Done |
| 2 | Tests | `product_parsing_test.dart` (bentuk asli & bentuk dokumentasi, multi-halaman, pagination) + diuji pada respons asli API yang disimpan → 22 passed | ✅ Done |
| 2 | Mapping kategori | `RentalCatalog.molaCategories` dulu kosong → Beranda kosong. Diisi (keputusan user, opsi "barang sewa wajar"): 1 Elektronik & 4 Aksesoris → vnd_001, 5 Olahraga → vnd_002, 3 Peralatan Rumah & 6 Dekorasi Rumah → vnd_004. Tidak disewakan: Fashion, kue/minuman, Photocard. Diuji pada data asli: 18 produk tampil (17 tersedia) | ✅ Done |
| 1 | ID Akun di Profil | Baris "ID Akun" (ID user Mola) untuk mengisi `userId` di `vendor_mock.dart` | ✅ Done |
| 1 | vendor_mock userId | Masih placeholder — butuh akun Mola asli (lihat PROGRESS.md) | ⏳ Menunggu akun |
| - | Tests | `store_profile_test.dart` (Hive round-trip, prioritas Hive, ID unik, form + validasi + simpan) & 2 test guard baru, + `register_test.dart` (3 skenario respons register) → 18 passed. `app_flow_test.dart` 5 gagal (sudah gagal sebelumnya: masih pakai fake DummyJSON) | ✅ Done |

---

## 2026-12-17 — Akun toko ditautkan & layout Dashboard Toko di HP

| Phase | Task | Description | Status |
|-------|------|-------------|--------|
| 1 | vendor_mock userId | User membuat 4 akun toko & mengisi `userId` (`72`, `73`, `75`, `76`). Login akun Roda Bebas → Dashboard Toko berhasil | ✅ Done |
| 7 | Fix overflow Menu Cepat | "BOTTOM OVERFLOWED BY 16–36 PIXELS" (di HP 360 dp sampai 151 px): `GridView.count(childAspectRatio: 1.0)` memaksa kotak persegi ±100 dp, isi (ikon + judul 2 baris + keterangan) ±170 dp. Diganti `_EqualHeightGrid` (tinggi baris ikut isi, kartu sebaris sama tinggi); kolom 3 → 2 otomatis jika kotak < 96 dp × skala teks | ✅ Done |
| 7 | Fix overflow kartu statistik | Label ("Menunggu Konfirmasi") tanpa `Expanded` → meluber ke kanan; grid rasio tetap 1.5. Label kini turun baris, nominal mengecil (`FittedBox`) | ✅ Done |
| 7 | Fix margin kartu | Tema memberi semua `Card` margin kiri-kanan 16 → kartu grid kehilangan 32 dp (kata terpotong, tidak sejajar). Kartu header/statistik/menu/aktivitas di dashboard: `margin: EdgeInsets.zero` (tema tidak diubah) | ✅ Done |
| 7 | Fix judul seksi & logo | Judul "Pembayaran Menunggu Verifikasi" + "Lihat Semua" overflow ke kanan → judul bisa turun baris. Logo `AssetImage('assets/logos/*.png')` tidak ada filenya (error "Unable to load asset") → logo hanya dipakai jika URL, selain itu ikon toko | ✅ Done |
| - | Tests | `vendor_dashboard_layout_test.dart`: HP 360×740 & 412×915, huruf 100% & 130%, tanpa overflow; dicek juga lewat render gambar. Total 26 passed, analyze 65 → 60 isu | ✅ Done |

---

## 2026-12-17 — P1: booking pakai akun login, Kelola Booking, Sewa, Kelola Produk

| Phase | Task | Description | Status |
|-------|------|-------------|--------|
| 3 | `'16'` → akun login | Buat Booking, Booking Saya, `myPaymentsProvider` memakai `authStateProvider` (bukan ID tetap `'16'`). Provider baru di `data/providers/booking_providers.dart` (`myBookings`, `myRentals`, `vendorBookings`, `vendorRentals`, `invalidateBookingData`) | ✅ Done |
| 3 | `BookingService` (baru) | `data/services/booking_service.dart`: satu pintu data booking/sewa. Query & aksi toko difilter `vendorId`; konfirmasi/tolak booking toko lain ditolak di service (Key Design Decision #7) | ✅ Done |
| 3 | Kelola Booking | `vendor/vendor_bookings_screen.dart` (route `/vendor/bookings`): tab Menunggu/Dikonfirmasi/Riwayat, Konfirmasi (cek stok di tanggal bentrok), Tolak (alasan wajib, tampil ke penyewa). Tombol konfirmasi/tolak di Dashboard Toko ikut tersambung (`vendor/booking_actions.dart`) | ✅ Done |
| 3 | Keputusan: Booking → Sewa | Sewa dibuat **saat toko mengonfirmasi** booking (status aktif, `actualStartDate` kosong = "Menunggu Serah Terima"); serah terima mengisi tanggal mulai | ✅ Done |
| 3 | Fix cek bentrok jadwal | `isProductAvailable` dulu hanya melihat booking *dikonfirmasi* & tidak melihat qty/stok, dan sewa 10–12 vs 12–14 tidak dianggap bentrok (perbandingan ketat, padahal hari dihitung inklusif). Sekarang: booking menunggu + dikonfirmasi dihitung, qty dijumlah vs stok, berbagi satu hari = bentrok | ✅ Done |
| 4 | Sewa Saya & Transaksi Sewa | `rental/my_rentals_screen.dart` (Aktif/Selesai) & `vendor/vendor_rentals_screen.dart` (Perlu Diserahkan/Sedang Disewa/Selesai, terlambat ditandai merah). Komponen bersama di `shared/rental_widgets.dart` | ✅ Done |
| 4 | Fix alur serah terima/pengembalian | Detail Sewa membuka layar dengan `context.go` → `context.pop()` setelah simpan tidak punya halaman tujuan; diganti `push`. Pengembalian kini set status `selesai` (dulu tetap `aktif`). `rentalDetailProvider` jadi autoDispose (tidak menampilkan data lama). Daftar dimuat ulang setelah simpan | ✅ Done |
| 7 | Kelola Produk | `vendor/vendor_products_screen.dart` (route `/vendor/products`): produk API milik toko (kategori → toko), ubah stok sewa & tersedia/tidak. Disimpan lokal di Hive box `product_stock` (`data/services/product_stock_service.dart`), ditimpakan ke produk di `ProductService.toRentalProduct` → berlaku di katalog, detail, cek bentrok, konfirmasi. Tombol "Ikuti API" untuk kembali ke stok API | ✅ Done |
| - | Menu Profil | Tambah "Booking Saya" & "Sewa Saya" (dulu hanya ada route, tidak ada tombolnya) | ✅ Done |
| - | Hapus draf yatim | `vendor/bookings/vendor_bookings_screen.dart` & `vendor/products/vendor_products_screen.dart` (tidak di-import mana pun; masih ada di riwayat git) | ✅ Done |
| - | Tests | `booking_flow_test.dart` (konfirmasi/tolak, isolasi toko, stok, bentrok inklusif, stok lokal) & `p1_screens_test.dart` (4 layar, HP 360/412, huruf 100%/130%, tanpa overflow). Total 53 passed, 5 gagal lama di `app_flow_test.dart`; analyze 60 → 49 isu, tidak ada isu baru | ✅ Done |
| - | Batasan | Booking/sewa masih **in-memory** (`booking_mock.dart`) → hilang saat app ditutup. Nama penyewa tidak tersedia di Mola API → ditampilkan "Penyewa #ID" | ⚠️ Catatan |

---

## 2026-12-17 — Fix kotak merah kosong di Buat Booking

| Phase | Task | Description | Status |
|-------|------|-------------|--------|
| 3 | Penyebab 1: navigasi | "Sewa Sekarang" membuka Buat Booking dengan `context.go` (tumpukan halaman diganti, tidak ada tombol kembali). Setelah booking **tersimpan**, `context.pop()` gagal → ditangkap `catch` → tampil "Gagal membuat booking" padahal berhasil (risiko booking dobel kalau ditekan lagi). Fix: `push`; navigasi dipindah keluar `try`; jika tidak ada halaman sebelumnya → `/my-bookings` | ✅ Done |
| 3 | Penyebab 2: tema | `ColorScheme` tidak mengisi `errorContainer` → Flutter memakai warna `error` → latar kotak = warna teks (merah polos). Sama untuk `on*Container` (teks "Diantar" gelap di hijau gelap). Fix: isi `errorContainer`, `onErrorContainer`, `onPrimary/Secondary/TertiaryContainer` di tema terang & gelap; kotak di Buat Booking pakai `onErrorContainer` | ✅ Done |
| 3 | Fix rincian harga | `_PriceRow` tanpa `Expanded` → label panjang overflow di HP 360 dp + huruf 130%. Label kini turun baris | ✅ Done |
| 2 | Pola `go` yang sama | Home, Cari → Detail Produk, dan Booking Saya → Detail Booking juga pakai `go` (tidak ada tombol kembali, Back HP menutup app) → diganti `push` | ✅ Done |
| - | Tests | `booking_create_navigation_test.dart`: buka dari produk & tanpa halaman sebelumnya → sukses tanpa error, 1 booking; kontras warna tema. Dicek gagal di kode lama. Total 56 passed, 5 gagal lama (`app_flow_test.dart`); analyze tanpa isu baru | ✅ Done |

---

## 2026-12-17 — P3: satu sumber data toko, tampilan HP kecil, cek kategori

| Phase | Task | Description | Status |
|-------|------|-------------|--------|
| 2 | Satu sumber data toko | 11 layar penyewa/transaksi (Beranda, Cari, Detail Produk, Buat/Detail/Daftar Booking, Detail Sewa, Serah Terima, Pengembalian, Perpanjang, `PaymentService`) dulu membaca `vendor_mock` langsung → hasil edit Profil Toko & toko baru tidak terlihat penyewa. Sekarang `VendorService.vendorById()` / `activeVendors()` (mock ditimpa Hive; data rusak di Hive diabaikan) | ✅ Done |
| 2 | Cek mapping kategori | API sekarang 15 kategori & 29 produk. ID 1/3/4/5/6 tetap Elektronik/Peralatan Rumah/Aksesoris/Olahraga/Dekorasi Rumah; kategori baru (Photocard, makanan hewan, kue) memang tidak disewakan → mapping tidak diubah. 20 produk tampil di katalog | ✅ Done |
| 7 | Fix tombol Sewa Aktif (Dashboard) | Tombol "Detail" & "Kembalikan/Tambah Tagihan" berupa callback kosong. Sekarang: Detail → Detail Sewa; aksi utama ikut tahap sewa (Serah Terima / Pengembalian) | ✅ Done |
| - | Kosmetik HP 360 dp + huruf 130% | **Kartu statistik**: ikon pindah ke atas label hanya jika kata tidak muat ("Pendapatan"). **Judul seksi**: `Wrap`, "Lihat Semua" turun baris. **`_DetailRow`** (5 layar): label & nilai sama-sama boleh turun baris (dulu tanggal panjang menjepit "Periode" sampai 6 dp). **Grid produk** Beranda/Cari: satu komponen `shared/product_grid.dart`, tinggi kartu ikut skala huruf (dulu overflow 41 px). **Label tombol** sejajar (`ButtonLabel`) mengecil, bukan terpotong. **No. HP / jam buka**: satu baris mengecil. **Kelola Booking**: tab bisa digeser, chip status tidak lagi dijepit `Spacer` | ✅ Done |
| - | Pemeriksa kata terpotong | `test/helpers/layout_checks.dart` → `midWordBreaks()`: mendeteksi kata yang dipotong per huruf (tidak memunculkan error di Flutter). `test/screens_layout_test.dart`: 20 layar × huruf 100%/130% × tinggi 740/2400 = 80 test, overflow + kata terpotong | ✅ Done |
| - | Tests | + `vendor_source_test.dart`. Total 140 passed, 5 gagal lama (`app_flow_test.dart`); analyze 49 → 48 isu, tidak ada isu baru | ✅ Done |

---

## 2026-12-17 — Fix gambar produk tidak tampil di web (Chrome)

| Phase | Task | Description | Status |
|-------|------|-------------|--------|
| 2 | Penyebab | Semua produk punya `image_url` dan file-nya ada (HTTP 200, jpg/webp/svg), tapi server `/storage/...` Mola **tidak mengirim header CORS**. Di Flutter web, `CachedNetworkImage` mengunduh byte lewat fetch → diblokir browser → selalu ikon gambar rusak. 5 produk (ID 16–20, Aksesoris) juga berupa **SVG** yang tidak bisa didekode `Image`/`CachedNetworkImage` | 🔍 Found |
| 2 | Fix | `shared/product_image.dart`: di web pakai `Image.network(webHtmlElementStrategy: fallback)` → kalau fetch gagal, gambar ditampilkan lewat elemen `<img>` browser (tanpa CORS, SVG ikut tampil). HP tetap `CachedNetworkImage` (ada cache). Thumbnail di `/api-products` ikut memakai `ProductImage` | ✅ Done |
| 2 | Verifikasi | Halaman uji di Chrome headless: cara lama gagal 3/3 (jpg, webp, svg), cara baru tampil 3/3. `flutter test` 140 passed, 5 gagal lama | ✅ Done |
| 2 | Sisa | Di **HP (Android)** gambar jpg/webp tampil normal, tapi 5 produk SVG tetap ikon placeholder (perlu `flutter_svg` kalau mau) | ⚠️ Catatan |

---

## 2025-11-23 (Planned)

| Phase | Task | Description | Status |
|-------|------|-------------|--------|
| 3 | BookingRepository | Created BookingRepository dengan conflict check | 🔄 Planned |
| 3 | MyBookingsScreen | List bookings user dengan filter status | 🔄 Planned |
| 3 | BookingDetailScreen | Detail + aksi (batalkan, bayar DP, chat) | 🔄 Planned |
| 3 | VendorBookingsScreen | List booking masuk + konfirmasi/tolak dengan alasan | 🔄 Planned |

---

> **Contoh entry baru:**
> ```markdown
> ## 2025-11-23
> 
> | Phase | Task | Description | Status |
> |-------|------|-------------|--------|
> | 3 | BookingRepository | Created BookingRepository dengan conflict check | ✅ Done |
> | 3 | MyBookingsScreen | List bookings user dengan filter status | ✅ Done |
> ```
