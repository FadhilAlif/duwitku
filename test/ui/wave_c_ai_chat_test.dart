import 'dart:async';

import 'package:duwitku/core/providers/ai_chat_provider.dart';
import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/budget_provider.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/home_provider.dart';
import 'package:duwitku/core/providers/prefs_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/data/services/ai_chat_service.dart';
import 'package:duwitku/data/services/ai_key_storage_service.dart';
import 'package:duwitku/data/services/ai_proxy_service.dart';
import 'package:duwitku/domain/models/ai_chat_models.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/receipt_item.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_theme.dart';
import 'package:duwitku/ui/features/ai_input/chat_prompt_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAiProxyService extends Mock implements AiProxyService {}

class _FakeAiChatService extends AiChatService {
  _FakeAiChatService({required super.keyStorage})
    : super(aiProxyService: _MockAiProxyService());

  final List<String> capturedContexts = [];
  final List<AiPersona> capturedPersonas = [];
  int callCount = 0;
  Completer<AiChatReply>? pendingCompleter;

  @override
  Future<AiChatReply> sendMessage({
    required AiProviderConfig config,
    required AiPersona persona,
    required String message,
    required List<AiChatMessage> history,
    required String financialContext,
    required List<Category> categories,
    required List<Wallet> activeWallets,
  }) async {
    callCount++;
    capturedContexts.add(financialContext);
    capturedPersonas.add(persona);
    if (pendingCompleter != null) {
      return pendingCompleter!.future;
    }
    return AiChatReply(
      reply: 'Terdeteksi transaksi dari chat!',
      suggestedItems: [
        ReceiptItem(
          description: 'Kopi Susu',
          amount: 25000,
          type: TransactionType.expense,
        ),
      ],
    );
  }
}

void main() {
  testWidgets(
    'ChatPromptScreen switches personas, sends context with BR-11 guard, and saves Claude BYOK key',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final keyStorage = InMemoryAiKeyStorage();
      final fakeService = _FakeAiChatService(keyStorage: keyStorage)
        ..pendingCompleter = Completer<AiChatReply>();

      final wallet = Wallet(
        id: 'w1',
        userId: 'user-1',
        name: 'BCA',
        initialBalance: 1000000,
        type: WalletType.bank,
        isActive: true,
      );
      final category = Category(
        id: 1,
        name: 'Makan',
        type: CategoryType.expense,
        isDefault: true,
      );
      final tx = Transaction(
        id: 't1',
        userId: 'user-1',
        categoryId: 1,
        walletId: 'w1',
        amount: 25000,
        transactionDate: DateTime(2027, 1, 2),
        type: TransactionType.expense,
        sourceType: SourceType.app,
        description: 'Bakso',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            currentUserIdProvider.overrideWithValue('user-1'),
            aiKeyStorageProvider.overrideWithValue(keyStorage),
            aiChatServiceProvider.overrideWithValue(fakeService),
            walletsStreamProvider.overrideWith((_) => Stream.value([wallet])),
            categoriesStreamProvider.overrideWith(
              (_) => Stream.value([category]),
            ),
            currentMonthTransactionsProvider.overrideWith(
              (_) => Stream.value([tx]),
            ),
            homeRecentTransactionsProvider.overrideWith(
              (_) => Stream.value([tx]),
            ),
            budgetsStreamProvider.overrideWith(
              (_) => Stream.value(const <Budget>[]),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const ChatPromptScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch persona pills and confirm starter prompts update.
      await tester.tap(find.byKey(const ValueKey('ai_persona_audit')));
      await tester.pumpAndSettle();
      expect(
        find.text('Audit kondisi keuangan saya bulan ini secara lengkap'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('ai_persona_roast')));
      await tester.pumpAndSettle();
      expect(
        find.text('Roasting kebiasaan belanja saya bulan ini dong'),
        findsOneWidget,
      );

      // Submit message and verify BR-11 disables send button while pending.
      await tester.enterText(
        find.byKey(const ValueKey('ai_chat_input')),
        'Kopi Susu 25rb',
      );
      await tester.tap(find.byKey(const ValueKey('ai_chat_send_button')));
      await tester.pump();

      expect(fakeService.callCount, 1);
      expect(fakeService.capturedPersonas.first, AiPersona.roast);
      expect(
        fakeService.capturedContexts.first,
        contains('Total Aset Aktif: Rp 1.000.000'),
      );

      final sendBtn = tester.widget<IconButton>(
        find.byKey(const ValueKey('ai_chat_send_button')),
      );
      expect(sendBtn.onPressed, isNull);

      // Complete pending AI reply and confirm Review & Simpan button shows.
      fakeService.pendingCompleter!.complete(
        AiChatReply(
          reply: 'Terdeteksi transaksi dari chat!',
          suggestedItems: [
            ReceiptItem(
              description: 'Kopi Susu',
              amount: 25000,
              type: TransactionType.expense,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Terdeteksi transaksi dari chat!'), findsOneWidget);
      expect(find.text('Review & Simpan'), findsOneWidget);

      // Open BYOK settings, select Claude, save API key, confirm badge updates.
      await tester.tap(find.byKey(const ValueKey('ai_chat_settings_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('ai_provider_option_claude')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('byok_claude_key_field')),
        'sk-ant-demo-123',
      );
      await tester.tap(find.byKey(const ValueKey('byok_claude_save_button')));
      await tester.pumpAndSettle();

      expect(await keyStorage.readClaudeKey(), 'sk-ant-demo-123');
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pumpAndSettle();

      expect(find.text('Claude BYOK'), findsOneWidget);
    },
  );
}
