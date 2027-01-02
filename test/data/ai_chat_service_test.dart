import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:duwitku/core/providers/ai_chat_provider.dart';
import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/data/services/ai_chat_service.dart';
import 'package:duwitku/data/services/ai_key_storage_service.dart';
import 'package:duwitku/data/services/ai_proxy_service.dart';
import 'package:duwitku/domain/models/ai_chat_models.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/receipt_item.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockAiProxyService extends Mock implements AiProxyService {}

class _MockDio extends Mock implements Dio {}

void main() {
  final categories = [
    Category(id: 1, name: 'Makan', type: CategoryType.expense, isDefault: true),
  ];
  final wallets = [
    Wallet(
      id: 'w1',
      userId: 'u1',
      name: 'BCA',
      initialBalance: 500000,
      type: WalletType.bank,
      isActive: true,
    ),
  ];

  setUpAll(() {
    registerFallbackValue(AiPersona.assistant);
  });

  group('AiChatService.parseStructuredReply', () {
    test(
      'parses fenced JSON, filters amount <= 0 (BR-02), and sanitizes IDs',
      () {
        const raw = '''```json
{
  "reply": "Sudah dicatat!",
  "suggested_items": [
    {"description": "Kopi", "amount": 25000, "type": "expense", "category_id": 1, "wallet_id": "w1"},
    {"description": "Gratis", "amount": 0, "type": "expense", "category_id": 1, "wallet_id": "w1"},
    {"description": "Bonus", "amount": 100000, "type": "income", "category_id": 999, "wallet_id": "bad"}
  ]
}
```''';

        final parsed = AiChatService.parseStructuredReply(
          raw,
          validCategoryIds: const {1},
          validWalletIds: const {'w1'},
        );

        expect(parsed.reply, 'Sudah dicatat!');
        expect(parsed.suggestedItems, hasLength(2));
        expect(parsed.suggestedItems[0].description, 'Kopi');
        expect(parsed.suggestedItems[0].categoryId, 1);
        expect(parsed.suggestedItems[0].walletId, 'w1');
        expect(parsed.suggestedItems[1].type, TransactionType.income);
        expect(parsed.suggestedItems[1].categoryId, isNull);
        expect(parsed.suggestedItems[1].walletId, isNull);
      },
    );

    test('falls back cleanly to plain text reply on non-JSON output', () {
      final parsed = AiChatService.parseStructuredReply(
        'Halo, pengeluaranmu aman bulan ini.',
        validCategoryIds: const {1},
        validWalletIds: const {'w1'},
      );

      expect(parsed.reply, 'Halo, pengeluaranmu aman bulan ini.');
      expect(parsed.suggestedItems, isEmpty);
    });
  });

  group('AiChatService providers', () {
    test(
      'duwitkuServer delegates to AiProxyService.sendChat with persona and context',
      () async {
        final proxy = _MockAiProxyService();
        final storage = InMemoryAiKeyStorage();
        final service = AiChatService(
          aiProxyService: proxy,
          keyStorage: storage,
        );

        when(
          () => proxy.sendChat(
            message: any(named: 'message'),
            history: any(named: 'history'),
            persona: any(named: 'persona'),
            financialContext: any(named: 'financialContext'),
          ),
        ).thenAnswer(
          (_) async => AiChatReply(
            reply: 'Audit selesai.',
            suggestedItems: [
              ReceiptItem(
                description: 'Kopi',
                amount: 20000,
                type: TransactionType.expense,
              ),
            ],
          ),
        );

        final result = await service.sendMessage(
          config: const AiProviderConfig(
            provider: AiProviderType.duwitkuServer,
          ),
          persona: AiPersona.audit,
          message: 'Audit dong',
          history: const [],
          financialContext: 'Total Aset Aktif: Rp 500.000',
          categories: categories,
          activeWallets: wallets,
        );

        expect(result.reply, 'Audit selesai.');
        expect(result.suggestedItems, hasLength(1));
        verify(
          () => proxy.sendChat(
            message: 'Audit dong',
            history: const [],
            persona: AiPersona.audit,
            financialContext: 'Total Aset Aktif: Rp 500.000',
          ),
        ).called(1);
      },
    );

    test(
      'byokGemini throws when key is missing and sends x-goog-api-key header when set',
      () async {
        final proxy = _MockAiProxyService();
        final dio = _MockDio();
        final storage = InMemoryAiKeyStorage();
        final service = AiChatService(
          aiProxyService: proxy,
          keyStorage: storage,
          dio: dio,
        );

        await expectLater(
          () => service.sendMessage(
            config: const AiProviderConfig(provider: AiProviderType.byokGemini),
            persona: AiPersona.roast,
            message: 'Roast aku',
            history: const [],
            financialContext: 'Pengeluaran: Rp 500.000',
            categories: categories,
            activeWallets: wallets,
          ),
          throwsA(predicate((e) => e.toString().contains('API key Gemini'))),
        );

        await storage.writeGeminiKey('gem-test-\n key ');
        String? capturedUrl;
        Options? capturedOptions;
        Map<String, dynamic>? capturedData;
        when(
          () => dio.post<Map<String, dynamic>>(
            any(),
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenAnswer((inv) async {
          capturedUrl = inv.positionalArguments.first as String;
          capturedOptions = inv.namedArguments[#options] as Options;
          capturedData = inv.namedArguments[#data] as Map<String, dynamic>;
          return Response<Map<String, dynamic>>(
            requestOptions: RequestOptions(path: capturedUrl!),
            statusCode: 200,
            data: {
              'candidates': [
                {
                  'content': {
                    'parts': [
                      {'thought': true, 'text': 'Menyusun roasting...'},
                      {'text': '{"reply":"Kopi terus!","suggested_items":[]}'},
                    ],
                  },
                },
              ],
            },
          );
        });

        final reply = await service.sendMessage(
          config: const AiProviderConfig(
            provider: AiProviderType.byokGemini,
            geminiModel: 'gemini-2.5-flash',
            hasGeminiKey: true,
          ),
          persona: AiPersona.roast,
          message: 'Roast aku',
          history: const [],
          financialContext: 'Pengeluaran: Rp 500.000',
          categories: categories,
          activeWallets: wallets,
        );

        expect(capturedUrl, contains('gemini-3.5-flash-lite:generateContent'));
        expect(capturedOptions?.headers?['x-goog-api-key'], 'gem-test-key');
        final genConfig =
            capturedData?['generationConfig'] as Map<String, dynamic>;
        expect(genConfig.containsKey('temperature'), isFalse);
        expect(genConfig['thinkingConfig'], {'thinkingLevel': 'LOW'});
        expect(reply.reply, 'Kopi terus!');

        when(
          () => dio.post<Map<String, dynamic>>(
            any(),
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: capturedUrl!),
            response: Response(
              requestOptions: RequestOptions(path: capturedUrl!),
              statusCode: 404,
              data: {
                'error': {'message': 'Model not found'},
              },
            ),
          ),
        );

        await expectLater(
          () => service.sendMessage(
            config: const AiProviderConfig(
              provider: AiProviderType.byokGemini,
              hasGeminiKey: true,
            ),
            persona: AiPersona.roast,
            message: 'Roast lagi',
            history: const [],
            financialContext: '',
            categories: categories,
            activeWallets: wallets,
          ),
          throwsA(
            predicate(
              (e) =>
                  e.toString().contains('404') &&
                  e.toString().contains('Model not found'),
            ),
          ),
        );
      },
    );

    test('byokClaude sends x-api-key header and maps 401 cleanly', () async {
      final proxy = _MockAiProxyService();
      final dio = _MockDio();
      final storage = InMemoryAiKeyStorage(claudeKey: 'sk-ant-test');
      final service = AiChatService(
        aiProxyService: proxy,
        keyStorage: storage,
        dio: dio,
      );

      String? capturedUrl;
      Options? capturedOptions;
      Map<String, dynamic>? capturedData;
      when(
        () => dio.post<Map<String, dynamic>>(
          any(),
          data: any(named: 'data'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((inv) async {
        capturedUrl = inv.positionalArguments.first as String;
        capturedOptions = inv.namedArguments[#options] as Options;
        capturedData = inv.namedArguments[#data] as Map<String, dynamic>;
        return Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: capturedUrl!),
          statusCode: 200,
          data: {
            'content': [
              {
                'type': 'text',
                'text': '{"reply":"Claude siap audit.","suggested_items":[]}',
              },
            ],
          },
        );
      });

      final reply = await service.sendMessage(
        config: const AiProviderConfig(
          provider: AiProviderType.byokClaude,
          claudeModel: 'claude-sonnet-4-5',
          hasClaudeKey: true,
        ),
        persona: AiPersona.audit,
        message: 'Audit',
        history: const [],
        financialContext: 'Total Aset Aktif: Rp 500.000',
        categories: categories,
        activeWallets: wallets,
      );

      expect(capturedUrl, 'https://api.anthropic.com/v1/messages');
      expect(capturedOptions?.headers?['x-api-key'], 'sk-ant-test');
      expect(capturedOptions?.headers?['anthropic-version'], '2023-06-01');
      expect(capturedData?['model'], 'claude-sonnet-5-6');
      expect(capturedData?['max_tokens'], 4096);
      expect(capturedData?.containsKey('temperature'), isFalse);
      expect(reply.reply, 'Claude siap audit.');

      when(
        () => dio.post<Map<String, dynamic>>(
          any(),
          data: any(named: 'data'),
          options: any(named: 'options'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/v1/messages'),
          response: Response(
            requestOptions: RequestOptions(path: '/v1/messages'),
            statusCode: 401,
          ),
        ),
      );

      await expectLater(
        () => service.sendMessage(
          config: const AiProviderConfig(
            provider: AiProviderType.byokClaude,
            hasClaudeKey: true,
          ),
          persona: AiPersona.audit,
          message: 'Audit lagi',
          history: const [],
          financialContext: '',
          categories: categories,
          activeWallets: wallets,
        ),
        throwsA(predicate((e) => e.toString().contains('tidak valid'))),
      );
    });

    test('normalizes legacy Gemini and Claude model IDs', () {
      expect(
        AiProviderConfig.normalizeGeminiModel('gemini-2.5-pro'),
        'gemini-3.8-flash',
      );
      expect(
        AiProviderConfig.normalizeGeminiModel('gemini-2.5-flash'),
        'gemini-3.5-flash-lite',
      );
      expect(
        AiProviderConfig.normalizeGeminiModel('gemini-helium'),
        'gemini-helium',
      );
      expect(
        AiProviderConfig.normalizeClaudeModel('claude-haiku-4-5'),
        'claude-haiku-5-5',
      );
      expect(
        AiProviderConfig.normalizeClaudeModel('claude-sonnet-4-5'),
        'claude-sonnet-5-6',
      );
    });

    test('AiProxyService maps undeployed 404 FunctionException cleanly', () {
      final message = AiProxyService.mapFunctionExceptionMessage(
        const FunctionException(
          status: 404,
          details: {
            'code': 'NOT_FOUND',
            'message': 'Requested function was not found',
          },
        ),
      );

      expect(message, contains('belum di-deploy'));
      expect(message, contains('BYOK'));
    });

    test(
      'byokGemini differentiates receiveTimeout, DNS error, and 503',
      () async {
        final proxy = _MockAiProxyService();
        final dio = _MockDio();
        final storage = InMemoryAiKeyStorage(geminiKey: 'gem-test-key');
        final service = AiChatService(
          aiProxyService: proxy,
          keyStorage: storage,
          dio: dio,
        );
        const config = AiProviderConfig(
          provider: AiProviderType.byokGemini,
          hasGeminiKey: true,
        );

        Future<void> expectErrorContains(
          DioException error,
          List<String> substrings,
        ) async {
          when(
            () => dio.post<Map<String, dynamic>>(
              any(),
              data: any(named: 'data'),
              options: any(named: 'options'),
            ),
          ).thenThrow(error);

          await expectLater(
            () => service.sendMessage(
              config: config,
              persona: AiPersona.assistant,
              message: 'Halo',
              history: const [],
              financialContext: '',
              categories: categories,
              activeWallets: wallets,
            ),
            throwsA(
              predicate((e) {
                final text = e.toString();
                return substrings.every(text.contains);
              }),
            ),
          );
        }

        final req = RequestOptions(path: '/generateContent');
        await expectErrorContains(
          DioException(
            requestOptions: req,
            type: DioExceptionType.receiveTimeout,
          ),
          ['timeout', 'gemini-3.5-flash-lite'],
        );
        await expectErrorContains(
          DioException(
            requestOptions: req,
            type: DioExceptionType.connectionError,
            error: const SocketException(
              'Failed host lookup: generativelanguage.googleapis.com',
            ),
          ),
          ['DNS gagal'],
        );
        await expectErrorContains(
          DioException(
            requestOptions: req,
            response: Response(requestOptions: req, statusCode: 503),
          ),
          ['503'],
        );
      },
    );
  });

  group('AiChatNotifier race guard', () {
    test(
      'discards stale reply when clearConversation is called in-flight',
      () async {
        final completer = Completer<AiChatReply>();
        final proxy = _MockAiProxyService();
        when(
          () => proxy.sendChat(
            message: any(named: 'message'),
            history: any(named: 'history'),
            persona: any(named: 'persona'),
            financialContext: any(named: 'financialContext'),
          ),
        ).thenAnswer((_) => completer.future);

        final container = ProviderContainer(
          overrides: [
            currentUserIdProvider.overrideWithValue('user-1'),
            aiKeyStorageProvider.overrideWithValue(InMemoryAiKeyStorage()),
            aiChatServiceProvider.overrideWithValue(
              AiChatService(
                aiProxyService: proxy,
                keyStorage: InMemoryAiKeyStorage(),
              ),
            ),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(aiChatProvider.notifier);
        final sendFuture = notifier.sendMessage(
          'Halo AI',
          wallets: wallets,
          monthTransactions: const <Transaction>[],
          recentTransactions: const <Transaction>[],
          budgets: const <Budget>[],
          categories: categories,
        );

        // Clear conversation before AI finishes responding.
        await Future<void>.delayed(Duration.zero);
        expect(container.read(aiChatProvider).isSending, isTrue);
        notifier.clearConversation();
        expect(container.read(aiChatProvider).messages, isEmpty);
        expect(container.read(aiChatProvider).isSending, isFalse);

        // Complete stale future and confirm nothing is appended.
        completer.complete(const AiChatReply(reply: 'Balasan lama'));
        await sendFuture;

        expect(container.read(aiChatProvider).messages, isEmpty);
        expect(container.read(aiChatProvider).isSending, isFalse);
      },
    );
  });
}
