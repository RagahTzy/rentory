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

## 2026-12-17 (branch `ragah`) — audit "sudah selesai semua"

| Phase | Task | Description | Status |
|-------|------|-------------|--------|
| - | Hapus file tak terpakai | `booking_mock.dart`, `admin/vendor_mock_data.dart`, 3 placeholder `vendor/vendor_{bookings,payments,products}_screen.dart` (versi yang dirouting ada di subfolder), `test_accounts.json` (isinya respons HTML gagal), `.fvm/` (Flutter 3.19.6, proyek butuh 3.47), entri `assets:` di pubspec (foldernya tidak ada) | ✅ Done |
| 3 | Data booking satu sumber | Booking disimpan ke Hive tapi list (Booking Saya, Booking Masuk, dashboard) baca `booking_mock` → booking baru tidak pernah muncul. `booking_providers.dart` kini baca `BookingService`/`PaymentService` (Hive); `invalidateBookingData()` menyegarkan semua list | ✅ Done |
| 3 | Konfirmasi/tolak booking | `vendor/bookings/booking_actions.dart` (baru): konfirmasi → status dikonfirmasi + buat Sewa; tolak wajib alasan. Dipakai dashboard toko & Booking Masuk (tombol TODO sebelumnya tidak berbuat apa-apa) | ✅ Done |
| 3 | Bentrok jadwal | Booking ditolak tidak lagi mengunci tanggal; cek tumpang-tindih kini inklusif (hari terakhir = hari pertama orang lain → bentrok) | ✅ Done |
| 3 | Booking create | `totalPaid` awal 0 (dulu = deposit+ongkir → tombol "Bayar DP" hilang); fallback user `'16'` → pesan "Sesi login berakhir"; "Gagal" palsu setelah sukses (navigasi di dalam `try`) diperbaiki | ✅ Done |
| 5 | Alur bayar | `PaymentScreen` membuat/memakai ulang payment lalu buka upload (rute lama tidak ada). Upload bukti dulu otomatis "berhasil" tanpa foto (provider di-`watch` di `build`) → kini upload saat tombol ditekan + catatan tersimpan. Verifikasi menambah `totalPaid` booking & sewa; "pending" hanya yang sudah ada bukti; verifikasi oleh vendor (`verifiedBy: 'vendor'`) | ✅ Done |
| 4 | Sewa | Foto serah terima/pengembalian disimpan path asli (dulu URL example.com); denda pakai `tarifDendaPerHari` toko (dulu 50.000 tetap); tombol "Bayar Denda" membuat payment denda; dashboard: Serah Terima → Pengembalian sesuai status | ✅ Done |
| 7 | Admin | Dashboard & Verifikasi Toko dulu selalu kosong dan tombol setujui/tolak palsu → baca semua toko (mock + Hive) & semua transaksi Hive; setujui/tolak tersimpan (`VendorService.setVerificationStatus`), tolak wajib alasan | ✅ Done |
| - | Toko satu sumber | 11 layar penyewa pakai `VendorService.vendorById/activeVendorsNow` (mock + Hive) → edit Profil Toko & toko yang disetujui admin terlihat penyewa | ✅ Done |
| - | Web | `Image.file` crash di web → `shared/photo_view.dart` (conditional import) | ✅ Done |
| - | Tampilan | Overflow di HP 360 dp/huruf 130% diperbaiki di 14 titik; teks error merah di atas merah (`errorContainer` tak diset) → warna container di `app_theme.dart`; tombol pakai `ButtonLabel`; tombol tanpa fungsi (filter, favorit, share, "Lihat Semua") dihapus; navigasi drill-down pakai `push` | ✅ Done |
| - | Tests | `booking_payment_flow_test.dart` (5) & `screens_layout_test.dart` (22 layar × huruf 100%/130%) lolos. Total 76 lolos, 5 gagal = `app_flow_test.dart` lama (fake DummyJSON, sudah gagal sebelum audit). Analyze 69 → 18 isu, 0 error | ✅ Done |

---

## 2026-12-17 (branch `ragah`) — admin lokal & gambar produk API

