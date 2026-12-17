// lib/presentation/profile/edit_profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rentory/core/theme/app_icons.dart';
import '../../core/auth/auth_state.dart';
import '../../core/utils/format_utils.dart';
import '../../core/utils/validation_utils.dart';
import '../../data/models/api_models.dart';
import '../../data/services/auth_service.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _genderController = TextEditingController();
  final _birthDateController = TextEditingController();

  bool _isLoading = false;
  XFile? _pickedAvatar;

  @override
  void initState() {
    super.initState();
    _loadCurrentProfile();
  }

  Future<void> _loadCurrentProfile() async {
    final authState = ref.read(authStateProvider);
    if (authState is Authenticated) {
      final profile = authState.profile;
      final user = authState.user;
      if (profile != null) {
        _nameController.text = profile.fullName ?? '';
        _addressController.text = [
          profile.address,
          profile.city,
          profile.province,
          profile.postalCode,
        ].where((s) => s?.isNotEmpty == true).join(', ');
        _genderController.text = profile.gender == 'female' ? 'Perempuan' : profile.gender == 'male' ? 'Laki-laki' : '';
        if (profile.birthDate != null && profile.birthDate!.isNotEmpty) {
          final parsedDate = parseDateTime(profile.birthDate);
          if (parsedDate != null) {
            _birthDateController.text = formatDate(parsedDate, pattern: 'dd/MM/yyyy');
          }
        }
      }
      // Fallback ke user data
      _nameController.text = _nameController.text.isEmpty ? user.nama : _nameController.text;
      _phoneController.text = _phoneController.text.isEmpty ? user.noHp : _phoneController.text;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _genderController.dispose();
    _birthDateController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );
    if (picked != null && mounted) {
      setState(() => _pickedAvatar = picked);
    }
  }

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 13)),
    );
    if (picked != null && mounted) {
      setState(() => _birthDateController.text = formatDate(picked));
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String? birthDateIso;
      
      // Parse birth date first
      if (_birthDateController.text.isNotEmpty) {
        try {
          final parts = _birthDateController.text.split('/');
          if (parts.length == 3) {
            final day = int.parse(parts[0]);
            final month = int.parse(parts[1]);
            final year = int.parse(parts[2]);
            birthDateIso = '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
          }
        } catch (_) {
          // Ignore parse error
        }
      }

      // Build UpdateProfileRequest
      final request = UpdateProfileRequest(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        fullName: _nameController.text.trim(),
        address: _addressController.text.trim(),
        birthDate: birthDateIso,
      );

      // Update profile via API
      await AuthService.updateProfile(request);

      // Upload avatar if picked
      if (_pickedAvatar != null) {
        await AuthService.uploadAvatar(_pickedAvatar!.path);
      }

      // Refresh auth state
      await ref.read(authStateProvider.notifier).refreshProfile();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui')),
      );
      context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui profil: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authStateProvider);
    final user = authState is Authenticated ? authState.user : null;
    final profile = authState is Authenticated ? authState.profile : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Avatar
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: theme.colorScheme.primaryContainer,
                          backgroundImage: _pickedAvatar != null
                              ? FileImage(_pickedAvatar!.path as dynamic)
                              : (profile?.avatar != null
                                  ? NetworkImage(profile!.avatar!) as ImageProvider
                                  : null),
                          child: _pickedAvatar == null && (profile?.avatar == null || profile?.avatar?.isEmpty == true)
                              ? Icon(AppIcons.user, size: 48, color: theme.colorScheme.onPrimaryContainer)
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: InkWell(
                            onTap: _pickAvatar,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                shape: BoxShape.circle,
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
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap',
                      prefixIcon: Icon(AppIcons.user),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),

                  // Email (read-only)
                  TextFormField(
                    initialValue: user.email,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(AppIcons.envelope),
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: theme.colorScheme.surfaceContainerHighest,
                    ),
                    readOnly: true,
                  ),
                  const SizedBox(height: 16),

                  // No HP
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'No. HP',
                      prefixIcon: Icon(AppIcons.phone),
                      border: OutlineInputBorder(),
                      hintText: '08xxxxxxxxxx',
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (v) => validatePhone(v) ?? (v == null || v.trim().isEmpty ? 'No. HP wajib diisi' : null),
                  ),
                  const SizedBox(height: 16),

                  // Jenis Kelamin
                  TextFormField(
                    controller: _genderController,
                    decoration: const InputDecoration(
                      labelText: 'Jenis Kelamin',
                      prefixIcon: Icon(AppIcons.user),
                      border: OutlineInputBorder(),
                      hintText: 'Laki-laki / Perempuan',
                    ),
                    readOnly: true,
                    onTap: () async {
                      final picked = await showModalBottomSheet<String>(
                        context: context,
                        builder: (ctx) => SafeArea(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                title: const Text('Laki-laki'),
                                onTap: () => Navigator.pop(ctx, 'Laki-laki'),
                              ),
                              ListTile(
                                title: const Text('Perempuan'),
                                onTap: () => Navigator.pop(ctx, 'Perempuan'),
                              ),
                            ],
                          ),
                        ),
                      );
                      if (picked != null && mounted) {
                        setState(() => _genderController.text = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // Tanggal Lahir
                  TextFormField(
                    controller: _birthDateController,
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Lahir',
                      prefixIcon: Icon(AppIcons.calendar),
                      border: OutlineInputBorder(),
                      hintText: 'DD/MM/YYYY',
                    ),
                    readOnly: true,
                    onTap: _pickBirthDate,
                  ),
                  const SizedBox(height: 16),

                  // Alamat
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: 'Alamat Lengkap',
                      prefixIcon: Icon(AppIcons.mapPin),
                      border: OutlineInputBorder(),
                      hintText: 'Jalan, Kota, Provinsi, Kode Pos',
                    ),
                    maxLines: 2,
                    validator: (v) => v == null || v.trim().isEmpty ? 'Alamat wajib diisi' : null,
                  ),
                  const SizedBox(height: 24),

                  // ID Akun (read-only)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(AppIcons.hash, size: 20, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('ID Akun', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                              Text(user.id, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500, fontFamily: 'monospace')),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Save button
                  FilledButton(
                    onPressed: _isLoading ? null : _saveProfile,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isLoading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Simpan Perubahan', style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),
    );
  }
}