# Analisis Migrasi: DummyJSON → Mola API

**Tanggal**: 2025-11-30
**Project**: Rentory v2
**API Baru**: `https://mola.forloop.my.id/api` dengan API Key `moL@-2026`

---

## 1. Perbandingan Arsitektur API

| Aspek | DummyJSON (Lama) | Mola API (Baru) |
|-------|------------------|-----------------|
| **Base URL** | `https://dummyjson.com` | `https://mola.forloop.my.id/api` |
| **API Key** | Tidak perlu | **Wajib semua endpoint**: `api-key: moL@-2026` |
| **Auth Flow** | Username/password → token → /auth/me | Email/password langsung → token |
| **Token** | Access + Refresh JWT | Access token (Bearer), **tidak ada refresh token** |
| **Role/Role Mapping** | Dari `role` field + vendor_mock | Perlu mapping manual (API tidak punya role vendor) |
| **Response Format** | Data langsung | Wrapper: `{success, message, data}` |
| **Vendor/Toko** | Mock lokal (`vendor_mock.dart`) | **Tidak ada di API** — perlu sistem sendiri |
| **Produk** | Harga jual (USD) + rental catalog lokal | Harga jual (IDR) + stok, **tidak ada data sewa** |
| **Kategori** | Fixed slug DummyJSON | Dinamis, admin bisa CRUD |
| **Cart** | Tidak ada | **Ada built-in** (`/cart`) |
| **History/Notifikasi** | Tidak ada | **Ada built-in** |
| **Avatar Upload** | Tidak ada | **Ada** (`multipart/form-data`) |

---

## 2. Endpoint Mapping

### Authentication

| Fungsi | DummyJSON | Mola API |
|--------|-----------|----------|
| Register | ❌ Tidak ada | `POST /register` |
| Login | `POST /auth/login` (username) | `POST /login` (email) |
| Logout | ❌ Client-side only | `POST /logout` (server-side) |
| Get Profile | `GET /auth/me` | `GET /profile` |
| Update Profile | ❌ | `PUT /profile` |
| Upload Avatar | ❌ | `POST /profile/avatar` (multipart) |
| Delete Avatar | ❌ | `DELETE /profile/avatar` |

### Products & Categories

| Fungsi | DummyJSON | Mola API |
|--------|-----------|----------|
| List Products | `GET /auth/products` | `GET /products` (dengan filter search, category_id, min/max_price, page) |
| Detail Product | `GET /auth/products/{id}` | `GET /products/{id}` |
| Search Products | `GET /auth/products/search?q=` | `GET /products/search?keyword=` |
| Products by Category | `GET /auth/products?category=` | `GET /products/category/{categoryId}` |
| Categories List | `GET /auth/products/categories` | `GET /categories` |
| Category Detail | ❌ | `GET /categories/{id}` |
| Create Product | `POST /auth/products/add` (admin) | `POST /products` (admin) |
| Update Product | `PUT /auth/products/{id}` (admin) | `PUT /products/{id}` (admin) |
| Delete Product | `DELETE /auth/products/{id}` (admin) | `DELETE /products/{id}` (admin) |
| Create Category | ❌ | `POST /categories` (admin) |
| Update Category | ❌ | `PUT /categories/{id}` (admin) |
| Delete Category | ❌ | `DELETE /categories/{id}` (admin) |

### Cart (Baru di Mola)

| Fungsi | Endpoint |
|--------|----------|
| Get Cart | `GET /cart` |
| Add Item | `POST /cart/items` |
| Update Item | `PUT /cart/items/{id}` |
| Delete Item | `DELETE /cart/items/{id}` |
| Clear Cart | `DELETE /cart` |

### History & Notifications (Baru)

| Fungsi | Endpoint |
|--------|----------|
| List History | `GET /histories` (filter activity, date_from, date_to, page) |
| Detail History | `GET /histories/{id}` |
| List Notifications | `GET /notifications` (filter is_read, page) |
| Detail Notification | `GET /notifications/{id}` |
| Mark Read | `PUT /notifications/{id}/read` |
| Delete Notification | `DELETE /notifications/{id}` |
| Delete All Notifications | `DELETE /notifications` |

