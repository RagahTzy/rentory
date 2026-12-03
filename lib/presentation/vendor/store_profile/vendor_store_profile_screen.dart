// lib/presentation/vendor/store_profile/vendor_store_profile_screen.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/format_utils.dart';
import '../../../data/mock/vendor_mock.dart';
import '../../../data/models/vendor.dart';

class VendorStoreProfileScreen extends ConsumerStatefulWidget {
  const VendorStoreProfileScreen({super.key});

  @override
  ConsumerState<VendorStoreProfileScreen> createState() => _VendorStoreProfileScreenState();
}

class _VendorStoreProfileScreenState extends ConsumerState<VendorStoreProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  
  // Form controllers
  late TextEditingController _namaTokoController;
  late TextEditingController _deskripsiController;
  late TextEditingController _alamatController;
  late TextEditingController _kotaController;
  late TextEditingController _kontakController;
  late TextEditingController _jamOperasionalController;
  late TextEditingController _rekeningBankController;
  late TextEditingController _rekeningNomorController;
  late TextEditingController _rekeningAtasNamaController;
  late TextEditingController _tarifDendaController;
  late TextEditingController _persenDepositController;
  late TextEditingController _biayaAntarController;
  late TextEditingController _radiusAntarController;
  late TextEditingController _kebijakanBatalController;
  
  XFile? _logoFile;
  bool _isLoading = false;
  bool _canAntar = true;
  List<String> _opsiPengambilan = ['ambil_di_toko', 'diantar'];

  @override
  void initState() {
    super.initState();
    _namaTokoController = TextEditingController();
    _deskripsiController = TextEditingController();
    _alamatController = TextEditingController();
    _kotaController = TextEditingController();
    _kontakController = TextEditingController();
    _jamOperasionalController = TextEditingController();
    _rekeningBankController = TextEditingController();
    _rekeningNomorController = TextEditingController();
    _rekeningAtasNamaController = TextEditingController();
    _tarifDendaController = TextEditingController();
    _persenDepositController = TextEditingController();
    _biayaAntarController = TextEditingController();
    _radiusAntarController = TextEditingController();
    _kebijakanBatalController = TextEditingController();
  }

  @override
  void dispose() {
    _namaTokoController.dispose();
    _deskripsiController.dispose();
    _alamatController.dispose();
    _kotaController.dispose();
    _kontakController.dispose();
    _jamOperasionalController.dispose();
    _rekeningBankController.dispose();
    _rekeningNomorController.dispose();
    _rekeningAtasNamaController.dispose();
    _tarifDendaController.dispose();
    _persenDepositController.dispose();
    _biayaAntarController.dispose();
    _radiusAntarController.dispose();
    _kebijakanBatalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Toko'),
        actions: [
          TextButton.icon(
            onPressed: _isLoading ? null : _saveProfile,
            icon: _isLoading 
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(AppIcons.save),
            label: Text(_isLoading ? 'Menyimpan...' : 'Simpan'),
          ),
        ],
      ),
      body: _buildBody(authState),
    );
  }

  Widget _buildBody(AuthState authState) {
    return authState.maybeWhen(
      authenticated: (user, profile) => _buildForm(user.id),
      orElse: () => const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildForm(String userId) {
    final vendor = getVendorByUserId(userId);
    
    if (vendor == null) {
      return _buildCreateNewStoreForm(userId);
    }
    
    // Initialize form with existing data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _populateForm(vendor);
    });
    
    return _buildFormFields(vendor);
  }

  Widget _buildCreateNewStoreForm(String userId) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(AppIcons.storefront, size: 48, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 16),
                    Text('Belum Ada Toko', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Text('Isi formulir di bawah untuk mendaftarkan toko Anda. Setelah disubmit, tim admin akan memverifikasi dalam 1-2 hari kerja.', 
                        style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildFormFields(null, isNew: true),
          ],
        ),
      ),
    );
  }

  Widget _buildFormFields(Vendor? vendor, {bool isNew = false}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo
            _SectionTitle(title: 'Logo & Info Dasar'),
            const SizedBox(height: 12),
            Center(
              child: GestureDetector(
                onTap: _pickLogo,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                      backgroundImage: _logoFile != null 
                          ? FileImage(File(_logoFile!.path)) 
                          : (vendor?.logo != null && vendor!.logo!.isNotEmpty 
                              ? AssetImage(vendor.logo!) as ImageProvider 
                              : null),
                      child: _logoFile == null && (vendor?.logo == null || vendor!.logo!.isEmpty)
                          ? Icon(AppIcons.camera, size: 32, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4))
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(8),
                        child: Icon(AppIcons.pencil, size: 20, color: Theme.of(context).colorScheme.onPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Nama Toko
            TextFormField(
              controller: _namaTokoController,
              decoration: const InputDecoration(labelText: 'Nama Toko *', border: OutlineInputBorder(), hintText: 'Contoh: Sewa Kamera Jaya'),
              validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            
            // Deskripsi
            TextFormField(
              controller: _deskripsiController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Deskripsi Toko *', border: OutlineInputBorder(), hintText: 'Ceritakan tentang toko Anda...'),
              validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 24),
            
            // Alamat & Kota
            _SectionTitle(title: 'Alamat & Kontak'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _alamatController,
                    decoration: const InputDecoration(labelText: 'Alamat Lengkap *', border: OutlineInputBorder(), hintText: 'Jl. Cihampelas No. 123'),
                    validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _kotaController,
                    decoration: const InputDecoration(labelText: 'Kota *', border: OutlineInputBorder(), hintText: 'Bandung'),
                    validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _kontakController,
                    decoration: const InputDecoration(labelText: 'Kontak/WA *', border: OutlineInputBorder(), hintText: '0812-3456-7890'),
                    keyboardType: TextInputType.phone,
                    validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _jamOperasionalController,
                    decoration: const InputDecoration(labelText: 'Jam Operasional *', border: OutlineInputBorder(), hintText: '09:00-21:00'),
                    validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Rekening
            _SectionTitle(title: 'Rekening Bank (Wajib untuk Pembayaran)'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _rekeningBankController,
              decoration: const InputDecoration(labelText: 'Nama Bank *', border: OutlineInputBorder(), hintText: 'BCA / Mandiri / BNI / BRI'),
              validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _rekeningNomorController,
                    decoration: const InputDecoration(labelText: 'Nomor Rekening *', border: OutlineInputBorder(), hintText: '1234567890'),
                    keyboardType: TextInputType.number,
                    validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _rekeningAtasNamaController,
                    decoration: const InputDecoration(labelText: 'Atas Nama *', border: OutlineInputBorder(), hintText: 'Olivia Wilson'),
                    validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Opsi Pengambilan
            _SectionTitle(title: 'Opsi Pengambilan'),
            const SizedBox(height: 12),
            CheckboxListTile(
              title: const Text('Ambil di Toko'),
              value: _opsiPengambilan.contains('ambil_di_toko'),
              onChanged: (v) => setState(() {
                if (v == true) _opsiPengambilan.add('ambil_di_toko');
                else _opsiPengambilan.remove('ambil_di_toko');
              }),
              contentPadding: EdgeInsets.zero,
            ),
            CheckboxListTile(
              title: const Text('Diantar ke Pelanggan'),
              value: _canAntar,
              onChanged: (v) => setState(() {
                _canAntar = v ?? false;
                if (!_canAntar) _opsiPengambilan.remove('diantar');
                else if (!_opsiPengambilan.contains('diantar')) _opsiPengambilan.add('diantar');
              }),
              contentPadding: EdgeInsets.zero,
            ),
            if (_canAntar) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _biayaAntarController,
                      decoration: const InputDecoration(labelText: 'Biaya Antar per KM (Rp)', border: OutlineInputBorder(), prefixText: 'Rp '),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _radiusAntarController,
                      decoration: const InputDecoration(labelText: 'Radius Max (KM)', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            
            // Kebijakan & Deposit
            _SectionTitle(title: 'Kebijakan & Deposit'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _tarifDendaController,
                    decoration: const InputDecoration(labelText: 'Denda per Hari (Rp)', border: OutlineInputBorder(), prefixText: 'Rp '),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _persenDepositController,
                    decoration: const InputDecoration(labelText: 'Persen Deposit (%)', border: OutlineInputBorder(), suffixText: '%'),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _kebijakanBatalController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Kebijakan Pembatalan', border: OutlineInputBorder(), hintText: 'Contoh: Bebas 24 jam sebelum sewa...'),
            ),
            const SizedBox(height: 32),
            
            // Submit
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isLoading ? null : _saveProfile,
                icon: _isLoading 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(AppIcons.save),
                label: Text(_isLoading ? 'Menyimpan...' : (isNew ? 'Daftarkan Toko' : 'Simpan Perubahan')),
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _populateForm(Vendor vendor) {
    _namaTokoController.text = vendor.namaToko;
    _deskripsiController.text = vendor.deskripsi;
    _alamatController.text = vendor.alamat;
    _kotaController.text = vendor.kota;
    _kontakController.text = vendor.kontak;
    _jamOperasionalController.text = vendor.jamOperasional;
    _rekeningBankController.text = vendor.rekening.bank;
    _rekeningNomorController.text = vendor.rekening.nomorRekening;
    _rekeningAtasNamaController.text = vendor.rekening.atasNama;
    _tarifDendaController.text = vendor.tarifDendaPerHari.toString();
    _persenDepositController.text = vendor.persenDeposit.toString();
    _biayaAntarController.text = vendor.biayaAntarPerKm.toString();
    _radiusAntarController.text = vendor.radiusAntarMaxKm.toString();
    _kebijakanBatalController.text = vendor.kebijakanBatal;
    _canAntar = vendor.canAntar;
    _opsiPengambilan = List.from(vendor.opsiPengambilan);
  }

  Future<void> _pickLogo() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      setState(() => _logoFile = picked);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_opsiPengambilan.isEmpty || (!_opsiPengambilan.contains('ambil_di_toko') && !_opsiPengambilan.contains('diantar'))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimal pilih satu opsi pengambilan (Ambil di Toko wajib)')),
      );
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      // TODO: Implement actual save to API/mock
      await Future.delayed(const Duration(seconds: 1));
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profil toko ${_isNew ? "didaftarkan" : "diperbarui"}! ${_isNew ? "Menunggu verifikasi admin." : ""}')),
      );
      if (context.mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
  
  bool get _isNew => false; // Will be overridden in buildCreateNewStoreForm
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary));
  }
}