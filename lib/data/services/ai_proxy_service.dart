import 'dart:io';

import 'package:duwitku/domain/models/ai_chat_models.dart';
import 'package:duwitku/domain/models/receipt_item.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Proxy service untuk memanggil Supabase Edge Functions berbasis Gemini AI
/// sehingga GEMINI_API_KEY tidak pernah dibundel di client (BR-13).
class AiProxyService {
  AiProxyService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<ReceiptItem>> analyzeReceipt({
    required String imageBase64,
    String mimeType = 'image/jpeg',
  }) async {
    final data = await _invokeFunction(
      'analyze-receipt',
      body: {'image_base64': imageBase64, 'mime_type': mimeType},
    );
    return _parseItems(data['items']);
  }

  Future<List<ReceiptItem>> analyzeVoice({required String transcript}) async {
    final data = await _invokeFunction(
      'analyze-voice',
      body: {'transcript': transcript},
    );
    return _parseItems(data['items']);
  }

  Future<AiChatReply> sendChat({
    required String message,
    required List<Map<String, String>> history,
    required AiPersona persona,
    String? financialContext,
  }) async {
    final context = financialContext?.trim();
    final data = await _invokeFunction(
      'ai-chat',
      body: {
        'message': message,
        'history': history,
        'persona': persona.apiValue,
        if (context != null && context.isNotEmpty) 'financial_context': context,
      },
    );

    final rawReply = data['reply'];
    final reply = rawReply is String && rawReply.trim().isNotEmpty
        ? rawReply.trim()
        : 'Maaf, saya belum bisa memproses pesan tersebut.';
    return AiChatReply(
      reply: reply,
      suggestedItems: _parseItems(data['suggested_items']),
    );
  }

  Future<Map<String, dynamic>> _invokeFunction(
    String functionName, {
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await _client.functions.invoke(functionName, body: body);
      final raw = response.data;

      if (raw is Map<String, dynamic>) {
        if (raw['success'] == false) {
          final message = raw['message'] as String?;
          throw Exception(
            message != null && message.isNotEmpty
                ? message
                : 'Layanan AI gagal memproses permintaan.',
          );
        }
        return raw;
      }

      if (raw is Map) {
        final normalized = Map<String, dynamic>.from(raw);
        if (normalized['success'] == false) {
          final message = normalized['message'] as String?;
          throw Exception(
            message != null && message.isNotEmpty
                ? message
                : 'Layanan AI gagal memproses permintaan.',
          );
        }
        return normalized;
      }

      throw Exception('Format respons layanan AI tidak valid.');
    } on FunctionException catch (e) {
      throw Exception(mapFunctionExceptionMessage(e));
    } on SocketException {
      throw Exception(
        'Tidak dapat terhubung ke server Duwitku. Periksa koneksi internet Anda.',
      );
    } catch (e) {
      final rawError = e.toString();
      if (rawError.contains('ClientException') ||
          rawError.contains('Failed host lookup') ||
          rawError.contains('SocketException')) {
        throw Exception(
          'Tidak dapat terhubung ke server Duwitku. Periksa koneksi internet Anda.',
        );
      }
      rethrow;
    }
  }

  List<ReceiptItem> _parseItems(dynamic rawItems) {
    if (rawItems is! List) return [];
    return rawItems
        .whereType<Map>()
        .map((item) => ReceiptItem.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  /// Memetakan [FunctionException] Supabase menjadi pesan ramah pengguna.
  static String mapFunctionExceptionMessage(FunctionException e) {
    final details = e.details;
    final detailsCode = details is Map ? details['code']?.toString() : null;
    final detailsMessage = details is Map
        ? details['message']?.toString().trim()
        : null;

    if (e.status == 404 ||
        detailsCode == 'NOT_FOUND' ||
        (detailsMessage != null &&
            detailsMessage.toLowerCase().contains(
              'requested function was not found',
            ))) {
      return 'Edge Function AI belum di-deploy di server Supabase. Deploy fungsi di Supabase atau aktifkan mode BYOK di Pengaturan AI.';
    }

    if (detailsMessage != null && detailsMessage.isNotEmpty) {
      return detailsMessage;
    }

    if (e.status == 401) {
      return 'Sesi login tidak valid. Silakan login kembali.';
    }
    if (e.status == 413) {
      return 'Ukuran file terlalu besar untuk diproses AI.';
    }
    if (e.status == 429) {
      return 'Batas penggunaan AI sementara tercapai. Silakan coba lagi nanti.';
    }
    return 'Layanan AI gagal memproses permintaan (kode ${e.status}).';
  }
}
