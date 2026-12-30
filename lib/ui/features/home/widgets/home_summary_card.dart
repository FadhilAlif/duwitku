import 'package:duwitku/core/providers/home_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Pemilih bulan Beranda. Independen dari filter layar Transaksi (BR-07).
class HomeMonthSelector extends ConsumerWidget {
  const HomeMonthSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(homeSelectedMonthProvider);
    final notifier = ref.read(homeSelectedMonthProvider.notifier);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: 'Bulan sebelumnya',
            icon: const Icon(Icons.chevron_left),
            onPressed: notifier.previousMonth,
          ),
          Text(
            DateFormat.yMMMM('id_ID').format(selectedMonth),
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          IconButton(
            tooltip: 'Bulan berikutnya',
            icon: const Icon(Icons.chevron_right),
            onPressed: notifier.nextMonth,
          ),
        ],
      ),
    );
  }
}

class HomeSummaryCard extends StatelessWidget {
  final double totalAssets;
  final double totalIncome;
  final double totalExpense;
  final double percentageChange;
  final bool isVisible;
  final VoidCallback onToggleVisibility;

  const HomeSummaryCard({
    super.key,
    required this.totalAssets,
    required this.totalIncome,
    required this.totalExpense,
    required this.percentageChange,
    required this.isVisible,
    required this.onToggleVisibility,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final now = DateTime.now();
    final dateText = DateFormat('EEEE, d MMM', 'id_ID').format(now);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [Colors.green.shade600, Colors.green.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(77),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date and Percentage in one compact row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dateText,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(51),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          percentageChange >= 0
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          color: percentageChange > 0
                              ? Colors.redAccent.shade200
                              : Colors.lightGreenAccent.shade100,
                          size: 10,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${percentageChange.abs().toStringAsFixed(1)}% ${percentageChange >= 0 ? 'Naik' : 'Turun'}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(
                      isVisible
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Colors.white,
                      size: 18,
                    ),
                    onPressed: onToggleVisibility,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Pengeluaran (Expense) - Highlighted First
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Pengeluaran',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.arrow_upward,
                    color: Colors.redAccent.shade200,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isVisible
                        ? currencyFormatter.format(totalExpense)
                        : 'Rp ********',
                    style: TextStyle(
                      color: Colors.redAccent.shade200,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Income and Balance Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SummaryItem(
                icon: Icons.arrow_downward,
                title: 'Pemasukan',
                amount: totalIncome,
                color: Colors.lightGreenAccent.shade400,
                formatter: currencyFormatter,
                isVisible: isVisible,
              ),
              _SummaryItem(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Total Aset',
                amount: totalAssets,
                color: Colors.white,
                formatter: currencyFormatter,
                isVisible: isVisible,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.icon,
    required this.title,
    required this.amount,
    required this.color,
    required this.formatter,
    required this.isVisible,
  });

  final IconData icon;
  final String title;
  final double amount;
  final Color color;
  final NumberFormat formatter;
  final bool isVisible;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
                const SizedBox(height: 2),
                Text(
                  isVisible ? formatter.format(amount) : '****',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
