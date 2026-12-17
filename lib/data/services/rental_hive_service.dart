// lib/data/services/rental_hive_service.dart
//
// Rental Hive Service - persistent local storage for booking, rental, payment, review, notification, chat data.
// Uses JSON storage in Hive boxes (like vendor_service) for persistence across app restarts.
// No Hive adapters needed - stores data as Map<String, dynamic>.

import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/booking.dart';
import '../../data/models/rental.dart';
import '../../data/models/payment.dart';
import '../../data/models/review.dart';
import '../../data/models/notification.dart';
import '../../data/models/chat.dart';
import 'platform_service.dart';

class RentalHiveService {
  static const String _bookingBoxName = 'bookings';
  static const String _rentalBoxName = 'rentals';
  static const String _paymentBoxName = 'payments';
  static const String _reviewBoxName = 'reviews';
  static const String _notificationBoxName = 'notifications';
  static const String _chatRoomBoxName = 'chat_rooms';
  static const String _chatMessageBoxName = 'chat_messages';

  static Box<Map<dynamic, dynamic>>? _bookingBox;
  static Box<Map<dynamic, dynamic>>? _rentalBox;
  static Box<Map<dynamic, dynamic>>? _paymentBox;
  static Box<Map<dynamic, dynamic>>? _reviewBox;
  static Box<Map<dynamic, dynamic>>? _notificationBox;
  static Box<Map<dynamic, dynamic>>? _chatRoomBox;
  static Box<Map<dynamic, dynamic>>? _chatMessageBox;

  /// Initialize all boxes. Call once in main.dart after Hive.initFlutter()
  static Future<void> initBoxes() async {
    _bookingBox = await Hive.openBox<Map<dynamic, dynamic>>(_bookingBoxName);
    _rentalBox = await Hive.openBox<Map<dynamic, dynamic>>(_rentalBoxName);
    _paymentBox = await Hive.openBox<Map<dynamic, dynamic>>(_paymentBoxName);
    _reviewBox = await Hive.openBox<Map<dynamic, dynamic>>(_reviewBoxName);
    _notificationBox = await Hive.openBox<Map<dynamic, dynamic>>(_notificationBoxName);
    _chatRoomBox = await Hive.openBox<Map<dynamic, dynamic>>(_chatRoomBoxName);
    _chatMessageBox = await Hive.openBox<Map<dynamic, dynamic>>(_chatMessageBoxName);

    // Seed initial mock data if boxes are empty
    await _seedMockDataIfEmpty();
  }

  static Box<Map<dynamic, dynamic>> get bookingBox {
    if (_bookingBox == null || !_bookingBox!.isOpen) {
      throw Exception('Booking box not initialized. Call RentalHiveService.initBoxes() first.');
    }
    return _bookingBox!;
  }

  static Box<Map<dynamic, dynamic>> get rentalBox {
    if (_rentalBox == null || !_rentalBox!.isOpen) {
      throw Exception('Rental box not initialized. Call RentalHiveService.initBoxes() first.');
    }
    return _rentalBox!;
  }

  static Box<Map<dynamic, dynamic>> get paymentBox {
    if (_paymentBox == null || !_paymentBox!.isOpen) {
      throw Exception('Payment box not initialized. Call RentalHiveService.initBoxes() first.');
    }
    return _paymentBox!;
  }

  static Box<Map<dynamic, dynamic>> get reviewBox {
    if (_reviewBox == null || !_reviewBox!.isOpen) {
      throw Exception('Review box not initialized. Call RentalHiveService.initBoxes() first.');
    }
    return _reviewBox!;
  }

  static Box<Map<dynamic, dynamic>> get notificationBox {
    if (_notificationBox == null || !_notificationBox!.isOpen) {
      throw Exception('Notification box not initialized. Call RentalHiveService.initBoxes() first.');
    }
    return _notificationBox!;
  }

  static Box<Map<dynamic, dynamic>> get chatRoomBox {
    if (_chatRoomBox == null || !_chatRoomBox!.isOpen) {
      throw Exception('Chat room box not initialized. Call RentalHiveService.initBoxes() first.');
    }
    return _chatRoomBox!;
  }

  static Box<Map<dynamic, dynamic>> get chatMessageBox {
    if (_chatMessageBox == null || !_chatMessageBox!.isOpen) {
      throw Exception('Chat message box not initialized. Call RentalHiveService.initBoxes() first.');
    }
    return _chatMessageBox!;
  }

