import 'package:duwitku/core/providers/app_info_provider.dart';
import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/prefs_provider.dart';
import 'package:duwitku/core/providers/ui_provider.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:duwitku/ui/features/profile/widgets/profile_header.dart';
import 'package:duwitku/ui/features/profile/widgets/profile_menu_item.dart';
import 'package:duwitku/ui/features/profile/widgets/profile_section_header.dart';
import 'package:duwitku/ui/features/profile/widgets/whatsapp_bot_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _showSignOutDialog(BuildContext context, WidgetRef ref) async {
    final colorScheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari Duwitku?'),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari akun ini? Anda dapat masuk kembali kapan saja.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authRepositoryProvider).signOut();
    }
  }

  String _themeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'Mengikuti sistem',
    ThemeMode.light => 'Mode terang',
    ThemeMode.dark => 'Mode gelap',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = context.duwitkuColors;
    final themeMode = ref.watch(themeModeProvider);
    final isBalanceVisible = ref.watch(isBalanceVisibleProvider);
    final versionAsync = ref.watch(appVersionProvider);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(title: const Text('Profil'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ProfileHeader(),
            const SizedBox(height: AppSpacing.lg),
            const WhatsAppBotBanner(),
            const ProfileSectionHeader(title: 'Akun'),
            DuwitkuCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ProfileMenuItem(
                    icon: Icons.person_outline_rounded,
                    title: 'Informasi Pribadi',
                    subtitle: 'Kelola nama, nomor WA, & dompet utama',
                    onTap: () => context.push('/edit_profile'),
                  ),
                  ProfileMenuItem(
                    icon: Icons.category_outlined,
                    title: 'Kelola Kategori',
                    subtitle: 'Tambah, ubah, atau hapus kategori Anda',
                    showDivider: false,
                    onTap: () => context.push('/manage_categories'),
                  ),
                ],
              ),
            ),
            const ProfileSectionHeader(title: 'Tampilan & Privasi'),
            DuwitkuCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Padding(
                    key: const ValueKey('theme_mode_selector'),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusMd,
                                ),
                              ),
                              child: Icon(
                                Icons.palette_outlined,
                                color: colorScheme.primary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tema Aplikasi',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _themeLabel(themeMode),
                                    style: AppTypography.caption(
                                      context,
                                      color: colors.subtleText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _ThemeModeSegmentedBar(
                          selected: themeMode,
                          onSelected: (mode) => ref
                              .read(themeModeProvider.notifier)
                              .setThemeMode(mode),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: colors.cardBorder),
                  ProfileMenuItem(
                    icon: isBalanceVisible
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    title: 'Sembunyikan Saldo',
                    subtitle: 'Sensor nominal di Beranda & Dompet',
                    showDivider: false,
                    trailing: Switch.adaptive(
                      key: const ValueKey('profile_hide_balance_switch'),
                      value: !isBalanceVisible,
                      onChanged: (hide) {
                        ref
                            .read(isBalanceVisibleProvider.notifier)
                            .setVisible(!hide);
                        ref
                            .read(isWalletBalanceVisibleProvider.notifier)
                            .setVisible(!hide);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const ProfileSectionHeader(title: 'Lainnya'),
            DuwitkuCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ProfileMenuItem(
                    icon: Icons.auto_awesome_outlined,
                    title: 'Asisten & Audit AI',
                    subtitle: 'Chat, audit, roasting & atur BYOK Gemini/Claude',
                    onTap: () => context.push('/chat_prompt'),
                  ),
                  ProfileMenuItem(
                    icon: Icons.notifications_outlined,
                    title: 'Pengingat & Notifikasi',
                    subtitle: 'Atur jadwal pengingat catatan harian',
                    onTap: () => context.push('/notifications'),
                  ),
                  ProfileMenuItem(
                    icon: Icons.upload_file_rounded,
                    title: 'Import Transaksi CSV',
                    subtitle: 'Pindahkan riwayat dari file CSV eksternal',
                    showDivider: false,
                    onTap: () => context.push('/import_csv'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.tonalIcon(
              key: const ValueKey('profile_sign_out_button'),
              onPressed: () => _showSignOutDialog(context, ref),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Keluar'),
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.errorContainer.withValues(
                  alpha: 0.6,
                ),
                foregroundColor: colorScheme.error,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                shape: const StadiumBorder(),
                textStyle: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: Text(
                'Duwitku ${versionAsync.asData?.value ?? 'v4.0.0'}',
                key: const ValueKey('profile_app_version'),
                style: AppTypography.caption(context, color: colors.subtleText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeModeSegmentedBar extends StatelessWidget {
  const _ThemeModeSegmentedBar({
    required this.selected,
    required this.onSelected,
  });

  final ThemeMode selected;
  final ValueChanged<ThemeMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    const items = [
      (ThemeMode.system, 'Sistem', Icons.brightness_auto_rounded, 'system'),
      (ThemeMode.light, 'Terang', Icons.light_mode_rounded, 'light'),
      (ThemeMode.dark, 'Gelap', Icons.dark_mode_rounded, 'dark'),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        children: [
          for (final (mode, label, icon, keySuffix) in items)
            Expanded(
              child: Semantics(
                selected: selected == mode,
                button: true,
                child: Material(
                  color: selected == mode
                      ? colors.surfaceElevated
                      : colorScheme.surface.withAlpha(0),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  child: InkWell(
                    key: ValueKey('theme_mode_$keySuffix'),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    onTap: () => onSelected(mode),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            icon,
                            size: 16,
                            color: selected == mode
                                ? colorScheme.primary
                                : colors.subtleText,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption(
                                context,
                                color: selected == mode
                                    ? colorScheme.primary
                                    : colors.subtleText,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