| Phase | Task | Description | Status |
|-------|------|-------------|--------|
| 1 | Admin lokal | `lib/data/mock/admin_mock.dart` (baru): `adminUserIds` → akun Mola berrole `customer` diperlakukan admin, sama seperti `userId` di `vendor_mock` untuk pengusaha. `AuthService.userFromMola`: `isAdmin = role API 'admin' \|\| isLocalAdmin(id)`. Akun admin Rentory = ID `78` | ✅ Done |
| 2 | Cek API | `GET /products` = 28 produk, semua punya `image_url` HTTP 200 (jpg/png/webp + 5 SVG), server tanpa header CORS. 19 tampil, 9 disembunyikan karena kategorinya bukan barang sewa (Fashion, Cakes, Pastry & Donut, Pudding & Dessert, Photocard, Hampers) | 🔍 Found |
| 2 | Gambar web | Fix dari `tia` (`4e66427`) dibawa ke `ragah`: di web `Image.network(webHtmlElementStrategy: fallback)` → tampil lewat `<img>` browser walau tanpa CORS | ✅ Done |
| 2 | Gambar SVG di HP | Tambah `flutter_svg`; URL `.svg` digambar `SvgPicture.network` (dulu ikon rusak di Android) | ✅ Done |
| 2 | Foto di kartu | `ProductThumb` (baru, di `shared/product_image.dart`): foto produk API di Booking Saya, Sewa Saya, Booking Masuk, Sewa toko, Serah Terima, Pengembalian, Perpanjangan, Beri Ulasan (dulu ikon kotak); judul generik ("Barang Disewakan") → nama produk. Produk Toko & `/api-products` pakai `ProductImage` | ✅ Done |
| - | Ikon salah | `flutter build web --release` gagal: "Codepoint 58473 not found in font". `AppIcons.starFill/starHalf` memakai codepoint karangan (0xe468/0xe469) → kini font `PhosphorFill` 0xe46a/0xe70a. Dicocokkan semua 68 ikon dengan `phosphor_icons_regular.dart`: 6 menunjuk gambar lain (`trash` tampil ikon download, `printer` → HP, `save` → struk, `camera` → gambar, `download` → titik sembilan, `threeDots` → kotak putus-putus) → diperbaiki. Build web release berhasil | ✅ Done |
| - | Tests | `roles_and_images_test.dart` (4) lolos. Total 80 lolos, 5 gagal = `app_flow_test.dart` lama. Analyze 16 isu, 0 error | ✅ Done |

---

## 2026-12-17 (branch `ragah`) — selesaikan semua phase (prioritas tampilan)

