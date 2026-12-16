// lib/presentation/vendor/store_profile_screen.dart
//
// Profil Toko (route /vendor/store-profile): pengusaha mengubah data toko
// & rekening. Toko diambil dari currentVendorProvider (berdasarkan user login,
// bukan vendor_id yang ditulis di UI). Simpan → Hive lewat VendorService,
// karena Mola API tidak punya konsep toko.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentory/core/theme/app_icons.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/validation_utils.dart';
import '../../data/models/vendor.dart';
import '../../data/providers/vendor_providers.dart';
import '../../data/services/vendor_service.dart';

class StoreProfileScreen extends ConsumerWidget {
  const StoreProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendorAsync = ref.watch(currentVendorProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil Toko'), centerTitle: true),
      body: SafeArea(
        child: vendorAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _Message(
            icon: AppIcons.warningCircle,
            title: 'Gagal memuat toko',
            body: '$e',
            actionLabel: 'Coba lagi',
            onAction: () => ref.invalidate(currentVendorProvider),
          ),
          data: (vendor) => vendor == null
              ? _Message(
                  icon: AppIcons.storefront,
                  title: 'Toko tidak ditemukan',
                  body: 'Akun ini belum terhubung ke toko mana pun.',
                  actionLabel: 'Kembali',
                  onAction: () => context.pop(),
                )
              // key: form dibuat ulang hanya jika tokonya berganti.
              : _StoreProfileForm(key: ValueKey(vendor.id), vendor: vendor),
        ),
      ),
    );
  }
}

class _StoreProfileForm extends ConsumerStatefulWidget {
  final Vendor vendor;
  const _StoreProfileForm({super.key, required this.vendor});

  @override
  ConsumerState<_StoreProfileForm> createState() => _StoreProfileFormState();
}

class _StoreProfileFormState extends ConsumerState<_StoreProfileForm> {
  final _formKey = GlobalKey<FormState>();

  late final _namaToko = TextEditingController(text: widget.vendor.namaToko);
  late final _deskripsi = TextEditingController(text: widget.vendor.deskripsi);
  late final _alamat = TextEditingController(text: widget.vendor.alamat);
  late final _kota = TextEditingController(text: widget.vendor.kota);
  late final _latitude = TextEditingController(text: '${widget.vendor.latitude}');
  late final _longitude = TextEditingController(text: '${widget.vendor.longitude}');
  late final _kontak = TextEditingController(text: widget.vendor.kontak);
  late final _jamOperasional = TextEditingController(text: widget.vendor.jamOperasional);
  late final _bank = TextEditingController(text: widget.vendor.rekening.bank);
  late final _nomorRekening = TextEditingController(text: widget.vendor.rekening.nomorRekening);
  late final _atasNama = TextEditingController(text: widget.vendor.rekening.atasNama);
  late final _denda = TextEditingController(text: '${widget.vendor.tarifDendaPerHari}');
  late final _deposit = TextEditingController(text: '${widget.vendor.persenDeposit}');
  late final _kebijakanBatal = TextEditingController(text: widget.vendor.kebijakanBatal);
  late final _biayaAntar = TextEditingController(text: '${widget.vendor.biayaAntarPerKm}');
  late final _radiusAntar = TextEditingController(text: _formatKm(widget.vendor.radiusAntarMaxKm));

  late bool _diantar = widget.vendor.opsiPengambilan.contains('diantar');
  bool _saving = false;
  String? _errorMessage;

