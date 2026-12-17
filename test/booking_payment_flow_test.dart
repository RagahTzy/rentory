// Alur penyewa ↔ toko ↔ admin di atas Hive sungguhan (folder sementara).
//
// Mengunci bug yang ditemukan di branch ragah:
// - booking baru tersimpan ke Hive tapi "Booking Saya" & Kelola Booking membaca
//   booking_mock (in-memory) → booking baru tidak pernah muncul;
// - totalPaid diisi DP saat booking dibuat → "Bayar DP" tidak pernah muncul;
// - verifikasi pembayaran tidak menambah totalPaid booking;
// - booking ditolak tetap memblokir jadwal;
// - admin selalu melihat 0 toko & approve/tolak tidak tersimpan.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:rentory/core/auth/auth_state.dart';
import 'package:rentory/core/constants/app_constants.dart';
import 'package:rentory/data/mock/vendor_mock.dart';
import 'package:rentory/data/models/booking.dart';
import 'package:rentory/data/models/user.dart';
import 'package:rentory/data/models/vendor.dart';
import 'package:rentory/data/services/booking_service.dart';
import 'package:rentory/data/services/payment_service.dart';
import 'package:rentory/data/services/rental_hive_service.dart';
import 'package:rentory/data/services/vendor_service.dart';
import 'package:rentory/presentation/admin/admin_dashboard_screen.dart';
import 'package:rentory/presentation/booking/booking_providers.dart';

class _Renter extends AuthNotifier {
  @override
  AuthState build() => const Authenticated(User(
        id: '501',
        email: 'penyewa@rentory.test',
        nama: 'Penyewa Uji',
        noHp: '081200000000',
        role: 'penyewa',
        isVerified: true,
        status: 'aktif',
      ));
}

void main() {
  late Directory hiveDir;

  setUp(() async {
    hiveDir = await Directory.systemTemp.createTemp('rentory_flow_test');
    Hive.init(hiveDir.path);
    await VendorService.openBox();
    await RentalHiveService.initBoxes();
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await Hive.close();
    await hiveDir.delete(recursive: true);
  });

  Future<String> createBooking({DateTime? start, DateTime? end}) async {
    final s = start ?? DateTime(2027, 1, 10);
    final e = end ?? DateTime(2027, 1, 12);
    final booking = await BookingService.createBooking(
      userId: '501',
      vendorId: 'vnd_001',
      productId: '777',
      qty: 1,
      startDate: s,
      endDate: e,
      pickupOption: AppConstants.opsiAmbilDiToko,
      deliveryFee: 0,
      subtotal: 300000,
      depositPercent: 30,
      depositAmount: 90000,
      totalPaid: 0,
    );
    return booking.id;
  }

  test('booking baru muncul di Booking Saya (provider membaca Hive)', () async {
    final id = await createBooking();
    final container = ProviderContainer(overrides: [authStateProvider.overrideWith(_Renter.new)]);
    addTearDown(container.dispose);

    final mine = await container.read(myBookingsProvider.future);
    expect(mine.map((b) => b.id), contains(id));

    final vendorSide = await container.read(vendorBookingsProvider('vnd_001').future);
    expect(vendorSide.map((b) => b.id), contains(id));
    // Isolasi toko: toko lain tidak melihat booking ini.
    final otherVendor = await container.read(vendorBookingsProvider('vnd_002').future);
    expect(otherVendor.map((b) => b.id), isNot(contains(id)));
  });

  test('konfirmasi → sewa dibuat, DP bisa dibayar, verifikasi menambah totalPaid', () async {
    final id = await createBooking();

    await BookingService.updateBookingStatus(id, AppConstants.bookingDikonfirmasi);
    final confirmed = (await BookingService.getBookingById(id))!;
    final rental = await BookingService.createRentalFromBooking(confirmed);
    expect((await BookingService.getRentalByBooking(id))?.id, rental.id);

    // Belum ada yang dibayar → tombol Bayar DP harus muncul.
    expect(confirmed.canPayDP, isTrue);

    final payment = await PaymentService.createPayment(
      rentalId: rental.id,
      bookingId: id,
      userId: '501',
      vendorId: 'vnd_001',
      type: AppConstants.paymentDP,
      amount: confirmed.depositAmount,
    );
    // Belum ada bukti → belum masuk daftar verifikasi toko.
    expect((await PaymentService.getPendingPayments(vendorId: 'vnd_001')).map((p) => p.id),
        isNot(contains(payment.id)));

    await PaymentService.uploadProof(paymentId: payment.id, proofUrl: 'https://example.com/bukti.jpg', notes: 'transfer BCA');
    final pending = await PaymentService.getPendingPayments(vendorId: 'vnd_001');
    expect(pending.map((p) => p.id), contains(payment.id));
    expect(pending.firstWhere((p) => p.id == payment.id).notes, 'transfer BCA');

    final verified = await PaymentService.verifyPayment(paymentId: payment.id, approved: true, verifiedBy: 'vendor');
    expect(verified.verifiedBy, 'vendor');

    final after = (await BookingService.getBookingById(id))!;
    expect(after.totalPaid, 90000);
    expect(after.canPayDP, isFalse);
    expect(after.canPayFull, isTrue);
    expect((await BookingService.getRentalById(rental.id))!.totalPaid, 90000);
  });

  test('booking ditolak/dibatalkan tidak memblokir jadwal; bentrok dihitung inklusif', () async {
    final id = await createBooking(start: DateTime(2027, 2, 1), end: DateTime(2027, 2, 5));
    final dummyProductArgs = (DateTime(2027, 2, 5), DateTime(2027, 2, 7));

    // Mulai di hari terakhir booking lain = bentrok.
    expect(await RentalHiveService.isProductAvailable('777', dummyProductArgs.$1, dummyProductArgs.$2), isFalse);

    await BookingService.updateBookingStatus(id, AppConstants.bookingDitolak, notes: 'stok habis');
    expect(await RentalHiveService.isProductAvailable('777', dummyProductArgs.$1, dummyProductArgs.$2), isTrue);
  });

  test('admin: semua toko terbaca & approve/tolak tersimpan ke Hive', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final overview = await container.read(adminOverviewProvider.future);
    expect(overview.vendors.length, greaterThanOrEqualTo(mockVendors.length));
    expect(overview.bookings, isNotEmpty); // data contoh dari Hive

    final pending = mockVendors.firstWhere((v) => v.statusVerifikasi == AppConstants.statusMenunggu);
    await VendorService.setVerificationStatus(pending, AppConstants.statusAktif);
    expect((await VendorService.findByUserId(pending.userId))?.isActive, isTrue);
    expect(VendorService.activeVendorsNow().map((v) => v.id), contains(pending.id));

    await VendorService.setVerificationStatus(pending, AppConstants.statusDitolak, alasan: 'dokumen kurang');
    final rejected = VendorService.vendorById(pending.id)!;
    expect(rejected.statusVerifikasi, AppConstants.statusDitolak);
    expect(rejected.alasanTolak, 'dokumen kurang');
    expect(VendorService.activeVendorsNow().map((v) => v.id), isNot(contains(pending.id)));
  });

  test('perubahan Profil Toko terlihat di layar penyewa (vendorById membaca Hive)', () async {
    final toko = mockVendors.first;
    await VendorService.saveVendor(toko.copyWith(namaToko: 'Kamera Jaya Baru', tarifDendaPerHari: 75000));
    expect(VendorService.vendorById(toko.id)?.namaToko, 'Kamera Jaya Baru');
    expect(VendorService.vendorById(toko.id)?.tarifDendaPerHari, 75000);
  });
}
