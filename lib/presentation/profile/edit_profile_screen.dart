import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/auth/auth_state.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/api_models.dart';
import '../../data/services/auth_service.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String? _avatarUrl;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final auth = ref.read(authStateProvider);
    if (auth is Authenticated) {
      _nameCtrl.text = auth.user.nama;
      _emailCtrl.text = auth.user.email;
      _phoneCtrl.text = auth.user.noHp;
      _avatarUrl = auth.profile?.avatar;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null && mounted) {
      setState(() => _avatarUrl = picked.path);
      // Upload avatar ke server
      try {
        final url = await AuthService.uploadAvatar(picked.path);
        if (mounted && url.isNotEmpty) {
          setState(() => _avatarUrl = url);
          ref.invalidate(authStateProvider);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Foto profil diperbarui')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal upload: $e')));
        }
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final request = UpdateProfileRequest(
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        // email tidak bisa diubah via update profile (butuh verifikasi email baru)
      );
      await AuthService.updateProfile(request);
      if (mounted) {
        ref.invalidate(authStateProvider); // refresh auth state
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil diperbarui')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Avatar
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 56,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    backgroundImage: _avatarUrl != null && _avatarUrl!.startsWith('http')
                        ? NetworkImage(_avatarUrl!)
                        : _avatarUrl != null
                            ? FileImage(File(_avatarUrl!))
                            : null,
                    child: _avatarUrl == null
                        ? Icon(AppIcons.user, size: 56, color: theme.colorScheme.primary)
                        : null,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: InkWell(
                      onTap: _pickAvatar,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(AppIcons.camera, size: 18, color: theme.colorScheme.onPrimary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Nama
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama Lengkap', prefixIcon: Icon(AppIcons.user)),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 16),

            // Email (read-only info)
            TextFormField(
              controller: _emailCtrl,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(AppIcons.envelope),
                helperText: 'Email tidak bisa diubah di sini',
              ),
              readOnly: true,
            ),
            const SizedBox(height: 16),

            // Phone
            TextFormField(
              controller: _phoneCtrl,
              decoration: const InputDecoration(labelText: 'Nomor Telepon', prefixIcon: Icon(AppIcons.phone)),
              keyboardType: TextInputType.phone,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Nomor telepon wajib diisi';
                final cleaned = v.replaceAll(RegExp(r'[^0-9]'), '');
                if (cleaned.length < 10 || cleaned.length > 13) return 'Nomor HP tidak valid';
                if (!cleaned.startsWith('08') && !cleaned.startsWith('628')) return 'Nomor HP harus diawali 08 atau 628';
                return null;
              },
            ),
            const SizedBox(height: 32),

            // Tombol Simpan
            FilledButton.icon(
              onPressed: _busy ? null : _save,
              icon: _busy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(AppIcons.save),
              label: Text(_busy ? 'Menyimpan...' : 'Simpan Perubahan'),
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
            ),
          ],
        ),
      ),
    );
  }
}