// Cek tampilan layar utama di HP kecil (360 dp) dengan huruf 100% & 130%:
// tidak boleh overflow / error render. Data: Hive sementara berisi data contoh
// + katalog palsu (tanpa jaringan).
//
// Untuk melihat hasilnya sebagai gambar:
//   flutter test test/screens_layout_test.dart --dart-define=SHOT_DIR=<folder>
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rentory/core/auth/auth_state.dart';
import 'package:rentory/core/constants/app_constants.dart';
import 'package:rentory/core/theme/app_theme.dart';
import 'package:rentory/data/models/api_models.dart';
import 'package:rentory/data/models/product.dart';
import 'package:rentory/data/models/user.dart';
import 'package:rentory/data/services/platform_service.dart';
import 'package:rentory/data/services/product_service.dart';
import 'package:rentory/data/services/rental_hive_service.dart';
import 'package:rentory/data/services/vendor_service.dart';
import 'package:rentory/presentation/admin/admin_dashboard_screen.dart';
import 'package:rentory/presentation/admin/categories_screen.dart';
import 'package:rentory/presentation/admin/disputes_screen.dart';
import 'package:rentory/presentation/admin/moderation_screen.dart';
import 'package:rentory/presentation/admin/vendor_verification_screen.dart';
import 'package:rentory/presentation/booking/booking_create_screen.dart';
import 'package:rentory/presentation/booking/booking_detail_screen.dart';
import 'package:rentory/presentation/booking/my_bookings_screen.dart';
import 'package:rentory/presentation/chat/chat_list_screen.dart';
import 'package:rentory/presentation/chat/chat_room_screen.dart';
import 'package:rentory/presentation/home/home_screen.dart';
import 'package:rentory/presentation/notifications/notification_screen.dart';
import 'package:rentory/presentation/payment/payment_screen.dart';
import 'package:rentory/presentation/payment/upload_proof_screen.dart';
import 'package:rentory/presentation/product/favorites_screen.dart';
import 'package:rentory/presentation/product/product_detail_screen.dart';
import 'package:rentory/presentation/product/product_search_screen.dart';
import 'package:rentory/presentation/profile/edit_profile_screen.dart';
import 'package:rentory/presentation/profile/profile_screen.dart';
import 'package:rentory/presentation/profile/switch_role_screen.dart';
import 'package:rentory/presentation/rental/my_rentals_screen.dart';
import 'package:rentory/presentation/rental/rental_detail_screen.dart';
import 'package:rentory/presentation/rental/return_screen.dart';
import 'package:rentory/presentation/review/review_list_screen.dart';
import 'package:rentory/presentation/vendor/bookings/vendor_bookings_screen.dart';
import 'package:rentory/presentation/vendor/payments/vendor_payments_screen.dart';
import 'package:rentory/presentation/vendor/products/vendor_products_screen.dart';
import 'package:rentory/presentation/vendor/vendor_customers_screen.dart';
import 'package:rentory/presentation/vendor/vendor_dashboard_screen.dart';
import 'package:rentory/presentation/vendor/vendor_maintenance_screen.dart';
import 'package:rentory/presentation/vendor/vendor_pending_screen.dart';
import 'package:rentory/presentation/vendor/vendor_rentals_screen.dart';
import 'package:rentory/presentation/vendor/vendor_reports_screen.dart';
import 'package:rentory/presentation/vendor/vendor_reviews_screen.dart';

import 'helpers/real_fonts.dart';

const _shotDir = String.fromEnvironment('SHOT_DIR');

User _user(String id, String role, {String? vendorId}) => User(
      id: id,
      email: 'u$id@rentory.test',
      nama: role == 'admin' ? 'Admin Rentory' : 'Pengguna $id',
      noHp: '081234567890',
      role: role,
      isVerified: true,
      status: 'aktif',
      vendorId: vendorId,
    );

// Data contoh di Hive milik user '16' (penyewa), toko vnd_004 (user 76).
class _Renter extends AuthNotifier {
  @override
  AuthState build() => Authenticated(_user('16', 'penyewa'));
}

