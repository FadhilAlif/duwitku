import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/profile_provider.dart';
import 'package:duwitku/core/utils/phone_normalizer.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class InputPhoneScreen extends ConsumerStatefulWidget {
  const InputPhoneScreen({super.key});

  @override
  ConsumerState<InputPhoneScreen> createState() => _InputPhoneScreenState();
}

class _InputPhoneScreenState extends ConsumerState<InputPhoneScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _savePhoneNumber() async {
    if (_loading) return; // BR-11
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final phone = PhoneNormalizer.normalize(_phoneController.text);

      final user = ref.read(currentUserProvider);
      if (user == null) {
        throw Exception('Sesi login tidak ditemukan');
      }

      await ref
          .read(profileRepositoryProvider)
          .upsertPhoneNumber(
            userId: user.id,
            phoneNumber: phone,
            email: user.email,
            displayName: user.userMetadata?['full_name'] as String?,
          );

      if (mounted) {
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan nomor: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _skipStep() {
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = context.duwitkuColors;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(title: const Text('Lengkapi Profil'), centerTitle: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          colors.heroGradientStart,
                          colors.heroGradientEnd,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                    ),
                    child: Icon(
                      Icons.chat_rounded,
                      size: 34,
                      color: colors.onHero,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Hubungkan WhatsApp',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Catat transaksi langsung dari chat WhatsApp Bot Duwitku.',
                  style: AppTypography.caption(
                    context,
                    color: colors.subtleText,
                  ).copyWith(fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                DuwitkuCard(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.35),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        color: colorScheme.primary,
                        size: 22,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Privasi Anda aman',
                              style: AppTypography.cardTitle(
                                context,
                                color: colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Nomor ini hanya digunakan sebagai jembatan koneksi ke layanan Bot WAHA (notifikasi & auto-reply). Kami tidak melakukan spam atau membagikan nomor Anda.',
                              style: AppTypography.caption(
                                context,
                                color: colorScheme.onSurfaceVariant,
                              ).copyWith(height: 1.45),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                DuwitkuCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _phoneController,
                        enabled: !_loading,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Nomor WhatsApp',
                          hintText: 'Contoh: 08123456789',
                          helperText: 'Format otomatis dinormalisasi ke 628...',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Nomor tidak boleh kosong';
                          }
                          if (!PhoneNormalizer.isValid(
                            PhoneNormalizer.normalize(value),
                          )) {
                            return 'Nomor WhatsApp tidak valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      FilledButton(
                        onPressed: _loading ? null : _savePhoneNumber,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md + 2,
                          ),
                        ),
                        child: _loading
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colorScheme.onPrimary,
                                ),
                              )
                            : const Text('Simpan & Lanjutkan'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextButton(
                  onPressed: _loading ? null : _skipStep,
                  child: Text(
                    'Lewati untuk sekarang',
                    style: TextStyle(
                      color: colors.subtleText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
