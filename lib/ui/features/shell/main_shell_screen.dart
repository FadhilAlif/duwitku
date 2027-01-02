import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shell navigasi utama dengan docked 5-slot bottom bar dan tombol `+` di tengah
/// sehingga tidak pernah menutupi konten (`ADR-05` + desain Finora × Olivo).
class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _goBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  void _showAddTransactionModal(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surfaceElevated,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXxl),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Catat Transaksi',
                  style: Theme.of(
                    sheetContext,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  'Pilih cara tercepat mencatat keuanganmu',
                  style: AppTypography.caption(
                    sheetContext,
                    color: colors.subtleText,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _QuickAddOptionTile(
                  icon: Icons.edit_note_rounded,
                  accent: colorScheme.primary,
                  title: 'Catat Manual',
                  subtitle: 'Input pemasukan atau pengeluaran',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push('/transaction_form');
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                _QuickAddOptionTile(
                  icon: Icons.document_scanner_rounded,
                  accent: colors.categoryColor(1),
                  title: 'Pindai Struk (AI)',
                  subtitle: 'Foto struk, otomatis terisi oleh AI',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push('/scan_struk');
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                _QuickAddOptionTile(
                  icon: Icons.mic_rounded,
                  accent: colors.categoryColor(3),
                  title: 'Input Suara (AI)',
                  subtitle: 'Ucapkan transaksi secara natural',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push('/voice_input');
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                _QuickAddOptionTile(
                  icon: Icons.swap_horiz_rounded,
                  accent: colors.warning,
                  title: 'Transfer Dompet',
                  subtitle: 'Pindahkan saldo antar dompet',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push('/transfer');
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                _QuickAddOptionTile(
                  icon: Icons.auto_awesome_rounded,
                  accent: colors.categoryColor(0),
                  title: 'Asisten & Audit AI',
                  subtitle: 'Tanya, audit, roasting & catat via chat',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push('/chat_prompt');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentIndex = navigationShell.currentIndex;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: colors.surfaceElevated,
          border: Border(top: BorderSide(color: colors.cardBorder)),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.05),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: [
                _NavTabItem(
                  itemKey: const ValueKey('nav_tab_0'),
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Beranda',
                  selected: currentIndex == 0,
                  onTap: () => _goBranch(0),
                ),
                _NavTabItem(
                  itemKey: const ValueKey('nav_tab_1'),
                  icon: Icons.receipt_long_outlined,
                  activeIcon: Icons.receipt_long_rounded,
                  label: 'Transaksi',
                  selected: currentIndex == 1,
                  onTap: () => _goBranch(1),
                ),
                Expanded(
                  child: Center(
                    child: Tooltip(
                      message: 'Tambah Transaksi',
                      child: Material(
                        color: colorScheme.primary.withAlpha(0),
                        child: InkWell(
                          key: const ValueKey('nav_quick_add_button'),
                          onTap: () => _showAddTransactionModal(context),
                          borderRadius: BorderRadius.circular(18),
                          child: Ink(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  colors.heroGradientStart,
                                  colors.heroGradientEnd,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: isDark
                                  ? null
                                  : [
                                      BoxShadow(
                                        color: colorScheme.primary.withValues(
                                          alpha: 0.30,
                                        ),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                            ),
                            child: Icon(
                              Icons.add_rounded,
                              color: colors.onHero,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _NavTabItem(
                  itemKey: const ValueKey('nav_tab_2'),
                  icon: Icons.pie_chart_outline_rounded,
                  activeIcon: Icons.pie_chart_rounded,
                  label: 'Keuangan',
                  selected: currentIndex == 2,
                  onTap: () => _goBranch(2),
                ),
                _NavTabItem(
                  itemKey: const ValueKey('nav_tab_3'),
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'Profil',
                  selected: currentIndex == 3,
                  onTap: () => _goBranch(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.itemKey,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Key itemKey;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final tint = selected ? colorScheme.primary : colors.subtleText;

    return Expanded(
      child: InkWell(
        key: itemKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? colorScheme.primaryContainer
                      : colorScheme.surface.withAlpha(0),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Icon(
                  selected ? activeIcon : icon,
                  color: tint,
                  size: 22,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: tint,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAddOptionTile extends StatelessWidget {
  const _QuickAddOptionTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;

    return Material(
      color: colors.surfaceMuted,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.cardTitle(context)),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.caption(
                        context,
                        color: colors.subtleText,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colors.subtleText),
            ],
          ),
        ),
      ),
    );
  }
}
