import 'package:duwitku/domain/models/ai_chat_models.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';

/// Tampilan awal Asisten AI berisi info mode persona aktif & contoh prompt.
class AiChatEmptyView extends StatelessWidget {
  const AiChatEmptyView({
    super.key,
    required this.persona,
    required this.monthTransactionCount,
    required this.includeContext,
    required this.onTapStarter,
  });

  final AiPersona persona;
  final int monthTransactionCount;
  final bool includeContext;
  final ValueChanged<String> onTapStarter;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final starters = persona.starterPrompts;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        DuwitkuCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colors.heroGradientStart, colors.heroGradientEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                child: Icon(
                  switch (persona) {
                    AiPersona.assistant => Icons.auto_awesome_rounded,
                    AiPersona.audit => Icons.analytics_outlined,
                    AiPersona.roast => Icons.local_fire_department_rounded,
                  },
                  color: colors.onHero,
                  size: 28,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Mode ${persona.label}',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                persona.subtitle,
                textAlign: TextAlign.center,
                style: AppTypography.caption(context, color: colors.subtleText),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  includeContext
                      ? '$monthTransactionCount transaksi bulan ini siap dianalisis'
                      : 'Ringkasan keuangan tidak disertakan',
                  style: AppTypography.caption(
                    context,
                    color: colorScheme.primary,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Coba Tanya Ini', style: AppTypography.sectionTitle(context)),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < starters.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: DuwitkuCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              onTap: () => onTapStarter(starters[i]),
              child: Row(
                key: ValueKey('ai_starter_$i'),
                children: [
                  Expanded(
                    child: Text(
                      starters[i],
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