| Phase | Task | Description | Status |
|-------|------|-------------|--------|
| - | Data platform | `models/platform.dart` (Freezed, baru): kontak, perbaikan, sengketa, catatan pelanggan, moderasi, override kategori, balasan ulasan. `PlatformService` (box Hive `platform`, dibuka di `main.dart`). `AppNotify`: notifikasi ke user / pemilik toko (`referenceType: 'route'` → tap membuka layar) | ✅ Done |
| - | UI kit | `shared/ui_kit.dart`: EmptyState, StatusPill, StatTile, TwoColumn, SectionTitle, InitialAvatar, `askText`; `shared/app_bar_actions.dart`: ikon Chat & Notifikasi dengan badge | ✅ Done |
| 2 | Katalog | Label kategori di Detail dulu menampilkan ID → nama; rating Detail dulu selalu 0 → dari ulasan Hive (link ke daftar ulasan produk/toko). Favorit (`/favorites`, tombol hati). Produk yang diturunkan admin hilang dari katalog; produk dalam perbaikan tidak bisa dibooking | ✅ Done |
| 3 | Booking | Alamat antar dulu teks tetap & ongkir selalu 5 km → isian alamat (dari profil) + slider jarak s/d radius toko; "diantar" ditolak jika toko tidak mengantar. Penyewa di-blacklist toko / barang diturunkan / diperbaiki → booking ditolak (`BookingException`). Notifikasi booking baru → toko; konfirmasi/tolak → penyewa | ✅ Done |
| 4 | Sewa | Detail Sewa: Beri Ulasan (sewa selesai), Chat Toko/Penyewa, Laporkan Masalah (→ sengketa + notifikasi admin) | ✅ Done |
| 5 | Pembayaran | Struk PDF: unduh/cetak & bagikan (`receipt_pdf.dart`, `pdf_export.dart`; dulu SnackBar "dalam pengembangan"). Data toko dulu tidak ikut ke struk. Riwayat bayar: label DENDA/DEPOSIT (dulu denda tertulis PELUNASAN), tombol Lihat Struk & Upload Bukti. Notifikasi upload bukti → toko, verifikasi → penyewa | ✅ Done |
| 6 | Chat | Daftar chat (badge belum dibaca, label Toko/Penyewa) & ruang chat (gelembung, pemisah hari, balasan cepat, notifikasi). Nama toko selalu nama terbaru | ✅ Done |
| 6 | Navigasi | Bottom nav Beranda: tab Booking/Sewa Saya/Chat dulu hanya menampilkan Kategori → membuka layarnya. Menu Profil + Ganti Mode (Penyewa/Toko/Admin) | ✅ Done |
| 7 | Toko | Pelanggan (riwayat per penyewa, catatan, blacklist), Perbaikan/Maintenance (berjalan/riwayat + biaya), Ulasan (ringkasan bintang, filter, balas), Laporan (7 hari/30 hari/12 bulan, grafik pendapatan, PDF). Menunggu Verifikasi: tombol **Cek Status** (dulu harus logout–login setelah disetujui) + alasan jika ditolak | ✅ Done |
| 7 | Admin | Moderasi (turunkan produk, hapus ulasan, blokir pengguna — login akun diblokir ditolak), Sengketa (proses → putuskan pemenang & kompensasi, kedua pihak dinotifikasi), Kategori (kategori Mola: disewakan/tidak, toko pengelola, label). Dashboard: ikon notifikasi + badge Verifikasi/Sengketa | ✅ Done |
| - | Tema | `outlineVariant`/`outline`/`surfaceContainerHigh*` tidak diisi → jatuh ke hitam: garis TabBar, border chip, pemisah jadi hitam pekat → diisi (terang & gelap) | ✅ Done |
| - | README | Tabel "Akun Demo" (akun era users.json + password) → bagian **Akun**: cara role ditentukan dari ID (vendor_mock/admin_mock), ID akun proyek 72/73/75/76/78, langkah menambah akun. Tanpa email/password | ✅ Done |
| - | Tests | `app_flow_test.dart` ditulis ulang dengan fake Mola (`helpers/fake_mola.dart`, `fake_dummyjson.dart` dihapus): 5 gagal → lolos. `screens_layout_test.dart` 22 → 35 layar (HP 360 dp, huruf 100/130%), screenshot dicek. Total **111 lolos, 0 gagal**. Analyze 17 isu, 0 error. `flutter build web --release` berhasil | ✅ Done |

---

## 2026-12-17 (branch `ragah`) — hapus komentar kode

| Phase | Task | Description | Status |
|-------|------|-------------|--------|
| - | Komentar | Semua komentar (`//`, `///`, `/* */`) di 99 file Dart `lib/` dihapus (1.134 komentar, termasuk kode lama yang di-comment). Tidak disentuh: `*.g.dart`, `*.freezed.dart`, direktif `// ignore_for_file:` di `api_models.dart`. Dihapus dengan lexer (string & URL `https://` di dalam string utuh). Analyze tetap 17 isu/0 error, 111 test lolos, build web OK | ✅ Done |

---

## 2026-12-17 (branch `ragah`) — fix Daftar Toko di web

| Phase | Task | Description | Status |
|-------|------|-------------|--------|
| 1 | Daftar Toko (web) | Membuka "Daftar Toko Baru" di Chrome crash `TypeError: -6.9175: type 'double' is not a subtype of type 'String?'`. Penyebab: bug compiler DDC (web debug, Dart 3.13.4): `.toString()` pada `static const double` mengembalikan double, bukan String → `TextEditingController.text` berisi double → `TextFormField.restoreState` gagal. Dibuktikan lewat aplikasi web sungguhan + Chrome DevTools (`literal.toString()` = String, `constDouble.toString()` = double). Fix: `_defaultLat/_defaultLng` jadi `static const String`. Android/VM & build release tidak terdampak. Satu-satunya pemakaian pola ini di `lib/` | ✅ Done |
| 1 | Tests | `test/vendor_register_flow_test.dart` (baru, 2 test): isi form → submit → toko tersimpan & ke `/vendor/pending`; penjaga agar koordinat tetap teks. Total 113 lolos | ✅ Done |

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