  /// Isi data contoh (booking/sewa/pembayaran/review/notifikasi/chat) jika box masih kosong
  static Future<void> _seedMockDataIfEmpty() async {
    if (bookingBox.isEmpty) {
      final mockBookings = _createMockBookings();
      for (var b in mockBookings) {
        await bookingBox.put(b.id, b.toJson());
      }
    }
    
    if (rentalBox.isEmpty) {
      final mockRentals = _createMockRentals();
      for (var r in mockRentals) {
        await rentalBox.put(r.id, r.toJson());
      }
    }
    
    if (paymentBox.isEmpty) {
      final mockPayments = _createMockPayments();
      for (var p in mockPayments) {
        await paymentBox.put(p.id, p.toJson());
      }
    }

    if (reviewBox.isEmpty) {
      final mockReviews = _createMockReviews();
      for (var r in mockReviews) {
        await reviewBox.put(r.id, r.toJson());
      }
    }

    if (notificationBox.isEmpty) {
      final mockNotifications = _createMockNotifications();
      for (var n in mockNotifications) {
        await notificationBox.put(n.id, n.toJson());
      }
    }

    if (chatRoomBox.isEmpty) {
      final mockChatRooms = _createMockChatRooms();
      for (var c in mockChatRooms) {
        await chatRoomBox.put(c.key, c.toJson());
      }
    }
  }

  static List<ChatRoom> _createMockChatRooms() {
    final now = DateTime.now();
    return [
      ChatRoom(
        key: 'rental_rtl_001',
        type: 'rental',
        referenceId: 'rtl_001',
        participant1Id: '16',
        participant2Id: 'vnd_004',
        participant1Name: 'Penyewa',
        participant2Name: 'Toko Outdoor',
        lastMessage: 'Terima kasih, barang sudah sampai',
        lastMessageAt: now.subtract(const Duration(hours: 1)).toIso8601String(),
        unreadCount1: 0,
        unreadCount2: 1,
        createdAt: now.subtract(const Duration(days: 2)).toIso8601String(),
      ),
    ];
  }

  static List<Booking> _createMockBookings() {
    final now = DateTime.now();
    return [
      Booking(
        id: 'bkg_001',
        userId: '16',
        vendorId: 'vnd_001',
        productId: '1',
        qty: 1,
        startDate: now.add(const Duration(days: 2)).toIso8601String(),
        endDate: now.add(const Duration(days: 5)).toIso8601String(),
        status: AppConstants.bookingMenunggu,
        pickupOption: AppConstants.opsiAmbilDiToko,
        deliveryAddress: null,
        deliveryFee: 0,
        subtotal: 300000,
        depositPercent: 30,
        depositAmount: 90000,
        totalPaid: 90000,
        notes: 'Butuh untuk event prewedding',
        createdAt: now.subtract(const Duration(days: 1)).toIso8601String(),
        updatedAt: now.subtract(const Duration(days: 1)).toIso8601String(),
      ),
      Booking(
        id: 'bkg_002',
        userId: '16',
        vendorId: 'vnd_002',
        productId: '2',
        qty: 2,
        startDate: now.add(const Duration(days: 10)).toIso8601String(),
        endDate: now.add(const Duration(days: 14)).toIso8601String(),
        status: AppConstants.bookingDikonfirmasi,
        pickupOption: AppConstants.opsiDiantar,
        deliveryAddress: 'Jl. Cihampelas No. 50, Bandung',
        deliveryFee: 25000,
        subtotal: 500000,
        depositPercent: 25,
        depositAmount: 125000,
        totalPaid: 150000,
        notes: 'Camping gunung',
        createdAt: now.subtract(const Duration(days: 3)).toIso8601String(),
        updatedAt: now.subtract(const Duration(days: 1)).toIso8601String(),
      ),
      Booking(
        id: 'bkg_003',
        userId: '16',
        vendorId: 'vnd_004',
        productId: '3',
        qty: 1,
        startDate: now.subtract(const Duration(days: 2)).toIso8601String(),
        endDate: now.add(const Duration(days: 1)).toIso8601String(),
        status: AppConstants.bookingDikonfirmasi,
        pickupOption: AppConstants.opsiAmbilDiToko,
        deliveryAddress: null,
        deliveryFee: 0,
        subtotal: 200000,
        depositPercent: 20,
        depositAmount: 40000,
        totalPaid: 40000,
        notes: '',
        createdAt: now.subtract(const Duration(days: 5)).toIso8601String(),
        updatedAt: now.subtract(const Duration(days: 2)).toIso8601String(),
      ),
    ];
  }

