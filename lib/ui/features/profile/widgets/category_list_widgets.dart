import 'package:duwitku/core/utils/icon_helper.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';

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

/// Kartu daftar grup kategori dengan badge squircle & pelindung kategori bawaan (`BR-09`).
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
                final badgeColor = colors.categoryColor(category.id);
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                        child: Icon(
                          IconHelper.getIcon(category.iconName),
                          color: badgeColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          category.name,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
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
                indent: 68,
                endIndent: AppSpacing.lg,
                color: colors.cardBorder,
              ),
          ],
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
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: colors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              ),
              child: Icon(
                Icons.category_outlined,
                size: 36,
                color: colors.subtleText,
              ),
            ),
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