---

## 3. Model Response Comparison

### DummyJSON Login Response
```json
{
  "id": 1,
  "username": "emily",
  "email": "emily.johnson@x.dummyjson.com",
  "firstName": "Emily",
  "lastName": "Johnson",
  "gender": "female",
  "image": "https://...",
  "accessToken": "eyJ...",
  "refreshToken": "eyJ..."
}
```

### Mola API Login Response
```json
{
  "success": true,
  "message": "Login berhasil.",
  "data": {
    "user": {"id": 14, "name": "Budi", "email": "budi@example.com"},
    "token": "14|xxxxxxxx",
    "token_type": "Bearer"
  }
}
```

### Mola API Profile Response
```json
{
  "success": true,
  "message": "Profil berhasil diambil.",
  "data": {
    "user": {"id": 14, "name": "Budi", "email": "budi@example.com", "phone": "0812...", "role": "customer"},
    "profile": {"full_name": "Budi", "gender": "male", "birth_date": "1998-05-20", "avatar": null, "address": "Jl...", "city": "Bandar Lampung", "province": "Lampung", "postal_code": "35111"}
  }
}
```

### Mola API Products Response
```json
{
  "success": true,
  "data": {
    "products": [
      {"id": 1, "category_id": 1, "name": "Samsung Galaxy", "slug": "...", "sku": "...", "description": "...", "price": 5499000, "stock": 25, "weight": 0.213, "is_active": true, "image": "..."}
    ],
    "pagination": {"current_page": 1, "per_page": 15, "total": 100}
  }
}
```

---

## 4. Rencana Migrasi (File yang Perlu Diubah/Dibuat)

### Phase 1: Core Infrastructure (Prioritas Tinggi)

| File | Aksi | Catatan |
|------|------|---------|
| `lib/core/constants/api_constants.dart` | **Rewrite** | Base URL, endpoint baru, hapus refresh token |
| `lib/data/services/api_client.dart` | **Rewrite** | Tambah `api-key` header, handle response wrapper `{success,message,data}`, hapus auto-refresh |
| `lib/data/services/token_storage.dart` | **Update** | Hapus refresh token, simpan token string saja (format `14|xxx`) |
| `lib/data/models/api_models.dart` | **Rewrite** | Model baru untuk Mola API response wrapper, User, Product, Category, Cart, History, Notification |

### Phase 2: Auth & User (Prioritas Tinggi)

| File | Aksi | Catatan |
|------|------|---------|
| `lib/data/services/auth_service.dart` | **Rewrite** | Login email/password langsung, register, logout server-side, profile CRUD, avatar upload |
| `lib/data/models/user.dart` | **Update** | Sesuaikan field dengan response Mola (name, phone, role, profile object) |
| `lib/core/auth/auth_state.dart` | **Update** | Sesuaikan dengan AuthService baru |

### Phase 3: Products & Categories (Prioritas Tinggi)

| File | Aksi | Catatan |
|------|------|---------|
| `lib/data/services/product_service.dart` | **Rewrite** | Endpoint baru, filter query params, pagination, category service |
| `lib/data/models/product.dart` | **Update** | Field Mola: `category_id`, `sku`, `weight`, `is_active`, `image` (single) vs `images` (array) |
| `lib/data/models/category.dart` | **Buat baru** | Model Category dari Mola API |
| `lib/core/constants/rental_catalog.dart` | **Tetap/Update** | Logika tarif sewa tetap diperlukan (API jual, bukan sewa) |

### Phase 4: Vendor/Store System (Prioritas Tinggi - **Breaking Change**)

| File | Aksi | Catatan |
|------|------|---------|
| `lib/data/mock/vendor_mock.dart` | **Tetap/Enhance** | **API Mola tidak punya vendor** — data toko harus dari mock atau sistem baru |
| `lib/data/models/vendor.dart` | **Tetap** | Model tetap dipakai |
| `lib/data/services/vendor_service.dart` | **Buat baru** | Service untuk kelola vendor (CRUD ke mock/local storage, nanti ke API kalau ada) |

### Phase 5: New Features (Prioritas Sedang)