  List<TextEditingController> get _controllers => [
        _namaToko, _deskripsi, _alamat, _kota, _latitude, _longitude, _kontak,
        _jamOperasional, _bank, _nomorRekening, _atasNama, _denda, _deposit,
        _kebijakanBatal, _biayaAntar, _radiusAntar,
      ];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  static String _formatKm(double km) =>
      km == km.roundToDouble() ? km.toStringAsFixed(0) : '$km';

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _errorMessage = null;
    });

    try {
      final updated = widget.vendor.copyWith(
        namaToko: _namaToko.text.trim(),
        deskripsi: _deskripsi.text.trim(),
        alamat: _alamat.text.trim(),
        kota: _kota.text.trim(),
        latitude: double.parse(_latitude.text.trim()),
        longitude: double.parse(_longitude.text.trim()),
        kontak: _kontak.text.trim(),
        jamOperasional: _jamOperasional.text.trim(),
        rekening: BankAccount(
          bank: _bank.text.trim(),
          nomorRekening: _nomorRekening.text.trim(),
          atasNama: _atasNama.text.trim(),
        ),
        tarifDendaPerHari: int.parse(_denda.text.trim()),
        persenDeposit: int.parse(_deposit.text.trim()),
        kebijakanBatal: _kebijakanBatal.text.trim(),
        // Ambil di toko selalu ada (Key Design Decision #5).
        opsiPengambilan: ['ambil_di_toko', if (_diantar) 'diantar'],
        biayaAntarPerKm: _diantar ? int.parse(_biayaAntar.text.trim()) : 0,
        radiusAntarMaxKm: _diantar ? double.parse(_radiusAntar.text.trim()) : 0,
      );

      await VendorService.saveVendor(updated);
      ref.invalidate(currentVendorProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil toko berhasil disimpan')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Gagal menyimpan profil toko: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _StatusCard(vendor: widget.vendor),
                const SizedBox(height: 24),

                if (_errorMessage != null) ...[
                  _ErrorBanner(message: _errorMessage!),
                  const SizedBox(height: 16),
                ],

                // Informasi Toko
                _SectionHeader('Informasi Toko', AppIcons.storefront),
                const SizedBox(height: 12),
                _Field(
                  controller: _namaToko,
                  label: 'Nama Toko',
                  hint: 'Contoh: Sewa Kamera Jaya',
                  icon: AppIcons.package,
                  validator: (v) => validateRequired(v, 'Nama toko'),
                ),
                const SizedBox(height: 16),
                _Field(
                  controller: _deskripsi,
                  label: 'Deskripsi Toko',
                  hint: 'Jelaskan layanan, keunggulan, pengalaman, dll',
                  icon: AppIcons.note,
                  maxLines: 3,
                  validator: (v) => validateRequired(v, 'Deskripsi toko'),
                ),
                const SizedBox(height: 24),

                // Alamat & Lokasi
                _SectionHeader('Alamat & Lokasi', AppIcons.mapPin),
                const SizedBox(height: 12),
                _Field(
                  controller: _alamat,
                  label: 'Alamat Lengkap',
                  hint: 'Jl. Nama Jalan No. 123',
                  icon: AppIcons.house,
                  validator: (v) => validateRequired(v, 'Alamat'),
                ),
                const SizedBox(height: 16),
                _Field(
                  controller: _kota,
                  label: 'Kota',
                  hint: 'Bandung',
                  icon: AppIcons.buildings,
                  validator: (v) => validateRequired(v, 'Kota'),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _Field(
                        controller: _latitude,
                        label: 'Latitude',
                        hint: '-6.9147',
                        icon: AppIcons.mapPinLine,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                        validator: (v) => validateCoordinate(v?.trim(), isLatitude: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Field(
                        controller: _longitude,
                        label: 'Longitude',
                        hint: '107.6098',
                        icon: AppIcons.mapPinLine,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                        validator: (v) => validateCoordinate(v?.trim(), isLatitude: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Koordinat dipakai untuk fitur "Dekat Saya" & hitung ongkos antar.',
                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 24),

                // Kontak & Jam
                _SectionHeader('Kontak & Jam Operasional', AppIcons.phone),
                const SizedBox(height: 12),
                _Field(
                  controller: _kontak,
                  label: 'Kontak Toko (WA/Telepon)',
                  hint: '0812-3456-7890',
                  icon: AppIcons.phone,
                  keyboardType: TextInputType.phone,
                  validator: validatePhone,
                ),
                const SizedBox(height: 16),
                _Field(
                  controller: _jamOperasional,
                  label: 'Jam Operasional',
                  hint: '09:00-21:00',
                  icon: AppIcons.clock,
                  validator: (v) => validateRequired(v, 'Jam operasional'),
                ),
                const SizedBox(height: 24),

                // Rekening (Key Design Decision #1)
                _SectionHeader('Rekening Pembayaran', AppIcons.bank),
                const SizedBox(height: 4),
                Text(
                  'Penyewa transfer langsung ke rekening ini (komisi 0%).',
                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                _Field(
                  controller: _bank,
                  label: 'Nama Bank',
                  hint: 'BCA / Mandiri / BNI / BRI',
                  icon: AppIcons.bank,
                  validator: (v) => validateRequired(v, 'Nama bank'),
                ),
                const SizedBox(height: 16),
                _Field(
                  controller: _nomorRekening,
                  label: 'Nomor Rekening',
                  hint: '1234567890',
                  icon: AppIcons.hash,
                  keyboardType: TextInputType.number,
                  validator: validateBankAccount,
                ),
                const SizedBox(height: 16),
                _Field(
                  controller: _atasNama,
                  label: 'Atas Nama',
                  hint: 'Nama pemilik rekening',
                  icon: AppIcons.user,
                  validator: (v) => validateRequired(v, 'Atas nama'),
                ),
                const SizedBox(height: 24),

                // Kebijakan Sewa
                _SectionHeader('Kebijakan Sewa', AppIcons.shield),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _Field(
                        controller: _denda,
                        label: 'Denda / Hari (Rp)',
                        hint: '50000',
                        icon: AppIcons.currencyCircleDollar,
                        keyboardType: TextInputType.number,
                        validator: (v) => _validateInt(v, min: 0, label: 'Denda'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Field(
                        controller: _deposit,
                        label: 'Deposit / DP (%)',
                        hint: '30',
                        icon: AppIcons.percent,
                        keyboardType: TextInputType.number,
                        validator: (v) => _validateInt(v, min: 0, max: 100, label: 'Deposit'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _Field(
                  controller: _kebijakanBatal,
                  label: 'Kebijakan Pembatalan',
                  hint: 'Contoh: Bebas 24 jam sebelum sewa',
                  icon: AppIcons.shield,
                  maxLines: 2,
                  validator: (v) => validateRequired(v, 'Kebijakan pembatalan'),
                ),
                const SizedBox(height: 24),

                // Opsi Pengambilan (Key Design Decision #5)
                _SectionHeader('Opsi Pengambilan Barang', AppIcons.truck),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      children: [
                        CheckboxListTile(
                          title: Text('Ambil di Toko', style: textTheme.bodyMedium),
                          subtitle: Text('Wajib — penyewa ambil & kembalikan ke toko', style: textTheme.bodySmall),
                          value: true,
                          onChanged: null,
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                        ),
                        CheckboxListTile(
                          title: Text('Diantar (Delivery)', style: textTheme.bodyMedium),
                          subtitle: Text('Kamu antar & jemput ke lokasi penyewa', style: textTheme.bodySmall),
                          value: _diantar,
                          onChanged: (v) => setState(() => _diantar = v ?? false),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                ),
                if (_diantar) ...[
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _Field(
                          controller: _biayaAntar,
                          label: 'Biaya Antar / Km (Rp)',
                          hint: '5000',
                          icon: AppIcons.currencyCircleDollar,
                          keyboardType: TextInputType.number,
                          validator: (v) => _validateInt(v, min: 0, label: 'Biaya antar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _Field(
                          controller: _radiusAntar,
                          label: 'Radius Maks (Km)',
                          hint: '10',
                          icon: AppIcons.mapPin,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) {
                            final km = double.tryParse(v?.trim() ?? '');
                            if (km == null || km <= 0) return 'Radius harus > 0';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 32),

                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: colors.onPrimary),
                          )
                        : const Icon(AppIcons.save, size: 20),
                    label: Text(
                      _saving ? 'Menyimpan...' : 'Simpan Perubahan',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String? _validateInt(String? value, {required String label, int min = 0, int? max}) {
    final n = int.tryParse(value?.trim() ?? '');
    if (n == null) return '$label harus angka bulat';
    if (n < min) return '$label minimal $min';
    if (max != null && n > max) return '$label maksimal $max';
    return null;
  }
}

/// Status verifikasi toko (hanya admin yang bisa mengubah, jadi read-only).
class _StatusCard extends StatelessWidget {
  final Vendor vendor;
  const _StatusCard({required this.vendor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (label, icon, color) = switch (vendor.statusVerifikasi) {
      AppConstants.statusAktif => ('Terverifikasi', AppIcons.checkCircle, colors.primary),
      AppConstants.statusMenunggu => ('Menunggu verifikasi admin', AppIcons.clock, colors.tertiary),
      _ => ('Ditolak / nonaktif', AppIcons.warningCircle, colors.error),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(AppIcons.storefront, size: 24, color: colors.onPrimary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vendor.namaToko,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(icon, size: 16, color: color),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: color)),
                      ),
                    ],
                  ),
                  if (vendor.alasanTolak?.isNotEmpty == true) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Alasan: ${vendor.alasanTolak}',
                      style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'ID toko: ${vendor.id}',
                    style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionHeader(this.title, this.icon);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
        ),
      ],
    );
  }
}

/// Label di atas + TextFormField (gaya sama dengan form Daftar Toko).
class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;

  const _Field({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            fillColor: theme.scaffoldBackgroundColor,
            prefixIcon: Icon(icon, size: 20),
          ),
          validator: validator,
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.errorContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.error.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(AppIcons.warningCircle, color: colors.error, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.error, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onAction;

  const _Message({
    required this.icon,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(body, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
