import 'package:duwitku/core/providers/ai_chat_provider.dart';
import 'package:duwitku/core/providers/budget_provider.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/home_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/domain/models/ai_chat_models.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/receipt_item.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:duwitku/ui/features/ai_input/widgets/ai_chat_bubble.dart';
import 'package:duwitku/ui/features/ai_input/widgets/ai_chat_empty_view.dart';
import 'package:duwitku/ui/features/ai_input/widgets/ai_provider_settings_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Layar interaktif Asisten Keuangan AI dengan mode Asisten, Audit, & Roasting
/// serta dukungan provider Duwitku Cloud maupun BYOK Gemini / Claude.
class ChatPromptScreen extends ConsumerStatefulWidget {
  const ChatPromptScreen({super.key});

  @override
  ConsumerState<ChatPromptScreen> createState() => _ChatPromptScreenState();
}

class _ChatPromptScreenState extends ConsumerState<ChatPromptScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _openSettingsSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: const AiProviderSettingsSheet(),
      ),
    );
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final wallets =
        ref.read(walletsStreamProvider).asData?.value ?? const <Wallet>[];
    final monthTrx =
        ref.read(currentMonthTransactionsProvider).asData?.value ??
        const <Transaction>[];
    final recentTrx =
        ref.read(homeRecentTransactionsProvider).asData?.value ??
        const <Transaction>[];
    final budgets =
        ref.read(budgetsStreamProvider).asData?.value ?? const <Budget>[];
    final categories =
        ref.read(categoriesStreamProvider).asData?.value ?? const <Category>[];

    _inputController.clear();
    _scrollToBottom();

    await ref
        .read(aiChatProvider.notifier)
        .sendMessage(
          trimmed,
          wallets: wallets,
          monthTransactions: monthTrx,
          recentTransactions: recentTrx,
          budgets: budgets,
          categories: categories,
        );

    if (!mounted) return;
    _scrollToBottom();
  }

  void _reviewItems(List<ReceiptItem> items) {
    context.push(
      '/batch_review',
      extra: {'items': items, 'sourceType': SourceType.chatPrompt},
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final chatState = ref.watch(aiChatProvider);
    final config =
        ref.watch(aiProviderConfigProvider).asData?.value ??
        const AiProviderConfig();
    final monthCount =
        ref.watch(currentMonthTransactionsProvider).asData?.value.length ?? 0;
    // Keep autoDispose streams active so send() always receives live context.
    ref.watch(walletsStreamProvider);
    ref.watch(categoriesStreamProvider);
    ref.watch(homeRecentTransactionsProvider);
    ref.watch(budgetsStreamProvider);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        centerTitle: true,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Asisten AI'),
            Text(
              config.provider.shortBadge,
              key: const ValueKey('ai_chat_provider_badge'),
              style: AppTypography.caption(
                context,
                color: colorScheme.primary,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          if (chatState.messages.isNotEmpty)
            IconButton(
              key: const ValueKey('ai_chat_clear_button'),
              tooltip: 'Mulai ulang obrolan',
              onPressed: () =>
                  ref.read(aiChatProvider.notifier).clearConversation(),
              icon: const Icon(Icons.refresh_rounded),
            ),
          IconButton(
            key: const ValueKey('ai_chat_settings_button'),
            tooltip: 'Pengaturan Provider & BYOK',
            onPressed: _openSettingsSheet,
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                for (final persona in AiPersona.values)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: ChoiceChip(
                      key: ValueKey('ai_persona_${persona.apiValue}'),
                      label: Text(persona.label),
                      avatar: Icon(switch (persona) {
                        AiPersona.assistant => Icons.auto_awesome_rounded,
                        AiPersona.audit => Icons.analytics_outlined,
                        AiPersona.roast => Icons.local_fire_department_rounded,
                      }, size: 16),
                      selected: chatState.persona == persona,
                      onSelected: (_) =>
                          ref.read(aiChatProvider.notifier).setPersona(persona),
                    ),
                  ),
              ],
            ),
          ),
          if (!config.isReady)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: DuwitkuCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Icon(Icons.key_outlined, color: colors.warning, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        '${config.provider.displayName} butuh API key.',
                        style: AppTypography.caption(
                          context,
                          color: colorScheme.onSurface,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    TextButton(
                      onPressed: _openSettingsSheet,
                      child: const Text('Atur API Key'),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: chatState.messages.isEmpty
                ? AiChatEmptyView(
                    persona: chatState.persona,
                    monthTransactionCount: monthCount,
                    includeContext: chatState.includeFinancialContext,
                    onTapStarter: _send,
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    itemCount:
                        chatState.messages.length +
                        (chatState.isSending ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= chatState.messages.length) {
                        return AiTypingIndicator(persona: chatState.persona);
                      }
                      return AiChatBubble(
                        message: chatState.messages[index],
                        onReviewItems: _reviewItems,
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: colors.surfaceElevated,
              border: Border(top: BorderSide(color: colors.cardBorder)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('ai_chat_input'),
                      controller: _inputController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      enabled: !chatState.isSending,
                      onSubmitted: (value) {
                        if (!chatState.isSending) _send(value);
                      },
                      decoration: InputDecoration(
                        hintText: 'Tanya atau catat transaksi...',
                        isDense: true,
                        filled: true,
                        fillColor: colors.surfaceMuted,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusXl,
                          ),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filled(
                    key: const ValueKey('ai_chat_send_button'),
                    tooltip: 'Kirim',
                    onPressed: chatState.isSending
                        ? null
                        : () => _send(_inputController.text),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
