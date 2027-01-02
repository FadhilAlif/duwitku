import 'package:duwitku/domain/models/ai_chat_models.dart';
import 'package:duwitku/domain/models/receipt_item.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/currency_text.dart';
import 'package:flutter/material.dart';

/// Bubble pesan percakapan Asisten Keuangan AI beserta pratinjau saran transaksi.
class AiChatBubble extends StatelessWidget {
  const AiChatBubble({
    super.key,
    required this.message,
    required this.onReviewItems,
  });

  final AiChatMessage message;
  final ValueChanged<List<ReceiptItem>> onReviewItems;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final isUser = message.role == AiMessageRole.user;

    final bubbleColor = isUser
        ? colorScheme.primary
        : (message.isError
              ? colorScheme.errorContainer
              : colors.surfaceElevated);
    final textColor = isUser
        ? colorScheme.onPrimary
        : (message.isError
              ? colorScheme.onErrorContainer
              : colorScheme.onSurface);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.84,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(AppSpacing.radiusLg),
              topRight: const Radius.circular(AppSpacing.radiusLg),
              bottomLeft: Radius.circular(
                isUser ? AppSpacing.radiusLg : AppSpacing.radiusSm,
              ),
              bottomRight: Radius.circular(
                isUser ? AppSpacing.radiusSm : AppSpacing.radiusLg,
              ),
            ),
            border: isUser
                ? null
                : Border.all(
                    color: message.isError
                        ? colorScheme.error.withValues(alpha: 0.35)
                        : colors.cardBorder,
                  ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isUser) ...[
                _PersonaBadge(
                  persona: message.persona,
                  isError: message.isError,
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
              SelectableText(
                message.text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: textColor,
                  height: 1.45,
                ),
              ),
              if (!isUser && message.suggestedItems.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                _SuggestedItemsCard(
                  messageId: message.id,
                  items: message.suggestedItems,
                  onReview: () => onReviewItems(message.suggestedItems),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PersonaBadge extends StatelessWidget {
  const _PersonaBadge({required this.persona, required this.isError});

  final AiPersona persona;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final accent = isError
        ? colorScheme.error
        : switch (persona) {
            AiPersona.assistant => colorScheme.primary,
            AiPersona.audit => colors.categoryColor(1),
            AiPersona.roast => colors.warning,
          };

    final icon = isError
        ? Icons.error_outline_rounded
        : switch (persona) {
            AiPersona.assistant => Icons.auto_awesome_rounded,
            AiPersona.audit => Icons.analytics_outlined,
            AiPersona.roast => Icons.local_fire_department_rounded,
          };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: accent),
        const SizedBox(width: 4),
        Text(
          isError ? 'Kendala' : 'Duwitku AI • ${persona.label}',
          style: AppTypography.caption(
            context,
            color: accent,
          ).copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _SuggestedItemsCard extends StatelessWidget {
  const _SuggestedItemsCard({
    required this.messageId,
    required this.items,
    required this.onReview,
  });

  final String messageId;
  final List<ReceiptItem> items;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${items.length} transaksi terdeteksi',
            style: AppTypography.caption(
              context,
              color: colorScheme.primary,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  CurrencyText(
                    item.amount,
                    style: AppTypography.amount(
                      context,
                      color: item.type == TransactionType.income
                          ? colors.income
                          : colors.expense,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton.tonalIcon(
            key: ValueKey('ai_chat_review_button_$messageId'),
            onPressed: onReview,
            icon: const Icon(Icons.fact_check_outlined, size: 18),
            label: const Text('Review & Simpan'),
          ),
        ],
      ),
    );
  }
}

/// Indikator animasi ringkas saat AI sedang menyusun balasan.
class AiTypingIndicator extends StatelessWidget {
  const AiTypingIndicator({super.key, required this.persona});

  final AiPersona persona;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 2,
        ),
        decoration: BoxDecoration(
          color: colors.surfaceElevated,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: colors.cardBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Mode ${persona.label} sedang berpikir...',
              style: AppTypography.caption(context, color: colors.subtleText),
            ),
          ],
        ),
      ),
    );
  }
}
