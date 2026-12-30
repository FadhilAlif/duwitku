import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/receipt_item.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/data/services/ai_proxy_service.dart';

class GeminiService {
  GeminiService({AiProxyService? aiProxyService})
    : _aiProxyService = aiProxyService ?? AiProxyService();

  final AiProxyService _aiProxyService;

  Future<List<ReceiptItem>> analyzeTransactionFromText({
    required String text,
    required List<Category> categories,
    required List<Wallet> wallets,
  }) async {
    try {
      return await _aiProxyService.analyzeVoice(transcript: text);
    } catch (e) {
      throw Exception('Gagal menganalisis input suara: $e');
    }
  }
}
