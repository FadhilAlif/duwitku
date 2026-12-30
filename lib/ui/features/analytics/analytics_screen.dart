import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/use_cases/analytics_calculator.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/month_selector.dart';
import 'package:duwitku/ui/features/analytics/providers/analytics_provider.dart';
import 'package:duwitku/ui/features/analytics/widgets/analytics_loading_placeholder.dart';
import 'package:duwitku/ui/features/analytics/widgets/daily_average_card.dart';
import 'package:duwitku/ui/features/analytics/widgets/expense_free_days_card.dart';
import 'package:duwitku/ui/features/analytics/widgets/income_expense_bar_chart.dart';
import 'package:duwitku/ui/features/analytics/widgets/month_comparison_card.dart';
import 'package:duwitku/ui/features/analytics/widgets/smart_overview_pie_chart.dart';
import 'package:duwitku/ui/features/analytics/widgets/top_transactions_section.dart';
import 'package:duwitku/ui/features/analytics/widgets/total_spending_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Layar Analitik modular v4.1 (`<= 240` LOC), bebas hardcoded color.
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final granularity = ref.watch(analyticsGranularityProvider);
    final selectedMonth = ref.watch(analyticsDateProvider);
    final dateNotifier = ref.read(analyticsDateProvider.notifier);

    final startDate = DateTime(selectedMonth.year, selectedMonth.month, 1);
    final endDate = DateTime(
      selectedMonth.year,
      selectedMonth.month + 1,
      0,
      23,
      59,
      59,
    );
    final range = DateTimeRange(start: startDate, end: endDate);

    final transactionsAsync = ref.watch(analyticsTransactionsProvider(range));
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final isLoading = transactionsAsync.isLoading || categoriesAsync.isLoading;
    final hasError = !isLoading && transactionsAsync.hasError;

    void refresh() {
      ref.invalidate(analyticsTransactionsProvider(range));
      ref.invalidate(categoriesStreamProvider);
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          refresh();
          await Future<void>.delayed(const Duration(milliseconds: 300));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: AppSpacing.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MonthSelector(
                selectedMonth: selectedMonth,
                padding: EdgeInsets.zero,
                onPrevious: dateNotifier.previousMonth,
                onNext: dateNotifier.nextMonth,
              ),
              const SizedBox(height: AppSpacing.md),
              _GranularityPillToggle(
                granularity: granularity,
                onChanged: (value) => ref
                    .read(analyticsGranularityProvider.notifier)
                    .setGranularity(value),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (isLoading)
                const Skeletonizer(
                  enabled: true,
                  child: AnalyticsLoadingPlaceholder(),
                )
              else if (hasError)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xxl,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          size: 48,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const Text('Gagal memuat data analitik.'),
                        const SizedBox(height: AppSpacing.lg),
                        FilledButton.icon(
                          onPressed: refresh,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                _AnalyticsSections(
                  transactions:
                      transactionsAsync.asData?.value ?? const <Transaction>[],
                  categories:
                      categoriesAsync.asData?.value ?? const <Category>[],
                  granularity: granularity,
                  selectedMonth: selectedMonth,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GranularityPillToggle extends StatelessWidget {
  const _GranularityPillToggle({
    required this.granularity,
    required this.onChanged,
  });

  final AnalyticsGranularity granularity;
  final ValueChanged<AnalyticsGranularity> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Row(
        children: [
          for (final option in const [
            (value: AnalyticsGranularity.daily, label: 'Harian'),
            (value: AnalyticsGranularity.weekly, label: 'Mingguan'),
          ])
            Expanded(
              child: InkWell(
                onTap: () => onChanged(option.value),
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: granularity == option.value
                        ? colorScheme.primary
                        : colors.surfaceElevated.withAlpha(0),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Text(
                    option.label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: granularity == option.value
                          ? colorScheme.onPrimary
                          : colors.subtleText,
                      fontWeight: granularity == option.value
                          ? FontWeight.w700
                          : FontWeight.w500,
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

class _AnalyticsSections extends StatelessWidget {
  const _AnalyticsSections({
    required this.transactions,
    required this.categories,
    required this.granularity,
    required this.selectedMonth,
  });

  final List<Transaction> transactions;
  final List<Category> categories;
  final AnalyticsGranularity granularity;
  final DateTime selectedMonth;

  @override
  Widget build(BuildContext context) {
    final totals = AnalyticsCalculator.calculateTotals(transactions);
    final primary = Theme.of(context).colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          icon: Icons.bar_chart_rounded,
          title: 'Tren Pemasukan & Pengeluaran',
          color: primary,
        ),
        const SizedBox(height: AppSpacing.sm),
        IncomeExpenseBarChart(
          transactions: transactions,
          granularity: granularity,
          selectedMonth: selectedMonth,
        ),
        const SizedBox(height: AppSpacing.lg),
        TotalSpendingCard(totals: totals),
        const SizedBox(height: AppSpacing.lg),
        DailyAverageCard(
          transactions: transactions,
          selectedMonth: selectedMonth,
        ),
        const SizedBox(height: AppSpacing.lg),
        MonthComparisonCard(
          currentTransactions: transactions,
          selectedMonth: selectedMonth,
        ),
        const SizedBox(height: AppSpacing.lg),
        ExpenseFreeDaysCard(
          transactions: transactions,
          selectedMonth: selectedMonth,
        ),
        const SizedBox(height: AppSpacing.xl),
        _SectionHeader(
          icon: Icons.pie_chart_rounded,
          title: 'Smart Overview',
          color: primary,
        ),
        const SizedBox(height: AppSpacing.sm),
        SmartOverviewPieChart(
          transactions: transactions,
          categories: categories,
        ),
        const SizedBox(height: AppSpacing.xl),
        _SectionHeader(
          icon: Icons.trending_up_rounded,
          title: 'Top Transaksi',
          color: primary,
        ),
        const SizedBox(height: AppSpacing.sm),
        TopTransactionsSection(
          transactions: transactions,
          categories: categories,
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.color,
  });

  final IconData icon;
  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: AppSpacing.sm),
        Text(title, style: AppTypography.sectionTitle(context)),
      ],
    );
  }
}
