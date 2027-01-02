import 'package:duwitku/core/utils/icon_helper.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/category_icon_badge.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';

/// Ringkasan statistik Master Data Kategori (tanpa kata literal "Bawaan"
/// agar badge pelindung baris bawaan tetap unik).
class CategorySummaryBanner extends StatelessWidget {
  const CategorySummaryBanner({
    super.key,
    required this.totalCount,
    required this.expenseCount,
    required this.incomeCount,
    required this.customCount,
  });

  final int totalCount;
  final int expenseCount;
  final int incomeCount;
  final int customCount;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return DuwitkuCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          _SummaryMetric(
            label: 'Total',
            value: '$totalCount',
            color: colorScheme.primary,
          ),
          _DividerLine(color: colors.cardBorder),
          _SummaryMetric(
            label: 'Pengeluaran',
            value: '$expenseCount',
            color: colors.expense,
          ),
          _DividerLine(color: colors.cardBorder),
          _SummaryMetric(
            label: 'Pemasukan',
            value: '$incomeCount',
            color: colors.income,
          ),
          _DividerLine(color: colors.cardBorder),
          _SummaryMetric(
            label: 'Kustom',
            value: '$customCount',
            color: colors.categoryColor(3),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption(
              context,
              color: colors.subtleText,
            ).copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _DividerLine extends StatelessWidget {
  const _DividerLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 28, color: color);
  }
}

/// Header seksi kategori dengan pill jumlah item.
class CategorySectionHeader extends StatelessWidget {
  const CategorySectionHeader({
    super.key,
    required this.title,
    required this.count,
    required this.accent,
  });

  final String title;
  final int count;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: AppTypography.sectionTitle(context, color: accent)),
        const SizedBox(width: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 2,
          ),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          ),
          child: Text(
            '$count',
            style: AppTypography.caption(
              context,
              color: accent,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

/// Kartu daftar grup kategori dengan badge emoji berdimensi & pelindung kategori bawaan (`BR-09`).
class CategoryGroupCard extends StatelessWidget {
  const CategoryGroupCard({
    super.key,
    required this.categories,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Category> categories;
  final ValueChanged<Category> onEdit;
  final ValueChanged<Category> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = context.duwitkuColors;

    return DuwitkuCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < categories.length; i++) ...[
            Builder(
              builder: (context) {
                final category = categories[i];
                final spec = IconHelper.resolveSpec(
                  iconName: category.iconName,
                  categoryName: category.name,
                );
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      CategoryIconBadge(
                        iconName: category.iconName,
                        categoryName: category.name,
                        size: 46,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              category.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            if (category.name.trim().toLowerCase() !=
                                spec.label.toLowerCase()) ...[
                              const SizedBox(height: 2),
                              Text(
                                spec.label,
                                style: AppTypography.caption(
                                  context,
                                  color: colors.subtleText,
                                ).copyWith(fontSize: 11.5),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (category.isDefault)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm + 2,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surfaceMuted,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                            border: Border.all(color: colors.cardBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.lock_outline_rounded,
                                size: 12,
                                color: colors.subtleText,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Bawaan',
                                style: AppTypography.caption(
                                  context,
                                  color: colors.subtleText,
                                ).copyWith(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        )
                      else
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.edit_outlined,
                                color: colors.subtleText,
                                size: 20,
                              ),
                              onPressed: () => onEdit(category),
                              tooltip: 'Ubah',
                              visualDensity: VisualDensity.compact,
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: colorScheme.error,
                                size: 20,
                              ),
                              onPressed: () => onDelete(category),
                              tooltip: 'Hapus',
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                    ],
                  ),
                );
              },
            ),
            if (i < categories.length - 1)
              Divider(
                height: 1,
                indent: 74,
                endIndent: AppSpacing.lg,
                color: colors.cardBorder,
              ),
          ],
        ],
      ),
    );
  }
}

/// Tampilan kosong ketika pencarian kategori tidak menemukan hasil.
class EmptyCategorySearchView extends StatelessWidget {
  const EmptyCategorySearchView({
    super.key,
    required this.query,
    required this.onReset,
  });

  final String query;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final colors = context.duwitkuColors;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        children: [
          const CategoryIconBadge(iconName: 'category', size: 60),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Kategori tidak ditemukan',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Tidak ada kategori yang cocok dengan "$query".',
            textAlign: TextAlign.center,
            style: AppTypography.caption(context, color: colors.subtleText),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Reset Pencarian'),
          ),
        ],
      ),
    );
  }
}

/// Tampilan kosong ketika belum ada kategori.
class EmptyCategoriesView extends StatelessWidget {
  const EmptyCategoriesView({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CategoryIconBadge(iconName: 'category', size: 72),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Belum Ada Kategori',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Tambahkan kategori untuk mengelompokkan transaksi Anda.',
              textAlign: TextAlign.center,
              style: AppTypography.caption(context, color: colors.subtleText),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Kategori'),
            ),
          ],
        ),
      ),
    );
  }
}
