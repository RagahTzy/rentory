class ApiConstants {
  static const String baseUrl = 'https://mola.forloop.my.id/api';

  static const String apiKey = 'moL@-2026';

  static const String register = '/register';
  static const String login = '/login';
  static const String logout = '/logout';
  static const String profile = '/profile';
  static const String updateProfile = '/profile';
  static const String uploadAvatar = '/profile/avatar';
  static const String deleteAvatar = '/profile/avatar';

  static const String categories = '/categories';
  static const String categoryById = '/categories';

  static const String products = '/products';
  static const String productById = '/products';
  static const String productSearch = '/products/search';
  static const String productsByCategory = '/products/category';

  static const String cart = '/cart';
  static const String cartItems = '/cart/items';

  static const String histories = '/histories';
  static const String historyById = '/histories';

  static const String notifications = '/notifications';
  static const String notificationById = '/notifications';

  static const Duration timeout = Duration(seconds: 15);
}
