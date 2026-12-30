import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/data/services/ai_proxy_service.dart';
import 'package:duwitku/data/services/gemini_service.dart';
import 'package:duwitku/data/services/receipt_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final aiProxyServiceProvider = Provider<AiProxyService>((ref) {
  return AiProxyService(client: ref.watch(supabaseClientProvider));
});

final geminiServiceProvider = Provider<GeminiService>((ref) {
  return GeminiService(aiProxyService: ref.watch(aiProxyServiceProvider));
});

final receiptServiceProvider = Provider<ReceiptService>((ref) {
  return ReceiptService(
    client: ref.watch(supabaseClientProvider),
    aiProxyService: ref.watch(aiProxyServiceProvider),
  );
});
