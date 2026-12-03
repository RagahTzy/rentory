// lib/core/constants/api_constants.dart

/// Konfigurasi endpoint Mola Store API (https://mola.forloop.my.id/api).
/// Semua endpoint memerlukan header `api-key: moL@-2026`.
/// Endpoint privat memerlukan `Authorization: Bearer {token}`.
class ApiConstants {
  static const String baseUrl = 'https://mola.forloop.my.id/api';

  // API Key (wajib di SEMUA request)
  static const String apiKey = 'moL@-2026';

  // Authentication
  static const String register = '/register'; // POST {name, email, phone, password, password_confirmation}
  static const String login = '/login'; // POST {email, password}
  static const String logout = '/logout'; // POST (butuh Bearer token)
  static const String profile = '/profile'; // GET (butuh Bearer token)
  static const String updateProfile = '/profile'; // PUT (butuh Bearer token)
  static const String uploadAvatar = '/profile/avatar'; // POST multipart (butuh Bearer token)
  static const String deleteAvatar = '/profile/avatar'; // DELETE (butuh Bearer token)

  // Categories
  static const String categories = '/categories'; // GET list, POST create (admin)
  static const String categoryById = '/categories'; // GET /{id}, PUT /{id}, DELETE /{id} (admin)

  // Products
  static const String products = '/products'; // GET list, POST create (admin)
  static const String productById = '/products'; // GET /{id}, PUT /{id}, DELETE /{id} (admin)
  static const String productSearch = '/products/search'; // GET ?keyword=
  static const String productsByCategory = '/products/category'; // GET /{categoryId}

  // Cart (butuh Bearer token)
  static const String cart = '/cart'; // GET, DELETE clear
  static const String cartItems = '/cart/items'; // POST add, PUT /{id} update, DELETE /{id} remove

  // Histories (butuh Bearer token)
  static const String histories = '/histories'; // GET list
  static const String historyById = '/histories'; // GET /{id}

  // Notifications (butuh Bearer token)
  static const String notifications = '/notifications'; // GET list, DELETE clear all
  static const String notificationById = '/notifications'; // GET /{id}, PUT /{id}/read, DELETE /{id}

  /// Timeout default request.
  static const Duration timeout = Duration(seconds: 15);
}