  static List<Rental> _createMockRentals() {
    final now = DateTime.now();
    return [
      Rental(
        id: 'rtl_001',
        bookingId: 'bkg_003',
        userId: '16',
        vendorId: 'vnd_004',
        productId: '3',
        qty: 1,
        startDate: now.subtract(const Duration(days: 2)).toIso8601String(),
        endDate: now.add(const Duration(days: 1)).toIso8601String(),
        actualStartDate: now.subtract(const Duration(days: 2, hours: 2)).toIso8601String(),
        actualEndDate: null,
        status: AppConstants.rentalAktif,
        pickupOption: AppConstants.opsiAmbilDiToko,
        deliveryAddress: null,
        deliveryFee: 0,
        subtotal: 200000,
        depositAmount: 40000,
        totalPaid: 200000,
        lateFee: 0,
        damageFee: 0,
        notes: '',
        handoverPhotoUrl: null,
        returnPhotoUrl: null,
        createdAt: now.subtract(const Duration(days: 2)).toIso8601String(),
        updatedAt: now.subtract(const Duration(days: 2)).toIso8601String(),
      ),
    ];
  }

  static List<Payment> _createMockPayments() {
    final now = DateTime.now();
    return [
      Payment(
        id: 'pay_001',
        rentalId: null,
        bookingId: 'bkg_001',
        userId: '16',
        vendorId: 'vnd_001',
        type: AppConstants.paymentDP,
        amount: 90000,
        status: AppConstants.payPending,
        proofUrl: null,
        verifiedAt: null,
        verifiedBy: null,
        notes: 'DP Booking #bkg_001',
        createdAt: now.subtract(const Duration(days: 1)).toIso8601String(),
      ),
      Payment(
        id: 'pay_002',
        rentalId: null,
        bookingId: 'bkg_002',
        userId: '16',
        vendorId: 'vnd_002',
        type: AppConstants.paymentDP,
        amount: 150000,
        status: AppConstants.payVerified,
        proofUrl: 'https://example.com/bukti1.jpg',
        verifiedAt: now.subtract(const Duration(hours: 2)).toIso8601String(),
        verifiedBy: 'admin',
        notes: 'DP Booking #bkg_002',
        createdAt: now.subtract(const Duration(days: 2)).toIso8601String(),
      ),
      Payment(
        id: 'pay_003',
        rentalId: 'rtl_001',
        bookingId: 'bkg_003',
        userId: '16',
        vendorId: 'vnd_004',
        type: AppConstants.paymentPelunasan,
        amount: 160000,
        status: AppConstants.payVerified,
        proofUrl: 'https://example.com/bukti2.jpg',
        verifiedAt: now.subtract(const Duration(days: 1)).toIso8601String(),
        verifiedBy: 'admin',
        notes: 'Pelunasan Rental #rtl_001',
        createdAt: now.subtract(const Duration(days: 2)).toIso8601String(),
      ),
    ];
  }

  static List<Review> _createMockReviews() {
    final now = DateTime.now();
    return [
      Review(
        id: 'rev_001',
        rentalId: 'rtl_001',
        bookingId: 'bkg_003',
        userId: '16',
        vendorId: 'vnd_004',
        productId: '3',
        rating: 5,
        comment: 'Barang bagus, pengusaha ramah, proses cepat!',
        createdAt: now.subtract(const Duration(days: 1)).toIso8601String(),
      ),
    ];
  }

