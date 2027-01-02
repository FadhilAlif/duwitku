import 'package:duwitku/core/utils/icon_helper.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/category_icon_badge.dart';
import 'package:flutter/material.dart';

/// Pemilih ikon kategori bergrup (5 kolom) dengan badge emoji berdimensi & label Bahasa Indonesia.
class CategoryIconPicker extends StatefulWidget {
  const CategoryIconPicker({
    super.key,
    required this.selectedIconName,
    required this.onSelected,
    this.enabled = true,
  });

  final String selectedIconName;
  final ValueChanged<String> onSelected;
  final bool enabled;

  @override
  State<CategoryIconPicker> createState() => _CategoryIconPickerState();
}

class _CategoryIconPickerState extends State<CategoryIconPicker> {
  String? _selectedGroup;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final specs = IconHelper.getPickerSpecs(group: _selectedGroup);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _GroupPill(
                key: const ValueKey('icon_group_chip_all'),
                label: 'Semua',
                selected: _selectedGroup == null,
                onTap: () => setState(() => _selectedGroup = null),
              ),
              for (final group in IconHelper.pickerGroups) ...[
                const SizedBox(width: AppSpacing.xs),
                _GroupPill(
                  key: ValueKey('icon_group_chip_$group'),
                  label: group,
                  selected: _selectedGroup == group,
                  onTap: () => setState(() => _selectedGroup = group),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          height: 220,
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: colors.surfaceMuted.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: colors.cardBorder),
          ),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.xs,
              childAspectRatio: 0.78,
            ),
            itemCount: specs.length,
            itemBuilder: (context, index) {
              final spec = specs[index];
              final isSelected = spec.key == widget.selectedIconName;

              return Material(
                color: isSelected
                    ? colorScheme.primaryContainer.withValues(alpha: 0.65)
                    : colors.surfaceElevated,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  side: BorderSide(
                    color: isSelected ? colorScheme.primary : colors.cardBorder,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: ValueKey('icon_picker_item_${spec.key}'),
                  onTap: widget.enabled
                      ? () => widget.onSelected(spec.key)
                      : null,
                  child: Stack(
                    children: [
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 4,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CategoryIconBadge(
                                iconName: spec.key,
                                size: 36,
                                showShadow: false,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                spec.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      fontSize: 10,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? colorScheme.primary
                                          : colors.subtleText,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (isSelected)
                        Positioned(
                          top: 3,
                          right: 3,
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 13,
                            color: colorScheme.primary,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _GroupPill extends StatelessWidget {
  const _GroupPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      onSelected: (_) => onTap(),
      selectedColor: colorScheme.primaryContainer,
      backgroundColor: colors.surfaceMuted,
      labelStyle: AppTypography.caption(
        context,
        color: selected ? colorScheme.primary : colors.subtleText,
      ).copyWith(fontWeight: FontWeight.w700, fontSize: 11.5),
      shape: const StadiumBorder(),
      side: BorderSide(
        color: selected ? colorScheme.primary : colors.cardBorder,
      ),
    );
  }
}
