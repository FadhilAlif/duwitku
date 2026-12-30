import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';

/// Placeholder shimmer untuk layar Analitik saat data masih dimuat.
class AnalyticsLoadingPlaceholder extends StatelessWidget {
  const AnalyticsLoadingPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;

    Widget bar({double width = double.infinity, double height = 16}) =>
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        bar(width: 220, height: 18),
        const SizedBox(height: AppSpacing.md),
        DuwitkuCard(
          child: SizedBox(
            height: 220,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                bar(width: 18, height: 80),
                bar(width: 18, height: 150),
                bar(width: 18, height: 110),
                bar(width: 18, height: 180),
                bar(width: 18, height: 90),
                bar(width: 18, height: 130),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        DuwitkuCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              bar(width: 160),
              const SizedBox(height: AppSpacing.md),
              bar(height: 28),
              const SizedBox(height: AppSpacing.sm),
              bar(width: 200),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        DuwitkuCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              bar(width: 180),
              const SizedBox(height: AppSpacing.md),
              bar(height: 64),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        DuwitkuCard(
          child: Center(
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
        ),
      ],
    );
  }
}