class _Owner extends AuthNotifier {
  @override
  AuthState build() => Authenticated(_user('76', 'pengusaha', vendorId: 'vnd_004'));
}

class _Admin extends AuthNotifier {
  @override
  AuthState build() => Authenticated(_user('1', 'admin'));
}

Product _product(String id, String vendorId, String nama) => Product(
      id: id,
      vendorId: vendorId,
      categoryId: '1',
      nama: nama,
      deskripsi: 'Deskripsi produk contoh yang cukup panjang untuk dua baris teks di layar HP.',
      foto: const [],
      hargaPerHari: 125000,
      hargaPerMinggu: 750000,
      stok: 3,
      status: AppConstants.statusTersedia,
      aturanKhusus: 'Wajib KTP asli. Kerusakan ditanggung penyewa.',
      ratingRata: 4.5,
      totalReview: 12,
      createdAt: '2026-12-01T00:00:00.000',
    );

final _catalog = Catalog(products: [
  _product('1', 'vnd_001', 'Kamera Mirrorless Sony A7 III Body Only'),
  _product('2', 'vnd_002', 'Tenda Dome Kapasitas 4 Orang'),
  _product('3', 'vnd_004', 'Proyektor Epson Full HD'),
], categories: const [], apiCategories: const [
  MolaCategory(id: 1, name: 'Elektronik', slug: 'elektronik'),
  MolaCategory(id: 2, name: 'Makanan & Minuman Ringan', slug: 'makanan'),
], apiProductCount: const {1: 3, 2: 2});