  static List<Notification> _createMockNotifications() {
    final now = DateTime.now();
    return [
      Notification(
        id: 'notif_001',
        userId: '16',
        title: 'Booking Dikonfirmasi',
        body: 'Booking #bkg_002 telah dikonfirmasi oleh pengusaha',
        type: 'booking_confirmed',
        referenceId: 'bkg_002',
        referenceType: 'booking',
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 2)).toIso8601String(),
      ),
      Notification(
        id: 'notif_002',
        userId: '16',
        title: 'Pembayaran Terverifikasi',
        body: 'DP Booking #bkg_002 telah diverifikasi admin',
        type: 'payment_verified',
        referenceId: 'pay_002',
        referenceType: 'payment',
        isRead: true,
        createdAt: now.subtract(const Duration(days: 1)).toIso8601String(),
      ),
      Notification(
        id: 'notif_003',
        userId: '16',
        title: 'Barang Siap Diambil',
        body: 'Sewa #rtl_001 siap untuk diambil di toko',
        type: 'handover_ready',
        referenceId: 'rtl_001',
        referenceType: 'rental',
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 5)).toIso8601String(),
      ),
    ];
  }

  // Helper: Convert Map to Model
  static Booking _mapToBooking(Map<dynamic, dynamic> map) {
    return Booking.fromJson(Map<String, dynamic>.from(map));
  }

  static Rental _mapToRental(Map<dynamic, dynamic> map) {
    return Rental.fromJson(Map<String, dynamic>.from(map));
  }

  static Payment _mapToPayment(Map<dynamic, dynamic> map) {
    return Payment.fromJson(Map<String, dynamic>.from(map));
  }

  static Review _mapToReview(Map<dynamic, dynamic> map) {
    return Review.fromJson(Map<String, dynamic>.from(map));
  }

  static Notification _mapToNotification(Map<dynamic, dynamic> map) {
    return Notification.fromJson(Map<String, dynamic>.from(map));
  }

  static ChatRoom _mapToChatRoom(Map<dynamic, dynamic> map) {
    return ChatRoom.fromJson(Map<String, dynamic>.from(map));
  }

  static ChatMessage _mapToChatMessage(Map<dynamic, dynamic> map) {
    return ChatMessage.fromJson(Map<String, dynamic>.from(map));
  }

  // ========== SEMUA DATA (admin) ==========

  static Future<List<Booking>> getAllBookings() async =>
      bookingBox.values.map(_mapToBooking).toList();

  static Future<List<Rental>> getAllRentals() async =>
      rentalBox.values.map(_mapToRental).toList();

  static Future<List<Payment>> getAllPayments() async =>
      paymentBox.values.map(_mapToPayment).toList();

  // ========== BOOKING OPERATIONS ==========

  static Future<List<Booking>> getBookingsByUser(String userId) async {
    return bookingBox.values
        .map(_mapToBooking)
        .where((b) => b.userId == userId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static Future<List<Booking>> getBookingsByVendor(String vendorId) async {
    return bookingBox.values
        .map(_mapToBooking)
        .where((b) => b.vendorId == vendorId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static Future<List<Booking>> getBookingsByProduct(String productId) async {
    return bookingBox.values
        .map(_mapToBooking)
        .where((b) => b.productId == productId)
        .toList();
  }

  static Future<Booking?> getBookingById(String id) async {
    final data = bookingBox.get(id);
    return data != null ? _mapToBooking(data) : null;
  }

  static Future<Booking> createBooking({
    required String userId,
    required String vendorId,
    required String productId,
    required int qty,
    required DateTime startDate,
    required DateTime endDate,
    required String pickupOption,
    String? deliveryAddress,
    required int deliveryFee,
    required int subtotal,
    required int depositPercent,
    required int depositAmount,
    required int totalPaid,
    String? notes,
  }) async {
    final bookingId = 'bkg_${DateTime.now().millisecondsSinceEpoch}';
    final newBooking = Booking(
      id: bookingId,
      userId: userId,
      vendorId: vendorId,
      productId: productId,
      qty: qty,
      startDate: startDate.toIso8601String(),
      endDate: endDate.toIso8601String(),
      status: AppConstants.bookingMenunggu,
      pickupOption: pickupOption,
      deliveryAddress: deliveryAddress,
      deliveryFee: deliveryFee,
      subtotal: subtotal,
      depositPercent: depositPercent,
      depositAmount: depositAmount,
      totalPaid: totalPaid,
      notes: notes ?? '',
      createdAt: DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
    );
    await bookingBox.put(bookingId, newBooking.toJson());
    return newBooking;
  }

  static Future<void> updateBookingStatus(String bookingId, String status, {String? notes}) async {
    final data = bookingBox.get(bookingId);
    if (data != null) {
      final booking = _mapToBooking(data);
      await bookingBox.put(bookingId, booking.copyWith(
        status: status,
        notes: notes ?? booking.notes,
        updatedAt: DateTime.now().toIso8601String(),
      ).toJson());
    }
  }

  static Future<void> cancelBooking(String bookingId) async {
    await updateBookingStatus(bookingId, AppConstants.bookingDibatalkan);
  }

  static Future<bool> isProductAvailable(String productId, DateTime start, DateTime end, {int qty = 1}) async {
    // Barang yang sedang diperbaiki (Maintenance toko) tidak bisa dibooking.
    if (PlatformService.activeMaintenanceNow(productId) != null) return false;
    final productBookings = await getBookingsByProduct(productId);
    for (final booking in productBookings) {
      // Booking yang batal/ditolak tidak memblokir jadwal.
      if (booking.status == AppConstants.bookingDibatalkan ||
          booking.status == AppConstants.bookingDitolak) {
        continue;
      }
      final bookingStart = DateTime.parse(booking.startDate);
      final bookingEnd = DateTime.parse(booking.endDate);
      // Inklusif: sewa yang berakhir tgl 5 bentrok dengan sewa mulai tgl 5.
      if (!start.isAfter(bookingEnd) && !end.isBefore(bookingStart)) {
        return false; // Overlap with existing booking
      }
    }
    return true;
  }

  // ========== RENTAL OPERATIONS ==========

  static Future<Rental?> getRentalByBooking(String bookingId) async {
    for (final raw in rentalBox.values) {
      final r = _mapToRental(raw);
      if (r.bookingId == bookingId) return r;
    }
    return null;
  }

  static Future<List<Rental>> getRentalsByUser(String userId) async {
    return rentalBox.values
        .map(_mapToRental)
        .where((r) => r.userId == userId)
        .toList()
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
  }

  static Future<List<Rental>> getRentalsByVendor(String vendorId) async {
    return rentalBox.values
        .map(_mapToRental)
        .where((r) => r.vendorId == vendorId)
        .toList()
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
  }

  static Future<List<Rental>> getActiveRentalsByVendor(String vendorId) async {
    return rentalBox.values
        .map(_mapToRental)
        .where((r) => r.vendorId == vendorId && r.status == AppConstants.rentalAktif)
        .toList();
  }

  static Future<Rental?> getRentalById(String id) async {
    final data = rentalBox.get(id);
    return data != null ? _mapToRental(data) : null;
  }

  static Future<Rental> createRentalFromBooking(Booking booking) async {
    final rentalId = 'rtl_${DateTime.now().millisecondsSinceEpoch}';
    final rental = Rental(
      id: rentalId,
      bookingId: booking.id,
      userId: booking.userId,
      vendorId: booking.vendorId,
      productId: booking.productId,
      qty: booking.qty,
      startDate: booking.startDate,
      endDate: booking.endDate,
      actualStartDate: DateTime.now().toIso8601String(),
      actualEndDate: null,
      status: AppConstants.rentalAktif,
      pickupOption: booking.pickupOption,
      deliveryAddress: booking.deliveryAddress,
      deliveryFee: booking.deliveryFee,
      subtotal: booking.subtotal,
      depositAmount: booking.depositAmount,
      totalPaid: booking.totalPaid,
      lateFee: 0,
      damageFee: 0,
      notes: '',
      handoverPhotoUrl: null,
      returnPhotoUrl: null,
      createdAt: DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
    );
    await rentalBox.put(rentalId, rental.toJson());
    return rental;
  }

  static Future<void> updateRentalHandover({
    required String rentalId,
    required DateTime actualStartDate,
    required String handoverPhotoUrl,
    String? notes,
  }) async {
    final data = rentalBox.get(rentalId);
    if (data != null) {
      final rental = _mapToRental(data);
      await rentalBox.put(rentalId, rental.copyWith(
        actualStartDate: actualStartDate.toIso8601String(),
        handoverPhotoUrl: handoverPhotoUrl,
        notes: notes ?? rental.notes,
        updatedAt: DateTime.now().toIso8601String(),
      ).toJson());
    }
  }

  static Future<void> updateRentalReturn({
    required String rentalId,
    required DateTime actualEndDate,
    required String returnPhotoUrl,
    required int lateFee,
    required int damageFee,
    String? notes,
  }) async {
    final data = rentalBox.get(rentalId);
    if (data != null) {
      final rental = _mapToRental(data);
      await rentalBox.put(rentalId, rental.copyWith(
        actualEndDate: actualEndDate.toIso8601String(),
        returnPhotoUrl: returnPhotoUrl,
        lateFee: lateFee,
        damageFee: damageFee,
        status: AppConstants.rentalSelesai,
        notes: notes ?? rental.notes,
        updatedAt: DateTime.now().toIso8601String(),
      ).toJson());
    }
  }

  static Future<void> updateRentalExtension({
    required String rentalId,
    required DateTime newEndDate,
    required int additionalCost,
    String? notes,
  }) async {
    final data = rentalBox.get(rentalId);
    if (data != null) {
      final rental = _mapToRental(data);
      await rentalBox.put(rentalId, rental.copyWith(
        endDate: newEndDate.toIso8601String(),
        subtotal: rental.subtotal + additionalCost,
        notes: notes ?? rental.notes,
        updatedAt: DateTime.now().toIso8601String(),
      ).toJson());
    }
  }

  // ========== PAYMENT OPERATIONS ==========

  static Future<List<Payment>> getPaymentsByRental(String rentalId) async {
    return paymentBox.values
        .map(_mapToPayment)
        .where((p) => p.rentalId == rentalId)
        .toList();
  }

  static Future<List<Payment>> getPaymentsByBooking(String bookingId) async {
    return paymentBox.values
        .map(_mapToPayment)
        .where((p) => p.bookingId == bookingId)
        .toList();
  }

  static Future<List<Payment>> getPaymentsByUser(String userId) async {
    return paymentBox.values
        .map(_mapToPayment)
        .where((p) => p.userId == userId)
        .toList();
  }

  static Future<List<Payment>> getPaymentsByVendor(String vendorId) async {
    return paymentBox.values
        .map(_mapToPayment)
        .where((p) => p.vendorId == vendorId)
        .toList();
  }

  static Future<Payment?> getPaymentById(String id) async {
    final data = paymentBox.get(id);
    return data != null ? _mapToPayment(data) : null;
  }

  static Future<Payment> uploadProof({
    required String paymentId,
    required String proofUrl,
    String? notes,
  }) async {
    final data = paymentBox.get(paymentId);
    if (data == null) throw Exception('Payment tidak ditemukan');

    final payment = _mapToPayment(data);
    final updated = payment.copyWith(
      proofUrl: proofUrl,
      notes: (notes ?? '').trim().isEmpty ? payment.notes : notes!.trim(),
      status: AppConstants.payPending, // Menunggu verifikasi
    );

    await paymentBox.put(paymentId, updated.toJson());
    return updated;
  }

  static Future<Payment> verifyPayment({
    required String paymentId,
    required bool approved,
    String? adminNotes,
    String verifiedBy = 'admin',
  }) async {
    final data = paymentBox.get(paymentId);
    if (data == null) throw Exception('Payment tidak ditemukan');

    final payment = _mapToPayment(data);
    final updated = payment.copyWith(
      status: approved ? AppConstants.payVerified : AppConstants.payRejected,
      verifiedAt: DateTime.now().toIso8601String(),
      verifiedBy: verifiedBy,
      notes: adminNotes ?? payment.notes,
    );

    await paymentBox.put(paymentId, updated.toJson());

    // Pembayaran (DP/pelunasan) yang disetujui menambah totalPaid di booking
    // dan sewa. Dulu hanya DP ke sewa → booking tetap "belum bayar".
    if (approved) {
      final now = DateTime.now().toIso8601String();
      final bookingData = payment.bookingId != null ? bookingBox.get(payment.bookingId!) : null;
      if (bookingData != null) {
        final booking = _mapToBooking(bookingData);
        await bookingBox.put(booking.id, booking.copyWith(
          totalPaid: booking.totalPaid + payment.amount,
          updatedAt: now,
        ).toJson());
      }
      final rentalData = payment.rentalId != null ? rentalBox.get(payment.rentalId!) : null;
      if (rentalData != null) {
        final rental = _mapToRental(rentalData);
        await rentalBox.put(rental.id, rental.copyWith(
          totalPaid: rental.totalPaid + payment.amount,
          updatedAt: now,
        ).toJson());
      }
    }

    return updated;
  }

  static Future<Payment> createPayment({
    String? rentalId,
    required String bookingId,
    required String userId,
    required String vendorId,
    required String type, // 'dp' | 'pelunasan' | 'denda' | 'deposit_kembali' | 'biaya_antar'
    required int amount,
    String? notes,
  }) async {
    final payment = Payment(
      id: 'pay_${DateTime.now().millisecondsSinceEpoch}',
      rentalId: rentalId,
      bookingId: bookingId,
      userId: userId,
      vendorId: vendorId,
      type: type,
      amount: amount,
      status: AppConstants.payPending,
      proofUrl: null,
      verifiedAt: null,
      verifiedBy: null,
      notes: notes ?? '',
      createdAt: DateTime.now().toIso8601String(),
    );

    await paymentBox.put(payment.id, payment.toJson());
    return payment;
  }

  static Future<List<Payment>> getPendingPayments({String? vendorId}) async {
    var payments = paymentBox.values
        .map(_mapToPayment)
        // Menunggu verifikasi = status pending DAN bukti sudah diupload.
        .where((p) => p.status == AppConstants.payPending && (p.proofUrl ?? '').isNotEmpty)
        .toList();
    if (vendorId != null) {
      payments = payments.where((p) => p.vendorId == vendorId).toList();
    }
    return payments;
  }

  static Map<String, dynamic> generateReceiptData(Payment payment) {
    final rentalData = payment.rentalId != null ? rentalBox.get(payment.rentalId!) : null;
    final bookingData = payment.bookingId != null ? bookingBox.get(payment.bookingId!) : null;

    return {
      'payment': payment.toJson(),
      'rental': rentalData != null ? _mapToRental(rentalData).toJson() : null,
      'booking': bookingData != null ? _mapToBooking(bookingData).toJson() : null,
      'generatedAt': DateTime.now().toIso8601String(),
    };
  }

  // ========== REVIEW OPERATIONS ==========

  static Future<List<Review>> getAllReviews() async => reviewBox.values.map(_mapToReview).toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// Hapus ulasan (moderasi admin).
  static Future<void> deleteReview(String reviewId) async => reviewBox.delete(reviewId);

  static Future<List<Review>> getReviewsByVendor(String vendorId) async {
    return reviewBox.values
        .map(_mapToReview)
        .where((r) => r.vendorId == vendorId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static Future<List<Review>> getReviewsByProduct(String productId) async {
    return reviewBox.values
        .map(_mapToReview)
        .where((r) => r.productId == productId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static Future<List<Review>> getReviewsByUser(String userId) async {
    return reviewBox.values
        .map(_mapToReview)
        .where((r) => r.userId == userId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static Future<List<Review>> getReviewsByRental(String rentalId) async {
    return reviewBox.values
        .map(_mapToReview)
        .where((r) => r.rentalId == rentalId)
        .toList();
  }

  static Future<Review?> getReviewById(String id) async {
    final data = reviewBox.get(id);
    return data != null ? _mapToReview(data) : null;
  }

  static Future<Review> createReview({
    required String rentalId,
    required String bookingId,
    required String userId,
    required String vendorId,
    required String productId,
    required int rating,
    String? comment,
  }) async {
    final reviewId = 'rev_${DateTime.now().millisecondsSinceEpoch}';
    final newReview = Review(
      id: reviewId,
      rentalId: rentalId,
      bookingId: bookingId,
      userId: userId,
      vendorId: vendorId,
      productId: productId,
      rating: rating.clamp(1, 5),
      comment: comment,
      createdAt: DateTime.now().toIso8601String(),
    );
    await reviewBox.put(reviewId, newReview.toJson());
    return newReview;
  }

  static Future<double> getAverageRatingByVendor(String vendorId) async {
    final reviews = await getReviewsByVendor(vendorId);
    if (reviews.isEmpty) return 0.0;
    final sum = reviews.fold<int>(0, (sum, r) => sum + r.rating);
    return sum / reviews.length;
  }

  static Future<double> getAverageRatingByProduct(String productId) async {
    final reviews = await getReviewsByProduct(productId);
    if (reviews.isEmpty) return 0.0;
    final sum = reviews.fold<int>(0, (sum, r) => sum + r.rating);
    return sum / reviews.length;
  }

  static Future<int> getTotalReviewsByVendor(String vendorId) async {
    final reviews = await getReviewsByVendor(vendorId);
    return reviews.length;
  }

  static Future<int> getTotalReviewsByProduct(String productId) async {
    final reviews = await getReviewsByProduct(productId);
    return reviews.length;
  }

  // ========== NOTIFICATION OPERATIONS ==========

  static Future<List<Notification>> getNotificationsByUser(String userId) async {
    return notificationBox.values
        .map(_mapToNotification)
        .where((n) => n.userId == userId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static Future<Notification?> getNotificationById(String id) async {
    final data = notificationBox.get(id);
    return data != null ? _mapToNotification(data) : null;
  }

  static Future<Notification> createNotification({
    required String userId,
    required String title,
    required String body,
    required String type,
    String? referenceId,
    String? referenceType,
  }) async {
    final notificationId = 'notif_${DateTime.now().millisecondsSinceEpoch}';
    final newNotification = Notification(
      id: notificationId,
      userId: userId,
      title: title,
      body: body,
      type: type,
      referenceId: referenceId,
      referenceType: referenceType,
      isRead: false,
      createdAt: DateTime.now().toIso8601String(),
    );
    await notificationBox.put(notificationId, newNotification.toJson());
    return newNotification;
  }

  static Future<void> markAsRead(String notificationId) async {
    final data = notificationBox.get(notificationId);
    if (data != null) {
      final notification = _mapToNotification(data);
      await notificationBox.put(notificationId, notification.copyWith(
        isRead: true,
      ).toJson());
    }
  }

  static Future<void> markAllAsRead(String userId) async {
    final notifications = await getNotificationsByUser(userId);
    for (final notification in notifications.where((n) => !n.isRead)) {
      await notificationBox.put(notification.id, notification.copyWith(
        isRead: true,
      ).toJson());
    }
  }

  static Future<int> getUnreadCount(String userId) async {
    final notifications = await getNotificationsByUser(userId);
    return notifications.where((n) => !n.isRead).length;
  }

  // ========== CHAT OPERATIONS ==========

  static Future<ChatRoom?> getChatRoom(String key) async {
    final data = chatRoomBox.get(key);
    return data != null ? _mapToChatRoom(data) : null;
  }

  static Future<ChatRoom> getOrCreateChatRoom({
    required String type, // 'rental' | 'booking'
    required String referenceId, // rentalId or bookingId
    required String participant1Id, // penyewa
    required String participant2Id, // pengusaha
    required String participant1Name,
    required String participant2Name,
  }) async {
    final key = '${type}_$referenceId';
    final existing = await getChatRoom(key);
    if (existing != null) return existing;

    final newRoom = ChatRoom(
      key: key,
      type: type,
      referenceId: referenceId,
      participant1Id: participant1Id,
      participant2Id: participant2Id,
      participant1Name: participant1Name,
      participant2Name: participant2Name,
      lastMessage: null,
      lastMessageAt: null,
      unreadCount1: 0,
      unreadCount2: 0,
      createdAt: DateTime.now().toIso8601String(),
    );
    await chatRoomBox.put(key, newRoom.toJson());
    return newRoom;
  }

  static Future<List<ChatRoom>> getChatRoomsForUser(String userId) async {
    return chatRoomBox.values
        .map(_mapToChatRoom)
        .where((r) => r.participant1Id == userId || r.participant2Id == userId)
        .toList()
      ..sort((a, b) {
        final aTime = a.lastMessageAt != null ? DateTime.parse(a.lastMessageAt!) : DateTime.parse(a.createdAt);
        final bTime = b.lastMessageAt != null ? DateTime.parse(b.lastMessageAt!) : DateTime.parse(b.createdAt);
        return bTime.compareTo(aTime);
      });
  }

  /// Nolkan hitungan belum dibaca untuk satu sisi percakapan.
  static Future<void> markRoomRead(String chatKey, {required bool asParticipant1}) async {
    final data = chatRoomBox.get(chatKey);
    if (data == null) return;
    final room = _mapToChatRoom(data);
    await chatRoomBox.put(
      chatKey,
      (asParticipant1 ? room.copyWith(unreadCount1: 0) : room.copyWith(unreadCount2: 0)).toJson(),
    );
  }

  static Future<List<ChatMessage>> getMessages(String chatKey, {int limit = 50}) async {
    return chatMessageBox.values
        .map(_mapToChatMessage)
        .where((m) => m.chatKey == chatKey)
        .toList()
      ..sort((a, b) => DateTime.parse(a.createdAt).compareTo(DateTime.parse(b.createdAt)));
  }

  static Future<ChatMessage> sendMessage({
    required String chatKey,
    required String senderId,
    required String senderName,
    required String senderRole,
    required String text,
    String? imageUrl,
  }) async {
    final messageId = 'msg_${DateTime.now().millisecondsSinceEpoch}';
    final newMessage = ChatMessage(
      id: messageId,
      chatKey: chatKey,
      senderId: senderId,
      senderName: senderName,
      senderRole: senderRole,
      text: text,
      imageUrl: imageUrl,
      createdAt: DateTime.now().toIso8601String(),
      isRead: false,
    );
    await chatMessageBox.put(messageId, newMessage.toJson());

    // Update chat room last message and unread count
    final roomData = chatRoomBox.get(chatKey);
    if (roomData != null) {
      final room = _mapToChatRoom(roomData);
      final isParticipant1 = senderId == room.participant1Id;
      await chatRoomBox.put(chatKey, room.copyWith(
        lastMessage: text,
        lastMessageAt: DateTime.now().toIso8601String(),
        unreadCount1: isParticipant1 ? room.unreadCount1 : room.unreadCount1 + 1,
        unreadCount2: isParticipant1 ? room.unreadCount2 + 1 : room.unreadCount2,
      ).toJson());
    }

    return newMessage;
  }

  static Future<void> markMessagesAsRead(String chatKey, String userId) async {
    final roomData = chatRoomBox.get(chatKey);
    if (roomData != null) {
      final room = _mapToChatRoom(roomData);
      final isParticipant1 = userId == room.participant1Id;
      await chatRoomBox.put(chatKey, room.copyWith(
        unreadCount1: isParticipant1 ? 0 : room.unreadCount1,
        unreadCount2: isParticipant1 ? room.unreadCount2 : 0,
      ).toJson());
    }

    // Mark individual messages as read
    final messages = await getMessages(chatKey);
    for (final msg in messages.where((m) => m.senderId != userId && !m.isRead)) {
      await chatMessageBox.put(msg.id, msg.copyWith(isRead: true).toJson());
    }
  }
}
