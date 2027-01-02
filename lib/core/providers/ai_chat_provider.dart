import 'package:dio/dio.dart';
import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/gemini_provider.dart';
import 'package:duwitku/core/providers/prefs_provider.dart';
import 'package:duwitku/data/services/ai_chat_service.dart';
import 'package:duwitku/data/services/ai_key_storage_service.dart';
import 'package:duwitku/domain/models/ai_chat_models.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/domain/use_cases/financial_context_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final aiKeyStorageProvider = Provider<AiKeyStorage>(
  (ref) => SecureAiKeyStorage(),
);

final aiChatDioProvider = Provider<Dio>(
  (ref) => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 45),
    ),
  ),
);

final aiChatServiceProvider = Provider<AiChatService>((ref) {
  return AiChatService(
    aiProxyService: ref.watch(aiProxyServiceProvider),
    keyStorage: ref.watch(aiKeyStorageProvider),
    dio: ref.watch(aiChatDioProvider),
  );
});

/// Mengelola pilihan provider AI (Server / Gemini BYOK / Claude BYOK)
/// serta status keberadaan API key di secure storage (`BR-16`).
class AiProviderConfigNotifier extends AsyncNotifier<AiProviderConfig> {
  @override
  Future<AiProviderConfig> build() async {
    ref.watch(currentUserIdProvider);
    final prefs = ref.watch(localPrefsServiceProvider);
    final storage = ref.watch(aiKeyStorageProvider);

    final geminiKey = await storage.readGeminiKey();
    final claudeKey = await storage.readClaudeKey();

    final storedGemini = prefs?.getAiGeminiModel();
    final storedClaude = prefs?.getAiClaudeModel();
    final geminiModel = AiProviderConfig.normalizeGeminiModel(storedGemini);
    final claudeModel = AiProviderConfig.normalizeClaudeModel(storedClaude);

    if (storedGemini != null && storedGemini != geminiModel) {
      await prefs?.setAiGeminiModel(geminiModel);
    }
    if (storedClaude != null && storedClaude != claudeModel) {
      await prefs?.setAiClaudeModel(claudeModel);
    }

    return AiProviderConfig(
      provider: prefs?.getAiProviderType() ?? AiProviderType.duwitkuServer,
      geminiModel: geminiModel,
      claudeModel: claudeModel,
      hasGeminiKey: geminiKey != null && geminiKey.isNotEmpty,
      hasClaudeKey: claudeKey != null && claudeKey.isNotEmpty,
    );
  }

  Future<void> selectProvider(AiProviderType provider) async {
    final current = state.asData?.value ?? const AiProviderConfig();
    state = AsyncData(current.copyWith(provider: provider));
    await ref.read(localPrefsServiceProvider)?.setAiProviderType(provider);
  }

  Future<void> saveGeminiSettings({String? apiKey, String? model}) async {
    final storage = ref.read(aiKeyStorageProvider);
    final prefs = ref.read(localPrefsServiceProvider);
    final current = state.asData?.value ?? const AiProviderConfig();

    var hasKey = current.hasGeminiKey;
    if (apiKey != null) {
      final trimmed = apiKey.trim();
      if (trimmed.isNotEmpty) {
        await storage.writeGeminiKey(trimmed);
        hasKey = true;
      }
    }

    final nextModel = (model != null && model.trim().isNotEmpty)
        ? AiProviderConfig.normalizeGeminiModel(model)
        : current.geminiModel;
    if (model != null && model.trim().isNotEmpty) {
      await prefs?.setAiGeminiModel(nextModel);
    }

    if (!ref.mounted) return;
    state = AsyncData(
      current.copyWith(geminiModel: nextModel, hasGeminiKey: hasKey),
    );
  }

  Future<void> clearGeminiKey() async {
    await ref.read(aiKeyStorageProvider).deleteGeminiKey();
    if (!ref.mounted) return;
    final current = state.asData?.value ?? const AiProviderConfig();
    state = AsyncData(current.copyWith(hasGeminiKey: false));
  }

  Future<void> saveClaudeSettings({String? apiKey, String? model}) async {
    final storage = ref.read(aiKeyStorageProvider);
    final prefs = ref.read(localPrefsServiceProvider);
    final current = state.asData?.value ?? const AiProviderConfig();

    var hasKey = current.hasClaudeKey;
    if (apiKey != null) {
      final trimmed = apiKey.trim();
      if (trimmed.isNotEmpty) {
        await storage.writeClaudeKey(trimmed);
        hasKey = true;
      }
    }

    final nextModel = (model != null && model.trim().isNotEmpty)
        ? AiProviderConfig.normalizeClaudeModel(model)
        : current.claudeModel;
    if (model != null && model.trim().isNotEmpty) {
      await prefs?.setAiClaudeModel(nextModel);
    }

    if (!ref.mounted) return;
    state = AsyncData(
      current.copyWith(claudeModel: nextModel, hasClaudeKey: hasKey),
    );
  }

