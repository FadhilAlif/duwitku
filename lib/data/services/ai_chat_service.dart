import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:duwitku/data/services/ai_key_storage_service.dart';
import 'package:duwitku/data/services/ai_proxy_service.dart';
import 'package:duwitku/domain/models/ai_chat_models.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/receipt_item.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/wallet.dart';

/// Layanan terpadu Asisten Keuangan AI yang mengarahkan permintaan ke
/// Supabase Edge Function (`ai-chat`) atau BYOK langsung ke Gemini / Claude.
class AiChatService {
  AiChatService({
    required AiProxyService aiProxyService,
    required AiKeyStorage keyStorage,
    Dio? dio,
  }) : _aiProxyService = aiProxyService,
       _keyStorage = keyStorage,
       _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 30),
               receiveTimeout: const Duration(seconds: 90),
             ),
           );

  final AiProxyService _aiProxyService;
  final AiKeyStorage _keyStorage;
  final Dio _dio;

  Future<AiChatReply> sendMessage({
    required AiProviderConfig config,
    required AiPersona persona,
    required String message,
    required List<AiChatMessage> history,
    required String financialContext,
    required List<Category> categories,
    required List<Wallet> activeWallets,
  }) async {
    final trimmedHistory = history
        .where((m) => !m.isError)
        .toList()
        .reversed
        .take(10)
        .toList()
        .reversed
        .toList();

    return switch (config.provider) {
      AiProviderType.duwitkuServer => _aiProxyService.sendChat(
        message: message,
        history: trimmedHistory.map((m) => m.toHistoryMap()).toList(),
        persona: persona,
        financialContext: financialContext,
      ),
      AiProviderType.byokGemini => _sendGeminiByok(
        model: config.geminiModel,
        persona: persona,
        message: message,
        history: trimmedHistory,
        financialContext: financialContext,
        categories: categories,
        activeWallets: activeWallets,
      ),
      AiProviderType.byokClaude => _sendClaudeByok(
        model: config.claudeModel,
        persona: persona,
        message: message,
        history: trimmedHistory,
        financialContext: financialContext,
        categories: categories,
        activeWallets: activeWallets,
      ),
    };
  }

  Future<AiChatReply> _sendGeminiByok({
    required String model,
    required AiPersona persona,
    required String message,
    required List<AiChatMessage> history,
    required String financialContext,
    required List<Category> categories,
    required List<Wallet> activeWallets,
  }) async {
    final apiKey = await _keyStorage.readGeminiKey();
    final sanitizedKey = apiKey?.replaceAll(RegExp(r'\s+'), '') ?? '';
    if (sanitizedKey.isEmpty) {
      throw Exception(
        'API key Gemini belum diatur. Buka pengaturan AI untuk menambahkan key.',
      );
    }

    final systemPrompt = _buildSystemPrompt(
      persona: persona,
      financialContext: financialContext,
      categories: categories,
      activeWallets: activeWallets,
    );
    final historyJson = jsonEncode(
      history.map((m) => m.toHistoryMap()).toList(),
    );
    final effectiveModel = AiProviderConfig.normalizeGeminiModel(model);
    final endpoint =
        'https://generativelanguage.googleapis.com/v1beta/models/$effectiveModel:generateContent';

    final responseSchema = {
      'type': 'OBJECT',
      'properties': {
        'reply': {'type': 'STRING'},
        'suggested_items': {
          'type': 'ARRAY',
          'items': {
            'type': 'OBJECT',
            'properties': {
              'description': {'type': 'STRING'},
              'amount': {'type': 'NUMBER'},
              'type': {
                'type': 'STRING',
                'enum': ['expense', 'income'],
              },
              'category_id': {'type': 'INTEGER', 'nullable': true},
              'wallet_id': {'type': 'STRING', 'nullable': true},
            },
            'required': ['description', 'amount', 'type'],
          },
        },
      },
      'required': ['reply', 'suggested_items'],
    };

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        endpoint,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': sanitizedKey,
          },
        ),
        data: {
          'contents': [
            {
              'parts': [
                {
                  'text':
                      '$systemPrompt\n\nRiwayat percakapan singkat: $historyJson\n\nPesan pengguna terbaru: "$message"',
                },
              ],
            },
          ],
          'generationConfig': {
            'responseMimeType': 'application/json',
            'responseSchema': responseSchema,
            'thinkingConfig': {'thinkingLevel': 'LOW'},
          },
        },
      );

      final payload = response.data;
      final rawText = _extractGeminiText(payload);

      if (rawText == null || rawText.trim().isEmpty) {
        throw Exception(
          'Gemini tidak mengembalikan respons yang dapat dibaca.',
        );
      }

      return parseStructuredReply(
        rawText,
        validCategoryIds: categories.map((c) => c.id).toSet(),
        validWalletIds: activeWallets.map((w) => w.id).toSet(),
      );
    } on DioException catch (e) {
      throw Exception(_mapDioError(e, providerLabel: 'Gemini'));
    }
  }

  Future<AiChatReply> _sendClaudeByok({
    required String model,
    required AiPersona persona,
    required String message,
    required List<AiChatMessage> history,
    required String financialContext,
    required List<Category> categories,
    required List<Wallet> activeWallets,
  }) async {
    final apiKey = await _keyStorage.readClaudeKey();
    final sanitizedKey = apiKey?.replaceAll(RegExp(r'\s+'), '') ?? '';
    if (sanitizedKey.isEmpty) {
      throw Exception(
        'API key Claude belum diatur. Buka pengaturan AI untuk menambahkan key.',
      );
    }

    final effectiveModel = AiProviderConfig.normalizeClaudeModel(model);
    final systemPrompt =
        '${_buildSystemPrompt(persona: persona, financialContext: financialContext, categories: categories, activeWallets: activeWallets)}\n\nBalas HANYA dalam JSON valid tanpa teks tambahan dengan format:\n{"reply":"...","suggested_items":[{"description":"...","amount":0,"type":"expense","category_id":null,"wallet_id":null}]}';

    final messages = _buildClaudeMessages(history, message);

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'https://api.anthropic.com/v1/messages',
        options: Options(
          headers: {
            'x-api-key': sanitizedKey,
            'anthropic-version': '2023-06-01',
            'content-type': 'application/json',
          },
        ),
        data: {
          'model': effectiveModel,
          'max_tokens': 4096,
          'system': systemPrompt,
          'messages': messages,
        },
      );

      final content = response.data?['content'];
      String? rawText;
      if (content is List) {
        for (final block in content) {
          if (block is Map &&
              block['type'] == 'text' &&
              block['text'] is String) {
            rawText = block['text'] as String;
            break;
          }
        }
      }

      if (rawText == null || rawText.trim().isEmpty) {
        throw Exception(
          'Claude tidak mengembalikan respons yang dapat dibaca.',
        );
      }

      return parseStructuredReply(
        rawText,
        validCategoryIds: categories.map((c) => c.id).toSet(),
        validWalletIds: activeWallets.map((w) => w.id).toSet(),
      );
    } on DioException catch (e) {
      throw Exception(_mapDioError(e, providerLabel: 'Claude'));
    }
  }

  /// Menyusun array pesan alternating user/assistant yang valid untuk API Anthropic.
  List<Map<String, String>> _buildClaudeMessages(
    List<AiChatMessage> history,
    String latestMessage,
  ) {
    final normalized = <Map<String, String>>[];
    for (final item in history) {
      final role = item.role == AiMessageRole.user ? 'user' : 'assistant';
      final content = item.text.trim();
      if (content.isEmpty) continue;
      if (normalized.isEmpty && role != 'user') continue;
      if (normalized.isNotEmpty && normalized.last['role'] == role) {
        normalized[normalized.length - 1] = {
          'role': role,
          'content': '${normalized.last['content']}\n$content',
        };
      } else {
        normalized.add({'role': role, 'content': content});
      }
    }

    if (normalized.isNotEmpty && normalized.last['role'] == 'user') {
      normalized[normalized.length - 1] = {
        'role': 'user',
        'content': '${normalized.last['content']}\n$latestMessage',
      };
    } else {
      normalized.add({'role': 'user', 'content': latestMessage});
    }
    return normalized;
  }

  /// Mem-parsing respons JSON terstruktur AI beserta sanitasi `BR-02` & fallback teks.
  static AiChatReply parseStructuredReply(
    String rawText, {
    required Set<int> validCategoryIds,
    required Set<String> validWalletIds,
  }) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) {
      return const AiChatReply(
        reply: 'Maaf, AI tidak mengembalikan jawaban.',
        suggestedItems: [],
      );
    }

    final cleaned = _stripMarkdownFences(trimmed);
    try {
      final decoded = jsonDecode(cleaned);
      if (decoded is Map) {
        final rawReply = decoded['reply'];
        final reply = rawReply is String && rawReply.trim().isNotEmpty
            ? rawReply.trim()
            : trimmed;
        final rawItems = decoded['suggested_items'];
        final items = _normalizeSuggestedItems(
          rawItems,
          validCategoryIds: validCategoryIds,
          validWalletIds: validWalletIds,
        );
        return AiChatReply(reply: reply, suggestedItems: items);
      }
    } catch (_) {
      // Fallback aman ke teks polos apabila provider mengembalikan non-JSON.
    }

    return AiChatReply(reply: trimmed, suggestedItems: const []);
  }

  static String _stripMarkdownFences(String text) {
    final fenceMatch = RegExp(
      r'^```(?:json)?\s*([\s\S]*?)\s*```$',
      caseSensitive: false,
    ).firstMatch(text);
    if (fenceMatch != null) {
      return fenceMatch.group(1)?.trim() ?? text;
    }
    return text;
  }

  static List<ReceiptItem> _normalizeSuggestedItems(
    dynamic rawItems, {
    required Set<int> validCategoryIds,
    required Set<String> validWalletIds,
  }) {
    if (rawItems is! List) return const [];
    final items = <ReceiptItem>[];

    for (final raw in rawItems) {
      if (raw is! Map) continue;
      final description = (raw['description']?.toString() ?? '').trim();
      final amountNum = raw['amount'] is num
          ? raw['amount'] as num
          : num.tryParse(raw['amount']?.toString() ?? '');
      if (description.isEmpty || amountNum == null || amountNum <= 0) continue;

      final type = raw['type']?.toString() == 'income'
          ? TransactionType.income
          : TransactionType.expense;

      final rawCatId = raw['category_id'] is int
          ? raw['category_id'] as int
          : int.tryParse(raw['category_id']?.toString() ?? '');
      final categoryId = rawCatId != null && validCategoryIds.contains(rawCatId)
          ? rawCatId
          : null;

      final rawWalletId = raw['wallet_id']?.toString().trim();
      final walletId =
          rawWalletId != null &&
              rawWalletId.isNotEmpty &&
              validWalletIds.contains(rawWalletId)
          ? rawWalletId
          : null;

      items.add(
        ReceiptItem(
          description: description,
          amount: amountNum.toDouble(),
          type: type,
          categoryId: categoryId,
          walletId: walletId,
        ),
      );
    }

    return items;
  }

  static String _buildSystemPrompt({
    required AiPersona persona,
    required String financialContext,
    required List<Category> categories,
    required List<Wallet> activeWallets,
  }) {
    final instruction = switch (persona) {
      AiPersona.assistant =>
        'Kamu adalah asisten keuangan pribadi bernama Duwitku AI. Jawablah secara singkat, ramah, dan membantu dalam Bahasa Indonesia berdasarkan ringkasan data keuangan pengguna (bila tersedia).',
      AiPersona.audit =>
        'Kamu adalah auditor keuangan pribadi profesional berbahasa Indonesia. Berikan audit yang tajam berbasis angka nyata dari ringkasan keuangan pengguna: sorot arus kas bersih, rasio tabungan, pos pengeluaran terbesar, status anggaran (aman/waspada/melebihi batas), lalu berikan 3 langkah penghematan konkret yang realistis.',
      AiPersona.roast =>
        'Kamu adalah komentator keuangan jenaka bernama Duwitku AI yang melakukan "roasting" kebiasaan pengeluaran pengguna secara pedas namun tetap sopan, suportif, dan bebas kata kasar/SARA. Rujuk langsung angka atau pos pengeluaran nyata dari ringkasan keuangan pengguna, lalu tutup dengan 1 saran praktis agar dompetnya lebih sehat.',
    };

    final contextSection = financialContext.trim().isNotEmpty
        ? '\nRingkasan data keuangan pengguna:\n${financialContext.trim()}\n'
        : '';

    final categoriesJson = jsonEncode(
      categories
          .map((c) => {'id': c.id, 'name': c.name, 'type': c.type.name})
          .toList(),
    );
    final walletsJson = jsonEncode(
      activeWallets
          .map((w) => {'id': w.id, 'name': w.name, 'type': w.type.name})
          .toList(),
    );

    return '''$instruction
Jika pesan pengguna menyebut transaksi pemasukan atau pengeluaran baru yang ingin dicatat, isi "suggested_items". Jika hanya bertanya/minta audit/roast/diskusi, isi "suggested_items" dengan [].
$contextSection
Daftar kategori tersedia: $categoriesJson
Daftar dompet aktif tersedia: $walletsJson''';
  }

  static String? _extractGeminiText(Map<String, dynamic>? payload) {
    final candidates = payload?['candidates'];
    if (candidates is! List || candidates.isEmpty) return null;
    final firstCandidate = candidates.first;
    if (firstCandidate is! Map) return null;
    final content = firstCandidate['content'];
    if (content is! Map) return null;
    final parts = content['parts'];
    if (parts is! List || parts.isEmpty) return null;

    final nonThoughtTexts = <String>[];
    String? fallbackText;
    for (final part in parts) {
      if (part is! Map) continue;
      final text = part['text'];
      if (text is! String || text.trim().isEmpty) continue;
      fallbackText ??= text;
      if (part['thought'] != true) {
        nonThoughtTexts.add(text);
      }
    }

    if (nonThoughtTexts.isNotEmpty) {
      return nonThoughtTexts.join('\n');
    }
    return fallbackText;
  }

  static String? _extractApiErrorMessage(dynamic data) {
    if (data is Map) {
      final error = data['error'];
      if (error is Map) {
        final message = error['message'];
        if (message is String && message.trim().isNotEmpty) {
          final clean = message.trim().replaceAll(RegExp(r'\s+'), ' ');
          return clean.length > 160 ? '${clean.substring(0, 157)}...' : clean;
        }
      }
    }
    return null;
  }

  static String? _sanitizeNetworkReason(DioException e) {
    final raw = '${e.error ?? ''} ${e.message ?? ''}'.toLowerCase();
    if (raw.contains('failed host lookup') ||
        raw.contains('no address associated')) {
      return 'DNS gagal';
    }
    if (raw.contains('handshakeexception') ||
        raw.contains('tlsexception') ||
        raw.contains('certificate')) {
      return 'TLS/SSL gagal';
    }
    if (raw.contains('connection refused')) {
      return 'Koneksi ditolak';
    }
    if (raw.contains('connection reset') || raw.contains('connection closed')) {
      return 'Koneksi diputus';
    }
    if (e.error is FormatException || raw.contains('formatexception')) {
      return 'Format header tidak valid';
    }
    return null;
  }

  static String _mapDioError(DioException e, {required String providerLabel}) {
    final status = e.response?.statusCode;
    final detail = _extractApiErrorMessage(e.response?.data);
    if (status == 401 || status == 403) {
      return 'API key $providerLabel tidak valid atau tidak memiliki izin.';
    }
    if (status == 404) {
      return 'Model $providerLabel tidak ditemukan (404). Pilih model lain di Pengaturan AI.${detail != null ? ' ($detail)' : ''}';
    }
    if (status == 400) {
      return 'Permintaan ke $providerLabel ditolak (400).${detail != null ? ' $detail' : ''}';
    }
    if (status == 429) {
      return 'Batas kuota atau rate limit $providerLabel tercapai. Coba lagi nanti.';
    }
    if (status == 503) {
      return 'Server $providerLabel sedang sibuk (503). Silakan coba lagi sebentar lagi.';
    }
    if (e.type == DioExceptionType.receiveTimeout) {
      return 'Waktu tunggu respons $providerLabel habis (timeout). Coba lagi atau pilih model gemini-3.5-flash-lite yang lebih cepat.';
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return 'Koneksi ke $providerLabel melebihi batas waktu (timeout). Periksa jaringan atau DNS perangkat Anda.';
    }
    if (e.type == DioExceptionType.badCertificate) {
      return 'Sertifikat keamanan (SSL/TLS) ke $providerLabel ditolak. Periksa tanggal/jam atau proxy perangkat Anda.';
    }
    final isSocketError =
        e.error is SocketException ||
        (e.message?.contains('Failed host lookup') ?? false) ||
        (e.error?.toString().contains('Failed host lookup') ?? false);
    if (e.type == DioExceptionType.connectionError ||
        (e.type == DioExceptionType.unknown && isSocketError)) {
      final reason = _sanitizeNetworkReason(e);
      return 'Tidak dapat terhubung ke $providerLabel${reason != null ? ' ($reason)' : ''}. Periksa koneksi internet/DNS perangkat Anda.';
    }
    return 'Gagal memproses respons dari $providerLabel (kode ${status ?? 'jaringan'}).${detail != null ? ' $detail' : ''}';
  }
}
