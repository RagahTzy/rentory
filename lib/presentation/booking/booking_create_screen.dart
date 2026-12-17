// lib/presentation/booking/booking_create_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/auth/auth_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../data/services/vendor_service.dart';
import '../../data/models/product.dart';
import '../../data/models/vendor.dart';
import '../../data/services/booking_service.dart';
import '../../data/services/product_service.dart';
import '../shared/product_image.dart';
import 'booking_providers.dart';

class BookingCreateScreen extends ConsumerStatefulWidget {
  final String productId;
  const BookingCreateScreen({super.key, required this.productId});

  @override
  ConsumerState<BookingCreateScreen> createState() => _BookingCreateScreenState();
}

class _BookingCreateScreenState extends ConsumerState<BookingCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _startDate;
  DateTime? _endDate;
  int _qty = 1;
  String _pickupOption = AppConstants.opsiAmbilDiToko;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isCheckingAvailability = false;
  bool _isAvailable = true;

  /// Opsi "Diantar": alamat tujuan (awal dari profil) & perkiraan jarak.
  /// Dulu alamat selalu teks tetap "Alamat pengiriman user" dan ongkir = 5 km.
  final _addressController = TextEditingController();
  double _distanceKm = 3;

  @override
  void initState() {
    super.initState();
    final auth = ref.read(authStateProvider);
    if (auth is Authenticated) _addressController.text = auth.user.alamat ?? '';
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  int _deliveryFee(Vendor? vendor) => _pickupOption == AppConstants.opsiDiantar && vendor != null && vendor.canAntar
      ? (vendor.biayaAntarPerKm * _distanceKm.clamp(1, vendor.radiusAntarMaxKm)).round()
      : 0;

  @override
  Widget build(BuildContext context) {
    final provider = productDetailProvider(widget.productId);
    return ref.watch(provider).when(
      loading: () => Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Buat Booking')),
        body: ApiErrorView(error: e, onRetry: () => ref.invalidate(provider)),
      ),
      data: _buildForm,
    );
  }

  Widget _buildForm(Product product) {
    final vendor = VendorService.vendorById(product.vendorId);
    final depositPercent = vendor?.persenDeposit ?? AppConstants.defaultDepositPersen;

    final days = _startDate != null && _endDate != null ? _endDate!.difference(_startDate!).inDays + 1 : 1;
    final subtotal = product.hargaPerHari * _qty * days;
    final deposit = (subtotal * depositPercent / 100).round();
    final deliveryFee = _deliveryFee(vendor);
    final totalDueNow = deposit + deliveryFee;

    // Trigger availability check when dates change
    if (_startDate != null && _endDate != null && !_isCheckingAvailability) {
      _checkAvailability(product);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Buat Booking')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Summary
              Card(
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(width: 60, height: 60, child: ProductImage.of(product, iconSize: 24)),
                  ),
                  title: Text(product.nama, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  subtitle: Text('${formatCurrency(product.hargaPerHari)}/hari'),
                ),
              ),
              const SizedBox(height: 24),

              // Dates
              Text('Tanggal Sewa', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _DateField(
                      label: 'Mulai',
                      value: _startDate,
                      onTap: () => _pickDate(true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DateField(
                      label: 'Selesai',
                      value: _endDate,
                      onTap: () => _pickDate(false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Quantity
              Text('Jumlah', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Row(
                children: [
                  IconButton(
                    onPressed: _qty > 1 ? () => _onQtyChanged(_qty - 1) : null,
                    icon: const Icon(AppIcons.minus),
                    style: IconButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest),
                  ),
                  const SizedBox(width: 16),
                  Text('$_qty', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(width: 16),
                  IconButton(
                    onPressed: _qty < product.stok ? () => _onQtyChanged(_qty + 1) : null,
                    icon: const Icon(AppIcons.plus),
                    style: IconButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest),
                  ),
                  const Spacer(),
                  Text('Stok: ${product.stok}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6))),
                ],
              ),
              const SizedBox(height: 24),

              // Pickup Option
              Text('Opsi Pengambilan', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: AppConstants.opsiAmbilDiToko, label: Text('Ambil di Toko'), icon: Icon(AppIcons.storefront)),
                  ButtonSegment(value: AppConstants.opsiDiantar, label: Text('Diantar'), icon: Icon(AppIcons.truck)),
                ],
                selected: {_pickupOption},
                onSelectionChanged: (s) => setState(() {
                  _pickupOption = s.first;
                  _isAvailable = true; // Reset availability when pickup option changes
                }),
              ),
              if (vendor != null && !vendor.canAntar && _pickupOption == AppConstants.opsiDiantar)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Toko ini tidak menyediakan layanan antar', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error)),
                ),
              if (vendor != null && vendor.canAntar && _pickupOption == AppConstants.opsiDiantar) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _addressController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Alamat pengantaran',
                    hintText: 'Jalan, nomor rumah, kelurahan, kota',
                    prefixIcon: Icon(AppIcons.mapPin),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().length < 10) ? 'Isi alamat lengkap (min. 10 karakter)' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: Text('Perkiraan jarak dari toko', style: Theme.of(context).textTheme.bodyMedium)),
                    Text('${_distanceKm.round()} km', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
                Slider(
                  value: _distanceKm.clamp(1, vendor.radiusAntarMaxKm),
                  min: 1,
                  max: vendor.radiusAntarMaxKm,
                  divisions: (vendor.radiusAntarMaxKm - 1).round().clamp(1, 100),
                  label: '${_distanceKm.round()} km',
                  onChanged: (v) => setState(() => _distanceKm = v.roundToDouble()),
                ),
                Text(
                  '${formatCurrency(vendor.biayaAntarPerKm)}/km • maksimal ${vendor.radiusAntarMaxKm.round()} km dari toko',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: 24),

              // Availability Warning
              if (_startDate != null && _endDate != null && !_isAvailable)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(AppIcons.warningCircle, color: Theme.of(context).colorScheme.error),
                      const SizedBox(width: 8),
                      Expanded(child: Text('Produk tidak tersedia pada tanggal tersebut', style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer))),
                    ],
                  ),
                ),
              if (!_isAvailable) const SizedBox(height: 16),

              // Price Breakdown
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _PriceRow('Harga sewa ($days hari × $_qty)', formatCurrency(subtotal)),
                      if (deliveryFee > 0) _PriceRow('Biaya antar (±${_distanceKm.round()} km)', formatCurrency(deliveryFee)),
                      _PriceRow('Deposit ($depositPercent%)', formatCurrency(deposit)),
                      const Divider(),
                      _PriceRow('Total Bayar Sekarang (DP + Antar)', formatCurrency(totalDueNow), isTotal: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(AppIcons.warningCircle, color: Theme.of(context).colorScheme.error),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer))),
                    ],
                  ),
                ),
              if (_errorMessage != null) const SizedBox(height: 16),

              FilledButton(
                onPressed: _isLoading || _startDate == null || _endDate == null || !_isAvailable ? null : _submitBooking,
                child: _isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Ajukan Booking'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _checkAvailability(Product product) async {
    setState(() => _isCheckingAvailability = true);
    try {
      final available = await BookingService.isProductAvailable(
        product.id,
        _startDate!,
        _endDate!,
        qty: _qty,
        product: product,
      );
      if (mounted) setState(() => _isAvailable = available);
    } catch (_) {
      if (mounted) setState(() => _isAvailable = false);
    } finally {
      if (mounted) setState(() => _isCheckingAvailability = false);
    }
  }

  int get days => _startDate != null && _endDate != null ? _endDate!.difference(_startDate!).inDays + 1 : 1;

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart
          ? (_startDate ?? DateTime.now().add(const Duration(days: 1)))
          : (_endDate ?? _startDate?.add(const Duration(days: 1)) ?? DateTime.now().add(const Duration(days: 2))),
      firstDate: isStart ? DateTime.now() : (_startDate ?? DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = _startDate!.add(const Duration(days: 1));
          }
        } else {
          _endDate = picked;
        }
        // Reset availability when dates change
        _isAvailable = true;
      });
    }
  }

  void _onQtyChanged(int newQty) {
    setState(() {
      _qty = newQty;
      // Reset availability when qty changes
      _isAvailable = true;
    });
  }

  Future<void> _submitBooking() async {
      if (!_formKey.currentState!.validate()) return;

      final product = ref.read(productDetailProvider(widget.productId)).when(
        data: (p) => p,
        loading: () => null,
        error: (_, _) => null,
      );
      if (product == null) return;

      final authState = ref.read(authStateProvider);
      final userId = authState.maybeWhen(
        authenticated: (user, _) => user.id,
        orElse: () => null,
      );
      if (userId == null) {
        setState(() => _errorMessage = 'Sesi login berakhir. Silakan masuk lagi.');
        return;
      }

      final vendor = VendorService.vendorById(product.vendorId);
    final depositPercent = vendor?.persenDeposit ?? AppConstants.defaultDepositPersen;
    final days = _endDate!.difference(_startDate!).inDays + 1;
    final subtotal = product.hargaPerHari * _qty * days;
    final deposit = (subtotal * depositPercent / 100).round();
    final deliveryFee = _deliveryFee(vendor);
    final delivering = _pickupOption == AppConstants.opsiDiantar;
    if (delivering && (vendor == null || !vendor.canAntar)) {
      setState(() => _errorMessage = 'Toko ini tidak menyediakan layanan antar. Pilih "Ambil di Toko".');
      return;
    }
    if (!(_formKey.currentState?.validate() ?? true)) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    String bookingId;
    try {
      // Validate availability again before submitting
      final isAvailable = await BookingService.isProductAvailable(
        product.id,
        _startDate!,
        _endDate!,
        qty: _qty,
        product: product,
      );
      if (!isAvailable) {
        throw Exception('Produk tidak tersedia pada tanggal tersebut (baru dibooking orang lain)');
      }

      // Create booking via service
      final newBooking = await BookingService.createBooking(
        userId: userId,
        vendorId: product.vendorId,
        productId: product.id,
        qty: _qty,
        startDate: _startDate!,
        endDate: _endDate!,
        pickupOption: _pickupOption,
        deliveryAddress: delivering ? '${_addressController.text.trim()} (±${_distanceKm.round()} km)' : null,
        deliveryFee: deliveryFee,
        subtotal: subtotal,
        depositPercent: depositPercent,
        depositAmount: deposit,
        // Belum ada yang dibayar: DP dibayar setelah toko mengonfirmasi
        // (dulu diisi DP + ongkir → tombol "Bayar DP" tidak pernah muncul).
        totalPaid: 0,
        notes: '',
      );

      bookingId = newBooking.id;
    } catch (e) {
      if (mounted) setState(() => _errorMessage = 'Gagal membuat booking: $e');
      return;
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
    // Navigasi di luar try: dulu `pop()` gagal (halaman dibuka dengan go) dan
    // tampil "Gagal membuat booking" padahal booking sudah tersimpan.
    invalidateBookingData(ref);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Booking $bookingId diajukan! Menunggu konfirmasi pengusaha.')),
    );
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/my-bookings');
    }
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  const _DateField({required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(AppIcons.calendar),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(value != null ? formatDate(value!) : 'Pilih tanggal'),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _PriceRow(this.label, this.value, {this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label boleh turun baris; nominal tidak terpotong (dulu overflow di HP 360 dp).
          Expanded(child: Text(label, style: isTotal ? Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600) : Theme.of(context).textTheme.bodyMedium)),
          const SizedBox(width: 12),
          Text(value, style: isTotal ? Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.primary) : Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}