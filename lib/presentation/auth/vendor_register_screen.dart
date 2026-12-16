// lib/presentation/auth/vendor_register_screen.dart
//
// Form registrasi toko untuk pengusaha baru.
// Akses setelah login sebagai penyewa, lalu klik "Daftar Toko" di profil/home.

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/utils/validation_utils.dart';
import '../../core/auth/auth_state.dart';
import '../../data/services/vendor_service.dart';
import '../../data/models/vendor.dart';

class VendorRegisterScreen extends ConsumerStatefulWidget {
  const VendorRegisterScreen({super.key});

  @override
  ConsumerState<VendorRegisterScreen> createState() => _VendorRegisterScreenState();
}

class _VendorRegisterScreenState extends ConsumerState<VendorRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _storeNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  final _contactController = TextEditingController();
  final _operationalHoursController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _accountHolderController = TextEditingController();
  final _lateFeeController = TextEditingController();
  final _depositPercentController = TextEditingController();
  final _cancellationPolicyController = TextEditingController();
  final _deliveryFeePerKmController = TextEditingController();
  final _deliveryRadiusController = TextEditingController();

  bool _obscureAccountNumber = true;
  bool _pickupAtStore = true;
  bool _delivery = false;
  bool _isLoading = false;
  String? _errorMessage;

  // Default lokasi Bandung
  static const double _defaultLat = -6.9175;
  static const double _defaultLng = 107.6191;

  @override
  void initState() {
    super.initState();
    _latitudeController.text = _defaultLat.toString();
    _longitudeController.text = _defaultLng.toString();
    _cityController.text = 'Bandung';
    _operationalHoursController.text = '09:00-21:00';
    _lateFeeController.text = '50000';
    _depositPercentController.text = '30';
    _deliveryFeePerKmController.text = '5000';
    _deliveryRadiusController.text = '10';
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _contactController.dispose();
    _operationalHoursController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _accountHolderController.dispose();
    _lateFeeController.dispose();
    _depositPercentController.dispose();
    _cancellationPolicyController.dispose();
    _deliveryFeePerKmController.dispose();
    _deliveryRadiusController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final authState = ref.read(authStateProvider);
    final user = (authState is Authenticated) ? authState.user : null;
    if (user == null) {
      setState(() => _errorMessage = 'User tidak ditemukan. Silakan login ulang.');
      return;
    }

    // Cek apakah sudah punya toko
    final hasVendor = await VendorService.hasVendor(user.id);
    if (hasVendor) {
      setState(() => _errorMessage = 'Anda sudah memiliki toko terdaftar.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final vendorId = await VendorService.generateVendorId();

      final vendor = Vendor(
        id: vendorId,
        userId: user.id,
        namaToko: _storeNameController.text.trim(),
        deskripsi: _descriptionController.text.trim(),
        logo: 'assets/logos/default_store.png',
        alamat: _addressController.text.trim(),
        kota: _cityController.text.trim(),
        latitude: double.parse(_latitudeController.text),
        longitude: double.parse(_longitudeController.text),
        kontak: _contactController.text.trim(),
        jamOperasional: _operationalHoursController.text.trim(),
        statusVerifikasi: 'menunggu',
        rekening: BankAccount(
          bank: _bankNameController.text.trim(),
          nomorRekening: _accountNumberController.text.trim(),
          atasNama: _accountHolderController.text.trim(),
        ),
        tarifDendaPerHari: int.parse(_lateFeeController.text),
        persenDeposit: int.parse(_depositPercentController.text),
        kebijakanBatal: _cancellationPolicyController.text.trim(),
        opsiPengambilan: [
          if (_pickupAtStore) 'ambil_di_toko',
          if (_delivery) 'diantar',
        ],
        biayaAntarPerKm: _delivery ? int.parse(_deliveryFeePerKmController.text) : 0,
        radiusAntarMaxKm: _delivery ? double.parse(_deliveryRadiusController.text) : 0,
        ratingRata: 0.0,
        totalReview: 0,
        createdAt: DateTime.now().toIso8601String(),
      );

      await VendorService.saveVendor(vendor);

      if (!mounted) return;

      // Bentuk ulang User dari /profile supaya role jadi pengusaha.
      // (Bukan ref.invalidate(authStateProvider): itu me-reset sesi → logout.)
      try {
        await ref.read(authStateProvider.notifier).refreshProfile();
      } catch (_) {
        // Gagal jaringan: toko sudah tersimpan, role ikut berubah saat login berikutnya.
      }
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Toko "$vendorId" berhasil didaftarkan! Menunggu verifikasi admin.'),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );

      context.go(homePathFor(user.copyWith(role: 'pengusaha', status: 'menunggu_verifikasi', vendorId: vendorId)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Gagal mendaftarkan toko: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final borderColor = theme.dividerColor.withValues(alpha: 0.9);
    final mutedText = colors.onSurface.withValues(alpha: 0.62);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Toko Baru'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Center(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(AppIcons.storefront, size: 22, color: colors.onPrimary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Registrasi Toko',
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              Text(
                                'Isi data toko Anda untuk jadi pengusaha di Rentory',
                                style: textTheme.bodySmall?.copyWith(color: mutedText),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Error message
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: colors.errorContainer.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: colors.error.withValues(alpha: 0.35)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 1),
                              child: Icon(AppIcons.warningCircle, color: colors.error, size: 18),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.error,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Section: Info Toko
                    _sectionHeader('Informasi Toko', AppIcons.storefront),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _storeNameController,
                      label: 'Nama Toko',
                      hint: 'Contoh: Sewa Kamera Jaya',
                      icon: AppIcons.package,
                      validator: (v) => validateRequired(v, 'Nama toko'),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _descriptionController,
                      label: 'Deskripsi Toko',
                      hint: 'Jelaskan layanan, keunggulan, pengalaman, dll',
                      icon: AppIcons.note,
                      maxLines: 3,
                      validator: (v) => validateRequired(v, 'Deskripsi toko'),
                    ),
                    const SizedBox(height: 16),

                    // Section: Alamat & Lokasi
                    _sectionHeader('Alamat & Lokasi', AppIcons.mapPin),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _addressController,
                      label: 'Alamat Lengkap',
                      hint: 'Jl. Nama Jalan No. 123, RT/RW, Kelurahan',
                      icon: AppIcons.house,
                      validator: (v) => validateRequired(v, 'Alamat'),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _cityController,
                            label: 'Kota',
                            hint: 'Bandung',
                            icon: AppIcons.buildings,
                            validator: (v) => validateRequired(v, 'Kota'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            controller: _contactController,
                            label: 'Kontak Toko (WA/Telepon)',
                            hint: '0812-3456-7890',
                            icon: AppIcons.phone,
                            keyboardType: TextInputType.phone,
                            validator: (v) => validatePhone(v),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _latitudeController,
                            label: 'Latitude',
                            hint: '-6.9147',
                            icon: AppIcons.mapPin,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Wajib diisi';
                              if (double.tryParse(v) == null) return 'Format angka desimal';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            controller: _longitudeController,
                            label: 'Longitude',
                            hint: '107.6098',
                            icon: AppIcons.mapPin,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Wajib diisi';
                              if (double.tryParse(v) == null) return 'Format angka desimal';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _operationalHoursController,
                      label: 'Jam Operasional',
                      hint: '09:00-21:00',
                      icon: AppIcons.clock,
                      validator: (v) => validateRequired(v, 'Jam operasional'),
                    ),

                    const SizedBox(height: 24),

                    // Section: Rekening Bank (Wajib)
                    _sectionHeader('Rekening Bank (Wajib)', AppIcons.bank),
                    const SizedBox(height: 8),
                    Text(
                      'Untuk menerima pembayaran sewa langsung dari penyewa (transfer bank).',
                      style: textTheme.bodySmall?.copyWith(color: mutedText),
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _bankNameController,
                      label: 'Nama Bank',
                      hint: 'BCA / Mandiri / BNI / BRI / Lainnya',
                      icon: AppIcons.bank,
                      validator: (v) => validateRequired(v, 'Nama bank'),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _accountNumberController,
                      label: 'Nomor Rekening',
                      hint: '1234567890',
                      icon: AppIcons.hash,
                      obscureText: _obscureAccountNumber,
                      keyboardType: TextInputType.number,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureAccountNumber ? AppIcons.eye : AppIcons.eyeSlash,
                          size: 20,
                        ),
                        onPressed: () => setState(() => _obscureAccountNumber = !_obscureAccountNumber),
                      ),
                      validator: (v) => validateRequired(v, 'Nomor rekening'),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _accountHolderController,
                      label: 'Atas Nama',
                      hint: 'Nama pemilik rekening (harus sama dengan nama toko/pemilik)',
                      icon: AppIcons.user,
                      validator: (v) => validateRequired(v, 'Atas nama'),
                    ),

                    const SizedBox(height: 24),

                    // Section: Kebijakan Sewa
                    _sectionHeader('Kebijakan Sewa', AppIcons.note),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _lateFeeController,
                            label: 'Denda Keterlambatan / Hari (Rp)',
                            hint: '50000',
                            icon: AppIcons.currencyCircleDollar,
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Wajib diisi';
                              if (int.tryParse(v) == null || int.parse(v) < 0) return 'Angka >= 0';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            controller: _depositPercentController,
                            label: 'Persen Deposit (%)',
                            hint: '30',
                            icon: AppIcons.percent,
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Wajib diisi';
                              final val = int.tryParse(v);
                              if (val == null || val < 0 || val > 100) return '0-100';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _cancellationPolicyController,
                      label: 'Kebijakan Pembatalan',
                      hint: 'Contoh: Bebas 24 jam sebelum sewa, setelah itu DP tidak dikembalikan',
                      icon: AppIcons.shield,
                      maxLines: 2,
                      validator: (v) => validateRequired(v, 'Kebijakan pembatalan'),
                    ),

                    const SizedBox(height: 24),

                    // Section: Opsi Pengambilan
                    _sectionHeader('Opsi Pengambilan Barang', AppIcons.truck),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CheckboxListTile(
                              title: Text('Ambil di Toko', style: textTheme.bodyMedium),
                              subtitle: Text('Penyewa ambil & kembalikan ke alamat toko', style: textTheme.bodySmall),
                              value: _pickupAtStore,
                              onChanged: (v) => setState(() => _pickupAtStore = v ?? true),
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.zero,
                            ),
                            CheckboxListTile(
                              title: Text('Diantar (Delivery)', style: textTheme.bodyMedium),
                              subtitle: Text('Kamu antar & jemput ke lokasi penyewa', style: textTheme.bodySmall),
                              value: _delivery,
                              onChanged: (v) => setState(() => _delivery = v ?? false),
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_delivery) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _deliveryFeePerKmController,
                              label: 'Biaya Antar / Km (Rp)',
                              hint: '5000',
                              icon: AppIcons.currencyCircleDollar,
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if (!_delivery) return null;
                                if (v == null || v.isEmpty) return 'Wajib diisi';
                                if (int.tryParse(v) == null || int.parse(v) < 0) return 'Angka >= 0';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              controller: _deliveryRadiusController,
                              label: 'Radius Maksimal Antar (Km)',
                              hint: '10',
                              icon: AppIcons.magnifyingGlass,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              validator: (v) {
                                if (!_delivery) return null;
                                if (v == null || v.isEmpty) return 'Wajib diisi';
                                if (double.tryParse(v) == null || double.parse(v) <= 0) return 'Angka > 0';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 24),

                    // Submit Button
                    SizedBox(
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: _isLoading ? null : _handleSubmit,
                        icon: _isLoading
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colors.onPrimary,
                                ),
                              )
                            : Icon(AppIcons.plus, size: 20),
                        label: Text(
                          _isLoading ? 'Mendaftarkan...' : 'Daftarkan Toko',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Setelah didaftarkan, toko akan status "Menunggu Verifikasi". Admin akan review dalam 1-2 hari kerja.',
                      style: textTheme.bodySmall?.copyWith(color: mutedText),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          obscureText: obscureText,
          decoration: InputDecoration(
            hintText: hint,
            fillColor: theme.scaffoldBackgroundColor,
            prefixIcon: Icon(icon, size: 20),
            suffixIcon: suffixIcon,
          ),
          validator: validator,
        ),
      ],
    );
  }
}