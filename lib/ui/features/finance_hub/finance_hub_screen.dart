import 'package:duwitku/core/providers/ui_provider.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/features/analytics/analytics_screen.dart';
import 'package:duwitku/ui/features/budget/budget_screen.dart';
import 'package:duwitku/ui/features/wallet/wallet_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Hub Keuangan dengan compact pill segmented TabBar satu baris agar grafik & kartu langsung terlihat.
class FinanceHubScreen extends ConsumerStatefulWidget {
  const FinanceHubScreen({super.key});

  @override
  ConsumerState<FinanceHubScreen> createState() => _FinanceHubScreenState();
}

class _FinanceHubScreenState extends ConsumerState<FinanceHubScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      initialIndex: ref.read(financeHubTabProvider),
      vsync: this,
    );
    _tabController.addListener(_syncProviderFromController);
  }

  void _syncProviderFromController() {
    if (_tabController.indexIsChanging) return;
    ref.read(financeHubTabProvider.notifier).selectTab(_tabController.index);
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_syncProviderFromController)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final activeTab = ref.watch(financeHubTabProvider);

    ref.listen<int>(financeHubTabProvider, (_, next) {
      if (_tabController.index != next) {
        _tabController.animateTo(next);
      }
    });

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: 40,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          'Keuangan',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                        ),
                        if (activeTab == FinanceHubTab.budget)
                          Align(
                            alignment: Alignment.centerRight,
                            child: Container(
                              decoration: BoxDecoration(
                                color: colors.surfaceElevated,
                                shape: BoxShape.circle,
                                border: Border.all(color: colors.cardBorder),
                              ),
                              child: IconButton(
                                key: const ValueKey('budget_settings_button'),
                                tooltip: 'Pengaturan Anggaran',
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  Icons.settings_outlined,
                                  size: 20,
                                  color: colorScheme.onSurface,
                                ),
                                onPressed: () =>
                                    context.push('/budget_settings'),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    height: 44,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: colors.surfaceElevated,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                      border: Border.all(color: colors.cardBorder),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      onTap: (index) => ref
                          .read(financeHubTabProvider.notifier)
                          .selectTab(index),
                      dividerHeight: 0,
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicator: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                      ),
                      labelColor: colorScheme.onPrimary,
                      unselectedLabelColor: colors.subtleText,
                      labelStyle: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                      unselectedLabelStyle: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(fontWeight: FontWeight.w500),
                      labelPadding: EdgeInsets.zero,
                      tabs: const [
                        _CompactTab(
                          icon: Icons.analytics_outlined,
                          label: 'Analitik',
                        ),
                        _CompactTab(
                          icon: Icons.donut_large_outlined,
                          label: 'Anggaran',
                        ),
                        _CompactTab(
                          icon: Icons.account_balance_wallet_outlined,
                          label: 'Dompet',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: const [
                  AnalyticsScreen(),
                  BudgetScreen(),
                  WalletScreen(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactTab extends StatelessWidget {
  const _CompactTab({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 5),
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
