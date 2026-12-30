import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_nav_bar/google_nav_bar.dart';

/// Shell navigasi utama 4 tab berbasis `StatefulShellRoute.indexedStack`
/// sehingga state, stream, dan posisi scroll tiap tab tetap terjaga (`ADR-05`).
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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: AppSpacing.sm),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
              ),
              ListTile(
                title: Text(
                  'Tambah Transaksi Baru',
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.edit_document, color: colorScheme.primary),
                title: const Text('Buat Transaksi'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.push('/transaction_form');
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.camera_alt_outlined,
                  color: colorScheme.primary,
                ),
                title: const Text('Pindai Struk'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.push('/scan_struk');
                },
              ),
              ListTile(
                leading: Icon(Icons.keyboard_voice, color: colorScheme.primary),
                title: const Text('Input Suara'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.push('/voice_input');
                },
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Scaffold(
      body: navigationShell,
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah Transaksi',
        onPressed: () => _showAddTransactionModal(context),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceElevated,
          border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
          boxShadow: [
            BoxShadow(
              blurRadius: 16,
              color: colorScheme.shadow.withValues(alpha: 0.08),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            child: GNav(
              rippleColor: colorScheme.primaryContainer,
              hoverColor: colorScheme.surfaceContainerHighest,
              gap: AppSpacing.xs,
              activeColor: colorScheme.onPrimary,
              iconSize: 22,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 10,
              ),
              duration: const Duration(milliseconds: 300),
              tabBackgroundColor: colorScheme.primary,
              color: colors.subtleText,
              tabs: const [
                GButton(icon: Icons.home, text: 'Beranda'),
                GButton(icon: Icons.list_alt, text: 'Transaksi'),
                GButton(icon: Icons.analytics_outlined, text: 'Keuangan'),
                GButton(icon: Icons.person, text: 'Profil'),
              ],
              selectedIndex: navigationShell.currentIndex,
              onTabChange: _goBranch,
            ),
          ),
        ),
      ),
    );
  }
}
