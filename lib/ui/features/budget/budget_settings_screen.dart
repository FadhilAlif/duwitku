import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/budget_provider.dart';
import 'package:duwitku/core/providers/home_provider.dart';
import 'package:duwitku/core/providers/prefs_provider.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/budget_cycle_mode.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:duwitku/ui/features/budget/widgets/budget_cycle_mode_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Layar Pengaturan Anggaran: mode siklus bulanan & aksi cepat salin/reset.
class BudgetSettingsScreen extends ConsumerStatefulWidget {
  const BudgetSettingsScreen({super.key});

  @override
  ConsumerState<BudgetSettingsScreen> createState() =>
      _BudgetSettingsScreenState();
}

class _BudgetSettingsScreenState extends ConsumerState<BudgetSettingsScreen> {
  bool _isBusy = false;

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    final colors = context.duwitkuColors;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? colors.expense : null,
        ),
      );
  }

  Future<void> _selectMode(BudgetCycleMode mode) async {
    if (_isBusy) return;
    final currentMode = ref.read(budgetCycleModeProvider);
    if (currentMode == mode) return;

    setState(() => _isBusy = true);
    try {
      await ref.read(budgetCycleModeProvider.notifier).setMode(mode);
      if (mode == BudgetCycleMode.recurringMonthly) {
        final userId = ref.read(currentUserIdProvider);
        final selectedMonth = ref.read(budgetMonthProvider);
        final now = DateTime.now();
        final currentMonth = DateTime(now.year, now.month);
        final isViewingCurrentMonth =
            selectedMonth.year == now.year && selectedMonth.month == now.month;
        final currentBudgets =
            ref.read(budgetsStreamProvider).asData?.value ?? const <Budget>[];

        if (userId != null &&
            (!isViewingCurrentMonth || currentBudgets.isEmpty)) {
          await ref
              .read(localPrefsServiceProvider)
              ?.clearLastBudgetRolloverMonth(userId);
        }

        final copied = await ref
            .read(budgetRolloverControllerProvider)
            .maybeAutoRollover(month: currentMonth, now: now);
        if (copied > 0) {
          ref.invalidate(homeMonthBudgetsProvider);
          _showMessage(
            'Mode berulang aktif. $copied anggaran bulan sebelumnya disalin.',
          );
        } else {
          _showMessage('Mode anggaran diubah ke Berulang Tiap Bulan.');
        }
      } else {
        _showMessage('Mode anggaran diubah ke Mulai dari Awal.');
      }
    } catch (e) {
      _showMessage('Gagal memperbarui pengaturan: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _copyFromPrevious(DateTime selectedMonth) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      final copied = await ref
          .read(budgetRolloverControllerProvider)
          .copyFromPreviousMonth(selectedMonth);
      final monthLabel = DateFormat.yMMMM('id_ID').format(selectedMonth);
      if (copied > 0) {
        ref.invalidate(homeMonthBudgetsProvider);
        _showMessage('$copied anggaran disalin ke $monthLabel.');
      } else {
        _showMessage('Tidak ada anggaran baru untuk disalin ke $monthLabel.');
      }
    } catch (e) {
      _showMessage('Gagal menyalin anggaran: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _confirmClearMonth(
    DateTime selectedMonth,
    int budgetCount,
  ) async {
    if (_isBusy || budgetCount == 0) return;
    final monthLabel = DateFormat.yMMMM('id_ID').format(selectedMonth);
    final colorScheme = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kosongkan Anggaran'),
        content: Text(
          'Hapus $budgetCount anggaran pada $monthLabel agar bisa mulai dari awal?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx, rootNavigator: true).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx, rootNavigator: true).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            child: const Text('Kosongkan'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _isBusy = true);
    try {
      final deleted = await ref
          .read(budgetRolloverControllerProvider)
          .clearMonthBudgets(selectedMonth);
      if (deleted > 0) {
        ref.invalidate(homeMonthBudgetsProvider);
      }
      _showMessage('$deleted anggaran pada $monthLabel berhasil dikosongkan.');
    } catch (e) {
      _showMessage('Gagal mengosongkan anggaran: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final cycleMode = ref.watch(budgetCycleModeProvider);
    final selectedMonth = ref.watch(budgetMonthProvider);
    final budgets =
        ref.watch(budgetsStreamProvider).asData?.value ?? const <Budget>[];
    final monthLabel = DateFormat.yMMMM('id_ID').format(selectedMonth);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Anggaran'),
        centerTitle: true,
      ),
      body: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          Text(
            'Cara Berjalan Anggaran',
            style: AppTypography.sectionTitle(context),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Pilih apakah anggaran otomatis berlanjut tiap bulan atau dibuat ulang dari awal.',
            style: AppTypography.caption(context, color: colors.subtleText),
          ),
          const SizedBox(height: AppSpacing.md),
          BudgetCycleModeCard(
            key: const ValueKey('budget_cycle_option_recurring'),
            mode: BudgetCycleMode.recurringMonthly,
            icon: Icons.autorenew_rounded,
            selected: cycleMode == BudgetCycleMode.recurringMonthly,
            enabled: !_isBusy,
            onTap: () => _selectMode(BudgetCycleMode.recurringMonthly),
          ),
          const SizedBox(height: AppSpacing.md),
          BudgetCycleModeCard(
            key: const ValueKey('budget_cycle_option_start_fresh'),
            mode: BudgetCycleMode.startFresh,
            icon: Icons.restart_alt_rounded,
            selected: cycleMode == BudgetCycleMode.startFresh,
            enabled: !_isBusy,
            onTap: () => _selectMode(BudgetCycleMode.startFresh),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Aksi Cepat ($monthLabel)',
            style: AppTypography.sectionTitle(context),
          ),
          const SizedBox(height: AppSpacing.md),
          DuwitkuCard(
            key: const ValueKey('budget_settings_copy_previous'),
            onTap: _isBusy ? null : () => _copyFromPrevious(selectedMonth),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Icon(
                    Icons.copy_all_rounded,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Salin Anggaran Bulan Lalu',
                        style: AppTypography.cardTitle(context),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Salin batas kategori yang belum ada di $monthLabel.',
                        style: AppTypography.caption(
                          context,
                          color: colors.subtleText,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_isBusy)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Icon(Icons.chevron_right_rounded, color: colors.subtleText),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          DuwitkuCard(
            key: const ValueKey('budget_settings_clear_month'),
            onTap: _isBusy || budgets.isEmpty
                ? null
                : () => _confirmClearMonth(selectedMonth, budgets.length),
            child: Opacity(
              opacity: budgets.isEmpty ? 0.5 : 1.0,
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: colors.expenseContainer,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Icon(
                      Icons.delete_sweep_outlined,
                      color: colors.expense,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kosongkan & Mulai dari Awal',
                          style: AppTypography.cardTitle(
                            context,
                            color: colors.expense,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          budgets.isEmpty
                              ? 'Belum ada anggaran di $monthLabel.'
                              : 'Hapus ${budgets.length} anggaran pada $monthLabel.',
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
          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(color: colors.cardBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: colors.subtleText,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Mengubah mode siklus anggaran tidak memengaruhi riwayat anggaran pada bulan-bulan sebelumnya.',
                    style: AppTypography.caption(
                      context,
                      color: colors.subtleText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