| File | Aksi | Catatan |
|------|------|---------|
| `lib/data/services/cart_service.dart` | **Buat baru** | Wrapper `/cart` endpoints |
| `lib/data/services/history_service.dart` | **Buat baru** | Wrapper `/histories` |
| `lib/data/services/notification_service.dart` | **Buat baru** | Wrapper `/notifications` |
| `lib/data/models/cart.dart` | **Buat baru** | Model Cart, CartItem |
| `lib/data/models/history.dart` | **Buat baru** | Model History |
| `lib/data/models/notification.dart` | **Buat baru** | Model Notification |

### Phase 6: UI Integration (Prioritas Sesuai Sprint)

| File | Aksi |
|------|------|
| `lib/presentation/auth/login_screen.dart` | Update form login (email, bukan username), tambah register link |
| `lib/presentation/auth/register_screen.dart` | **Buat baru** (Register screen) |
| `lib/presentation/profile/profile_screen.dart` | Update untuk edit profile, avatar upload |
| `lib/presentation/home/home_screen.dart` | Integrasi catalogProvider baru |
| `lib/presentation/product/*` | Sesuaikan dengan model Product baru |
| `lib/presentation/vendor/*` | Vendor data dari mock/service lokal |

---

## 5. Breaking Changes & Keputusan Desain

### ❌ Yang HILANG dari DummyJSON:
1. **Refresh token** — Mola API tidak menyediakan, token tidak kedaluwarsa (atau handle manual)
2. **Username login** — Sekarang pakai email
3. **Products categories fixed** — Sekarang dinamis dari API
4. **Role admin/moderator/user** — Mola pakai `customer` (perlu mapping ke role aplikasi)

### ✨ Yang BARU di Mola API:
1. **Register** — User bisa daftar sendiri
2. **API Key header** — Wajib di SEMUA request
3. **Cart API** — Server-side cart
4. **History & Notifications** — Built-in
5. **Avatar upload** — Multipart form-data
6. **Category CRUD** — Admin bisa kelola kategori

### 🔄 Yang PERLU ADAPTASI:
1. **Vendor/Store** — Tetap pakai mock lokal (`vendor_mock.dart`) karena API tidak punya konsep toko
2. **Rental Pricing** — Tetap pakai `rental_catalog.dart` (harga sewa = % dari harga jual)
3. **Role Mapping** — Mola `role: "customer"` → default `penyewa`; `vendor_id` match → `pengusaha`; custom claim/admin → `admin`

---

## 6. Langkah Selanjutnya (Rekomendasi)

1. **Mulai Phase 1** — Update `api_constants.dart`, `api_client.dart`, `token_storage.dart`, model baru
2. **Phase 2** — AuthService baru (login, register, profile)
3. **Phase 3** — ProductService & CategoryService baru
4. **Test login & katalog** — Pastikan flow dasar jalan
5. **Phase 4** — Vendor service (mock-based)
6. **Phase 5** — Cart, History, Notification (bisa di-defer ke sprint berikutnya)
7. **UI Integration** — Update screen-screen yang dipakai

---

## 7. Catatan Penting

> **Vendor/Toko TIDAK ADA di API Mola**. Aplikasi Rentory butuh data toko (rekening, koordinat, opsi antar, status verifikasi). Solusi:
> - **Opsi A (Praktikum)**: Tetap pakai `vendor_mock.dart` + `vendor_service.dart` yang baca/tulis ke local storage (Hive/SharedPreferences). Admin verifikasi via UI lokal.
> - **Opsi B (Production nanti)**: Buat backend sendiri atau extend API Mola dengan endpoint vendor.

> **Rental Pricing**: API Mola jual barang (price = harga beli). Sewa butuh tarif harian/mingguan. Tetap gunakan `RentalCatalog.hargaPerHari(price)` seperti sebelumnya.

> **Token Format**: Mola return `token: "14|xxxxxxxx"` (bukan JWT). `TokenStorage.isJwtExpired()` akan selalu return true → perlu update logic cek expiry.

---

*Dokumen ini sebagai referensi migrasi. Update sesuai progres implementasi.*