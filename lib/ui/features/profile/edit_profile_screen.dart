import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/profile_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/core/utils/phone_normalizer.dart';
import 'package:duwitku/domain/models/user_profile.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  String? _selectedDefaultWalletId;
  bool _isLoading = false;
  bool _isInitialized = false;

  @override
  void dispose() {
    _displayNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _initializeControllers(UserProfile profile) {
    if (!_isInitialized) {
      _displayNameController.text = profile.displayName ?? '';
      _phoneController.text = profile.phoneNumber ?? '';
      _emailController.text =
          profile.email ?? ref.read(currentUserProvider)?.email ?? '';
      _selectedDefaultWalletId = profile.defaultWalletId;
      _isInitialized = true;
    }
  }

  Future<void> _saveProfile(String userId, String? defaultWalletId) async {
    if (_isLoading) return; // BR-11: anti double-submit
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // BR-10: nomor WA wajib dinormalisasi ke format 628...
      final phoneNumber = PhoneNormalizer.normalize(_phoneController.text);
      final repository = ref.read(profileRepositoryProvider);
      final updatedProfile = UserProfile(
        id: userId,
        displayName: _displayNameController.text.trim(),
        phoneNumber: phoneNumber.isEmpty ? null : phoneNumber,
        defaultWalletId: defaultWalletId,
      );

      await repository.updateProfile(updatedProfile);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Profil berhasil diperbarui'),
          backgroundColor: context.duwitkuColors.income,
        ),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui profil: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = context.duwitkuColors;
    final profileAsync = ref.watch(profileStreamProvider);
    final walletsAsync = ref.watch(walletsStreamProvider);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(title: const Text('Ubah Profil'), centerTitle: true),
      body: profileAsync.when(
        data: (profile) {
          _initializeControllers(profile);
          final user = ref.watch(currentUserProvider);
          final userAvatarUrl = user?.userMetadata?['avatar_url'] as String?;
          final activeWallets = (walletsAsync.asData?.value ?? const <Wallet>[])
              .where((w) => w.isActive)
              .toList();
          final validDefaultWalletId =
              activeWallets.any((w) => w.id == _selectedDefaultWalletId)
              ? _selectedDefaultWalletId
              : null;

          return Form(
            key: _formKey,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colorScheme.primary.withValues(
                                  alpha: 0.28,
                                ),
                                width: 2.5,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 44,
                              backgroundColor: colorScheme.primaryContainer,
                              backgroundImage: userAvatarUrl != null
                                  ? NetworkImage(userAvatarUrl)
                                  : null,
                              child: userAvatarUrl == null
                                  ? Icon(
                                      Icons.person_rounded,
                                      size: 44,
                                      color: colorScheme.onPrimaryContainer,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        DuwitkuCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Informasi Akun',
                                style: AppTypography.sectionTitle(context),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              TextFormField(
                                controller: _emailController,
                                readOnly: true,
                                enabled: false,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                  prefixIcon: Icon(Icons.email_outlined),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              TextFormField(
                                controller: _displayNameController,
                                enabled: !_isLoading,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Nama Lengkap',
                                  prefixIcon: Icon(
                                    Icons.person_outline_rounded,
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Nama tidak boleh kosong';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              TextFormField(
                                controller: _phoneController,
                                enabled: !_isLoading,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                  labelText: 'Nomor WhatsApp',
                                  hintText: 'Contoh: 08123456789',
                                  helperText:
                                      'Otomatis dinormalisasi ke 628... untuk koneksi WA Bot',
                                  helperMaxLines: 2,
                                  prefixIcon: Icon(Icons.chat_outlined),
                                ),
                                validator: (value) {
                                  final normalized = PhoneNormalizer.normalize(
                                    value ?? '',
                                  );
                                  if (normalized.isEmpty) {
                                    return null; // opsional
                                  }
                                  if (!PhoneNormalizer.isValid(normalized)) {
                                    return 'Nomor WhatsApp tidak valid';
                                  }
                                  return null;
                                },
                              ),
                              if (activeWallets.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.lg),
                                DropdownButtonFormField<String>(
                                  key: ValueKey(validDefaultWalletId),
                                  decoration: const InputDecoration(
                                    labelText: 'Dompet Utama (Default)',
                                    prefixIcon: Icon(
                                      Icons.account_balance_wallet_outlined,
                                    ),
                                  ),
                                  initialValue: validDefaultWalletId,
                                  items: activeWallets
                                      .map(
                                        (wallet) => DropdownMenuItem(
                                          value: wallet.id,
                                          child: Text(wallet.name),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: _isLoading
                                      ? null
                                      : (value) {
                                          setState(() {
                                            _selectedDefaultWalletId = value;
                                          });
                                        },
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: colors.surfaceElevated,
                    border: Border(top: BorderSide(color: colors.cardBorder)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _isLoading
                            ? null
                            : () => _saveProfile(
                                profile.id,
                                validDefaultWalletId,
                              ),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md + 2,
                          ),
                        ),
                        child: _isLoading
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colorScheme.onPrimary,
                                ),
                              )
                            : const Text('Simpan Perubahan'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Text('Terjadi kesalahan: $error'),
          ),
        ),
      ),
    );
  }
}