  Future<void> clearClaudeKey() async {
    await ref.read(aiKeyStorageProvider).deleteClaudeKey();
    if (!ref.mounted) return;
    final current = state.asData?.value ?? const AiProviderConfig();
    state = AsyncData(current.copyWith(hasClaudeKey: false));
  }
}

final aiProviderConfigProvider =
    AsyncNotifierProvider<AiProviderConfigNotifier, AiProviderConfig>(
      AiProviderConfigNotifier.new,
    );

/// State immutable percakapan Asisten Keuangan AI.
class AiChatState {
  const AiChatState({
    this.messages = const [],
    this.persona = AiPersona.assistant,
    this.isSending = false,
    this.includeFinancialContext = true,
  });

  final List<AiChatMessage> messages;
  final AiPersona persona;
  final bool isSending;
  final bool includeFinancialContext;

  AiChatState copyWith({
    List<AiChatMessage>? messages,
    AiPersona? persona,
    bool? isSending,
    bool? includeFinancialContext,
  }) {
    return AiChatState(
      messages: messages ?? this.messages,
      persona: persona ?? this.persona,
      isSending: isSending ?? this.isSending,
      includeFinancialContext:
          includeFinancialContext ?? this.includeFinancialContext,
    );
  }
}

/// Notifier percakapan AI dengan reset otomatis saat ganti akun (`BR-16`)
/// serta guard anti double-submit (`BR-11`) & race condition async.
class AiChatNotifier extends Notifier<AiChatState> {
  static const _uuid = Uuid();
  int _generation = 0;

  @override
  AiChatState build() {
    ref.watch(currentUserIdProvider);
    _generation = 0;
    return const AiChatState();
  }

  void setPersona(AiPersona persona) {
    if (state.persona == persona) return;
    state = state.copyWith(persona: persona);
  }

  void setIncludeFinancialContext(bool value) {
    state = state.copyWith(includeFinancialContext: value);
  }

  void clearConversation() {
    _generation++;
    state = state.copyWith(messages: const [], isSending: false);
  }

  Future<void> sendMessage(
    String rawText, {
    required List<Wallet> wallets,
    required List<Transaction> monthTransactions,
    required List<Transaction> recentTransactions,
    required List<Budget> budgets,
    required List<Category> categories,
  }) async {
    final trimmed = rawText.trim();
    if (state.isSending || trimmed.isEmpty) return; // BR-11

    final generation = _generation;
    final activePersona = state.persona;
    final historyBefore = state.messages;
    final userMessage = AiChatMessage(
      id: _uuid.v4(),
      role: AiMessageRole.user,
      text: trimmed,
      timestamp: DateTime.now(),
      persona: activePersona,
    );

    state = state.copyWith(
      messages: [...historyBefore, userMessage],
      isSending: true,
    );

    try {
      final config = await ref.read(aiProviderConfigProvider.future);
      if (!ref.mounted || generation != _generation) return;

      final activeWallets = wallets.where((w) => w.isActive).toList();
      final contextText = state.includeFinancialContext
          ? FinancialContextBuilder.buildContext(
              wallets: wallets,
              monthTransactions: monthTransactions,
              recentTransactions: recentTransactions,
              budgets: budgets,
              categories: categories,
            )
          : '';

      final reply = await ref
          .read(aiChatServiceProvider)
          .sendMessage(
            config: config,
            persona: activePersona,
            message: trimmed,
            history: historyBefore,
            financialContext: contextText,
            categories: categories,
            activeWallets: activeWallets,
          );
      if (!ref.mounted || generation != _generation) return;

      final assistantMessage = AiChatMessage(
        id: _uuid.v4(),
        role: AiMessageRole.assistant,
        text: reply.reply,
        timestamp: DateTime.now(),
        suggestedItems: reply.suggestedItems,
        persona: activePersona,
      );

      state = state.copyWith(
        messages: [...state.messages, assistantMessage],
        isSending: false,
      );
    } catch (e) {
      if (!ref.mounted || generation != _generation) return;

      final cleanError = e.toString().replaceFirst('Exception: ', '').trim();
      final errorMessage = AiChatMessage(
        id: _uuid.v4(),
        role: AiMessageRole.assistant,
        text: cleanError.isEmpty
            ? 'Gagal menghubungi Asisten AI. Silakan coba lagi.'
            : cleanError,
        timestamp: DateTime.now(),
        persona: activePersona,
        isError: true,
      );

      state = state.copyWith(
        messages: [...state.messages, errorMessage],
        isSending: false,
      );
    }
  }
}

final aiChatProvider = NotifierProvider<AiChatNotifier, AiChatState>(
  AiChatNotifier.new,
);
