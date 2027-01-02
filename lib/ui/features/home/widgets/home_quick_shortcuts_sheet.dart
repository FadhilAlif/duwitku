import 'package:duwitku/core/providers/ui_provider.dart';
import 'package:duwitku/domain/models/home_quick_shortcut.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/features/home/widgets/home_shortcut_grid_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Metadata visual (ikon & warna semantik) untuk satu pintasan Beranda.
({IconData icon, Color accent}) styleForHomeShortcut(
  BuildContext context,
  HomeQuickShortcut shortcut,
) {
  final colorScheme = Theme.of(context).colorScheme;
  final colors = context.duwitkuColors;
  return switch (shortcut) {
    HomeQuickShortcut.addTransaction => (
      icon: Icons.edit_note_rounded,
      accent: colorScheme.primary,
    ),
    HomeQuickShortcut.transfer => (
      icon: Icons.swap_horiz_rounded,
      accent: colors.warning,
    ),
    HomeQuickShortcut.budget => (
      icon: Icons.donut_large_rounded,
      accent: colors.income,
    ),
    HomeQuickShortcut.wallet => (
      icon: Icons.account_balance_wallet_outlined,
      accent: colors.categoryColor(1),
    ),
    HomeQuickShortcut.analytics => (
      icon: Icons.analytics_outlined,
      accent: colors.categoryColor(3),
    ),
    HomeQuickShortcut.categories => (
      icon: Icons.category_outlined,
      accent: colors.categoryColor(2),
    ),
    HomeQuickShortcut.scanReceipt => (
      icon: Icons.document_scanner_rounded,
      accent: colors.categoryColor(0),
    ),
    HomeQuickShortcut.voiceInput => (
      icon: Icons.mic_rounded,
      accent: colors.categoryColor(4),
    ),
    HomeQuickShortcut.aiAssistant => (
      icon: Icons.auto_awesome_rounded,
      accent: colorScheme.primary,
    ),
    HomeQuickShortcut.transferHistory => (
      icon: Icons.history_rounded,
      accent: colors.categoryColor(5),
    ),
    HomeQuickShortcut.walletGroups => (
      icon: Icons.workspaces_outlined,
      accent: colors.categoryColor(1),
    ),
    HomeQuickShortcut.importCsv => (
      icon: Icons.upload_file_rounded,
      accent: colors.categoryColor(2),
    ),
    HomeQuickShortcut.notifications => (
      icon: Icons.notifications_outlined,
      accent: colors.warning,
    ),
  };
}

/// Menavigasi pengguna ke screen/tab tujuan untuk sebuah [HomeQuickShortcut].
void navigateHomeShortcut(
  BuildContext context,
  WidgetRef ref,
  HomeQuickShortcut shortcut,
) {
  final tabIndex = shortcut.financeHubTab;
  if (tabIndex != null) {
    ref.read(financeHubTabProvider.notifier).selectTab(tabIndex);
    context.go('/finance');
    return;
  }
  final route = shortcut.route;
  if (route != null) {
    context.push(route);
  }
}

/// Modal bottom sheet "Lainnya" untuk membuka seluruh pintasan dan mengatur
/// 3 pintasan utama yang disematkan pada Beranda.
class HomeQuickShortcutsSheet extends ConsumerStatefulWidget {
  const HomeQuickShortcutsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const HomeQuickShortcutsSheet(),
    );
  }

  @override
  ConsumerState<HomeQuickShortcutsSheet> createState() =>
      _HomeQuickShortcutsSheetState();
}

class _HomeQuickShortcutsSheetState
    extends ConsumerState<HomeQuickShortcutsSheet> {
  bool _isEditing = false;
  late List<HomeQuickShortcut> _draft;
  String? _limitHint;

  @override
  void initState() {
    super.initState();
    _draft = List<HomeQuickShortcut>.of(ref.read(homeQuickShortcutsProvider));
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
      _draft = List<HomeQuickShortcut>.of(ref.read(homeQuickShortcutsProvider));
      _limitHint = null;
    });
  }

  void _toggleShortcut(HomeQuickShortcut shortcut) {
    setState(() {
      if (_draft.contains(shortcut)) {
        _draft.remove(shortcut);
        _limitHint = null;
      } else if (_draft.length < HomeQuickShortcut.pinnedCount) {
        _draft.add(shortcut);
        _limitHint = null;
      } else {
        _limitHint =
            'Maksimal ${HomeQuickShortcut.pinnedCount} pintasan. Hapus salah satu dulu.';
      }
    });
  }

  Future<void> _save() async {
    if (_draft.length != HomeQuickShortcut.pinnedCount) return;
    await ref.read(homeQuickShortcutsProvider.notifier).setShortcuts(_draft);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  void _resetDraft() {
    setState(() {
      _draft = List<HomeQuickShortcut>.of(HomeQuickShortcut.defaultPinned);
      _limitHint = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final pinned = ref.watch(homeQuickShortcutsProvider);
    final activeSet = _isEditing ? _draft.toSet() : pinned.toSet();

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEditing ? 'Atur Pintasan Beranda' : 'Semua Pintasan',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _isEditing
                            ? 'Pilih tepat ${HomeQuickShortcut.pinnedCount} pintasan utama (${_draft.length}/${HomeQuickShortcut.pinnedCount})'
                            : 'Akses cepat ke seluruh fitur Duwitku',
                        style: AppTypography.caption(
                          context,
                          color: colors.subtleText,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  key: const ValueKey('home_shortcuts_edit_toggle'),
                  onPressed: _toggleEdit,
                  icon: Icon(
                    _isEditing ? Icons.close_rounded : Icons.tune_rounded,
                    size: 18,
                  ),
                  label: Text(_isEditing ? 'Batal' : 'Atur'),
                ),
              ],
            ),
            if (_limitHint != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                _limitHint!,
                style: AppTypography.caption(context, color: colors.warning),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                childAspectRatio: 0.86,
              ),
              itemCount: HomeQuickShortcut.values.length,
              itemBuilder: (context, index) {
                final shortcut = HomeQuickShortcut.values[index];
                final style = styleForHomeShortcut(context, shortcut);
                final isSelected = activeSet.contains(shortcut);

                return HomeShortcutGridTile(
                  shortcut: shortcut,
                  icon: style.icon,
                  accent: style.accent,
                  isEditing: _isEditing,
                  isSelected: isSelected,
                  onTap: () {
                    if (_isEditing) {
                      _toggleShortcut(shortcut);
                    } else {
                      final router = GoRouter.of(context);
                      final tabNotifier = ref.read(
                        financeHubTabProvider.notifier,
                      );
                      Navigator.of(context).pop();
                      final tabIndex = shortcut.financeHubTab;
                      if (tabIndex != null) {
                        tabNotifier.selectTab(tabIndex);
                        router.go('/finance');
                      } else if (shortcut.route != null) {
                        router.push(shortcut.route!);
                      }
                    }
                  },
                );
              },
            ),
            if (_isEditing) ...[
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('home_shortcuts_reset_button'),
                      onPressed: _resetDraft,
                      child: const Text('Reset Default'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('home_shortcuts_save_button'),
                      onPressed: _draft.length == HomeQuickShortcut.pinnedCount
                          ? _save
                          : null,
                      child: const Text('Simpan'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.push_pin_rounded,
                    size: 13,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Ikon bertanda pin tampil di Beranda',
                    style: AppTypography.caption(
                      context,
                      color: colors.subtleText,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