void main() {
  late Directory hiveDir;

  setUpAll(() async {
    await loadRealFonts();
    // Ikon Phosphor (dipakai AppIcons) supaya gambar hasil render terbaca.
    final root = Platform.environment['LOCALAPPDATA'];
    for (final (file, family) in [('Phosphor', 'PhosphorRegular'), ('Phosphor-Fill', 'PhosphorFill')]) {
      final font = File('$root/Pub/Cache/hosted/pub.dev/phosphor_flutter-2.1.0/lib/fonts/$file.ttf');
      if (font.existsSync()) {
        await (FontLoader('packages/phosphor_flutter/$family')
              ..addFont(Future.value(ByteData.sublistView(font.readAsBytesSync()))))
            .load();
      }
    }
    await initializeDateFormatting('id_ID', null);
    hiveDir = await Directory.systemTemp.createTemp('rentory_layout');
    Hive.init(hiveDir.path);
    await VendorService.openBox();
    await RentalHiveService.initBoxes();
    await PlatformService.openBox();
    // Contoh data fitur baru: perbaikan barang & sengketa sewa rtl_001.
    await PlatformService.startMaintenance(
        vendorId: 'vnd_004', productId: '3', description: 'Lampu proyektor redup, ganti bohlam', cost: 350000);
    await PlatformService.createDispute(
      rentalId: 'rtl_001',
      vendorId: 'vnd_004',
      renterId: '16',
      reporterId: '16',
      reporterName: 'Pengguna 16',
      reporterRole: 'penyewa',
      category: 'kerusakan',
      description: 'Barang yang diterima ada goresan panjang di bodi dan tidak sesuai foto.',
    );
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
    await Hive.close();
    await hiveDir.delete(recursive: true);
  });

  final screens = <String, (AuthNotifier Function(), Widget Function())>{
    'home': (_Renter.new, () => const HomeScreen()),
    'search': (_Renter.new, () => const ProductSearchScreen()),
    'product_detail': (_Renter.new, () => const ProductDetailScreen(productId: '1')),
    'booking_create': (_Renter.new, () => const BookingCreateScreen(productId: '1')),
    'my_bookings': (_Renter.new, () => const MyBookingsScreen()),
    'booking_detail': (_Renter.new, () => const BookingDetailScreen(bookingId: 'bkg_002')),
    'payment_booking': (_Renter.new, () => const PaymentScreen(bookingId: 'bkg_002')),
    'upload_proof': (_Renter.new, () => const UploadProofScreen(rentalId: 'bkg_001', paymentId: 'pay_001')),
    'my_rentals': (_Renter.new, () => const MyRentalsScreen()),
    'rental_detail': (_Renter.new, () => const RentalDetailScreen(rentalId: 'rtl_001')),
    'notifications': (_Renter.new, () => const NotificationScreen()),
    'profile': (_Renter.new, () => const ProfileScreen()),
    'edit_profile': (_Renter.new, () => const EditProfileScreen()),
    'reviews_vendor': (_Renter.new, () => const ReviewListScreen(vendorId: 'vnd_004', title: 'Review Toko')),
    'favorites': (_Renter.new, () => const FavoritesScreen()),
    'switch_role': (_Renter.new, () => const SwitchRoleScreen()),
    'chat_list': (_Renter.new, () => const ChatListScreen()),
    'chat_room': (_Renter.new, () => const ChatRoomScreen(chatKey: 'rental_rtl_001')),
    'vendor_dashboard': (_Owner.new, () => const VendorDashboardScreen()),
    'vendor_bookings': (_Owner.new, () => const VendorBookingsScreen()),
    'vendor_rentals': (_Owner.new, () => const VendorRentalsScreen()),
    'vendor_products': (_Owner.new, () => const VendorProductsScreen()),
    'vendor_payments': (_Owner.new, () => const VendorPaymentsScreen()),
    'return': (_Owner.new, () => const ReturnScreen(rentalId: 'rtl_001')),
    'vendor_customers': (_Owner.new, () => const VendorCustomersScreen()),
    'vendor_maintenance': (_Owner.new, () => const VendorMaintenanceScreen()),
    'vendor_reports': (_Owner.new, () => const VendorReportsScreen()),
    'vendor_reviews': (_Owner.new, () => const VendorReviewsScreen()),
    'vendor_pending': (_Owner.new, () => const VendorPendingScreen()),
    'owner_chat_list': (_Owner.new, () => const ChatListScreen()),
    'admin_dashboard': (_Admin.new, () => const AdminDashboardScreen()),
    'vendor_verification': (_Admin.new, () => const VendorVerificationScreen()),
    'admin_moderation': (_Admin.new, () => const ModerationScreen()),
    'admin_disputes': (_Admin.new, () => const DisputesScreen()),
    'admin_categories': (_Admin.new, () => const CategoriesScreen()),
  };

  for (final MapEntry(key: name, value: (auth, screen)) in screens.entries) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('$name tanpa overflow [360x740, huruf x$scale]', (tester) async {
        tester.view.physicalSize = const Size(360, 740) * 3;
        tester.view.devicePixelRatio = 3;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        // Kumpulkan SEMUA error render (overflow dll.) beserta detailnya.
        final errors = <String>[];
        final previous = FlutterError.onError;
        // Gambar jaringan selalu gagal di test (HTTP 400): bukan bug tampilan.
        FlutterError.onError = (d) {
          if (d.library == 'image resource service') return;
          errors.add(d.toString().split('\n').take(12).join('\n'));
        };
        addTearDown(() => FlutterError.onError = previous);

        final router = GoRouter(
          initialLocation: '/x',
          routes: [GoRoute(path: '/x', builder: (_, _) => screen())],
        );
        await tester.pumpWidget(ProviderScope(
          overrides: [
            authStateProvider.overrideWith(auth),
            catalogProvider.overrideWith((ref) async => _catalog),
            productDetailProvider.overrideWith((ref, id) async => _catalog.byId(id) ?? _catalog.products.first),
          ],
          child: RepaintBoundary(
            child: MaterialApp.router(theme: AppTheme.lightTheme, routerConfig: router),
          ),
        ));
        for (var i = 0; i < 6; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
          await tester.pump(const Duration(milliseconds: 100));
        }

        if (_shotDir.isNotEmpty) {
          final boundary = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
          await tester.runAsync(() async {
            final image = await boundary.toImage(pixelRatio: 1.5);
            final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
            File('$_shotDir/${name}_x$scale.png').writeAsBytesSync(bytes!.buffer.asUint8List());
          });
        }

        FlutterError.onError = previous;
        expect(errors, isEmpty, reason: errors.join('\n---\n'));
      });
    }
  }
}
