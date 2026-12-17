import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rentory/core/auth/auth_state.dart';
import 'package:rentory/core/theme/app_theme.dart';
import 'package:rentory/data/mock/vendor_mock.dart';
import 'package:rentory/data/models/user.dart';
import 'package:rentory/data/providers/vendor_providers.dart';
import 'package:rentory/presentation/vendor/vendor_dashboard_screen.dart';

import 'helpers/real_fonts.dart';

/// Sesi login tetap sebagai pemilik toko Roda Bebas (vnd_004).
class _LoggedInVendor extends AuthNotifier {
  @override
  AuthState build() => const Authenticated(User(
        id: '99',
        email: 'toko@rentory.test',
        nama: 'Pemilik Toko',
        noHp: '081234567890',
        role: 'pengusaha',
        isVerified: true,
        status: 'aktif',
        vendorId: 'vnd_004',
      ));
}

void main() {
  setUpAll(() async {
    await loadRealFonts();
    await initializeDateFormatting('id_ID', null);
  });

  // Ukuran layar HP umum (logical px) + teks diperbesar (pengaturan aksesibilitas).
  const sizes = {'HP 360x740': Size(360, 740), 'HP 412x915': Size(412, 915)};
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    for (final textScale in [1.0, 1.3]) {
      testWidgets('Dashboard Toko tanpa overflow [$name, teks x$textScale]', (tester) async {
        tester.view.physicalSize = size * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        // Create a test vendor with a local asset logo to avoid network image loading issues
        final testVendor = mockVendors.last.copyWith(
          logo: 'assets/logos/test_logo.png', // Use local asset for testing
        );

        await tester.pumpWidget(ProviderScope(
          overrides: [
            authStateProvider.overrideWith(_LoggedInVendor.new),
            currentVendorProvider.overrideWith((ref) async => testVendor),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: const VendorDashboardScreen(),
          ),
        ));
        await tester.pumpAndSettle();

        expect(find.text('Menu Cepat'), findsOneWidget);
        // Overflow ("BOTTOM OVERFLOWED BY ...") dilaporkan sebagai exception saat layout.
        expect(tester.takeException(), isNull);
      });
    }
  }
}
