import 'package:duwitku/domain/models/receipt_item.dart';

/// Persona respons Asisten Keuangan AI.
enum AiPersona {
  assistant,
  audit,
  roast;

  String get apiValue => name;

  String get label => switch (this) {
    AiPersona.assistant => 'Asisten',
    AiPersona.audit => 'Audit',
    AiPersona.roast => 'Roasting',
  };

  String get subtitle => switch (this) {
    AiPersona.assistant => 'Tanya keuangan & catat transaksi lewat chat santai',
    AiPersona.audit => 'Analisis arus kas, rasio tabungan & bocor halus',
    AiPersona.roast => 'Sindiran pedas tapi suportif biar dompet tetap waras',
  };

  List<String> get starterPrompts => switch (this) {
    AiPersona.assistant => const [
      'Catat beli kopi 25rb dan makan siang 40rb hari ini',
      'Berapa sisa arus kas saya bulan ini?',
      'Kategori mana yang paling boros bulan ini?',
    ],
    AiPersona.audit => const [
      'Audit kondisi keuangan saya bulan ini secara lengkap',
      'Cek anggaran mana yang hampir atau sudah jebol',
      'Beri 3 strategi hemat paling berdampak bulan ini',
    ],
    AiPersona.roast => const [
      'Roasting kebiasaan belanja saya bulan ini dong',
      'Sindir pengeluaran terbesar saya tanpa ampun',
      'Apakah kondisi dompet saya masih bisa diselamatkan?',
    ],
  };
}

/// Sumber layanan AI yang dipilih pengguna.
enum AiProviderType {
  duwitkuServer,
  byokGemini,
  byokClaude;

  String get storageValue => switch (this) {
    AiProviderType.duwitkuServer => 'server',
    AiProviderType.byokGemini => 'gemini',
    AiProviderType.byokClaude => 'claude',
  };

  String get displayName => switch (this) {
    AiProviderType.duwitkuServer => 'Duwitku Cloud (Gemini)',
    AiProviderType.byokGemini => 'Gemini (BYOK)',
    AiProviderType.byokClaude => 'Claude (BYOK)',
  };

  String get shortBadge => switch (this) {
    AiProviderType.duwitkuServer => 'Server',
    AiProviderType.byokGemini => 'Gemini BYOK',
    AiProviderType.byokClaude => 'Claude BYOK',
  };

  static AiProviderType fromStorage(String? value) => switch (value) {
    'gemini' => AiProviderType.byokGemini,
    'claude' => AiProviderType.byokClaude,
    _ => AiProviderType.duwitkuServer,
  };
}

/// Konfigurasi aktif provider AI (non-secret; API key disimpan terenkripsi).
class AiProviderConfig {
  const AiProviderConfig({
    this.provider = AiProviderType.duwitkuServer,
    this.geminiModel = defaultGeminiModel,
    this.claudeModel = defaultClaudeModel,
    this.hasGeminiKey = false,
    this.hasClaudeKey = false,
  });

  static const String defaultGeminiModel = 'gemini-3.5-flash-lite';
  static const String defaultClaudeModel = 'claude-sonnet-5-6';

  static const List<String> availableGeminiModels = [
    'gemini-3.5-flash-lite',
    'gemini-helium',
    'gemini-3.8-flash',
  ];

  static const List<String> availableClaudeModels = [
    'claude-sonnet-5-6',
    'claude-haiku-5-5',
  ];

  /// Memigrasikan ID model Gemini lama/deprecated ke pengganti aktif.
  static String normalizeGeminiModel(String? raw) {
    final trimmed = raw?.trim() ?? '';
    return switch (trimmed) {
      '' ||
      'gemini-2.5-flash' ||
      'gemini-2.5-flash-lite' ||
      'gemini-2.0-flash' ||
      'gemini-2.0-flash-lite' => defaultGeminiModel,
      'gemini-2.5-pro' => 'gemini-3.8-flash',
      _ => trimmed,
    };
  }

  /// Memigrasikan ID model Claude lama/deprecated ke pengganti aktif.
  static String normalizeClaudeModel(String? raw) {
    final trimmed = raw?.trim() ?? '';
    return switch (trimmed) {
      '' || 'claude-sonnet-4-5' => defaultClaudeModel,
      'claude-haiku-4-5' => 'claude-haiku-5-5',
      _ => trimmed,
    };
  }

  final AiProviderType provider;
  final String geminiModel;
  final String claudeModel;
  final bool hasGeminiKey;
  final bool hasClaudeKey;

  bool get isReady => switch (provider) {
    AiProviderType.duwitkuServer => true,
    AiProviderType.byokGemini => hasGeminiKey,
    AiProviderType.byokClaude => hasClaudeKey,
  };

  String get activeModelName => switch (provider) {
    AiProviderType.duwitkuServer => 'Gemini 3.5 Flash-Lite',
    AiProviderType.byokGemini => geminiModel,
    AiProviderType.byokClaude => claudeModel,
  };

  AiProviderConfig copyWith({
    AiProviderType? provider,
    String? geminiModel,
    String? claudeModel,
    bool? hasGeminiKey,
    bool? hasClaudeKey,
  }) {
    return AiProviderConfig(
      provider: provider ?? this.provider,
      geminiModel: geminiModel ?? this.geminiModel,
      claudeModel: claudeModel ?? this.claudeModel,
      hasGeminiKey: hasGeminiKey ?? this.hasGeminiKey,
      hasClaudeKey: hasClaudeKey ?? this.hasClaudeKey,
    );
  }
}

/// Peran pengirim pesan pada percakapan AI.
enum AiMessageRole { user, assistant }

/// Pesan immutable dalam riwayat obrolan Asisten Keuangan AI.
class AiChatMessage {
  const AiChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.timestamp,
    this.suggestedItems = const [],
    this.persona = AiPersona.assistant,
    this.isError = false,
  });

  final String id;
  final AiMessageRole role;
  final String text;
  final DateTime timestamp;
  final List<ReceiptItem> suggestedItems;
  final AiPersona persona;
  final bool isError;

  Map<String, String> toHistoryMap() => {'role': role.name, 'text': text};
}

/// Hasil balasan terstruktur dari layanan AI (Server maupun BYOK).
class AiChatReply {
  const AiChatReply({required this.reply, this.suggestedItems = const []});

  final String reply;
  final List<ReceiptItem> suggestedItems;
}
