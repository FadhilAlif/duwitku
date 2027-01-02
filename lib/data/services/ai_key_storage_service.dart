import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Kontrak penyimpanan aman API key BYOK milik pengguna di perangkat.
abstract class AiKeyStorage {
  Future<String?> readGeminiKey();
  Future<void> writeGeminiKey(String value);
  Future<void> deleteGeminiKey();

  Future<String?> readClaudeKey();
  Future<void> writeClaudeKey(String value);
  Future<void> deleteClaudeKey();
}

/// Implementasi produksi menggunakan [FlutterSecureStorage] (Keystore/Keychain).
class SecureAiKeyStorage implements AiKeyStorage {
  SecureAiKeyStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String geminiKeyName = 'duwitku.byok.gemini_api_key';
  static const String claudeKeyName = 'duwitku.byok.claude_api_key';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readGeminiKey() => _readTrimmed(geminiKeyName);

  @override
  Future<void> writeGeminiKey(String value) =>
      _writeOrDelete(geminiKeyName, value);

  @override
  Future<void> deleteGeminiKey() => _storage.delete(key: geminiKeyName);

  @override
  Future<String?> readClaudeKey() => _readTrimmed(claudeKeyName);

  @override
  Future<void> writeClaudeKey(String value) =>
      _writeOrDelete(claudeKeyName, value);

  @override
  Future<void> deleteClaudeKey() => _storage.delete(key: claudeKeyName);

  Future<String?> _readTrimmed(String key) async {
    final raw = await _storage.read(key: key);
    if (raw == null) return null;
    final sanitized = raw.replaceAll(RegExp(r'\s+'), '');
    return sanitized.isEmpty ? null : sanitized;
  }

  Future<void> _writeOrDelete(String key, String value) async {
    final sanitized = value.replaceAll(RegExp(r'\s+'), '');
    if (sanitized.isEmpty) {
      await _storage.delete(key: key);
      return;
    }
    await _storage.write(key: key, value: sanitized);
  }
}

/// Implementasi in-memory khusus unit/widget test.
class InMemoryAiKeyStorage implements AiKeyStorage {
  InMemoryAiKeyStorage({String? geminiKey, String? claudeKey})
    : _geminiKey = _normalize(geminiKey),
      _claudeKey = _normalize(claudeKey);

  String? _geminiKey;
  String? _claudeKey;

  static String? _normalize(String? value) {
    final sanitized = value?.replaceAll(RegExp(r'\s+'), '');
    return (sanitized == null || sanitized.isEmpty) ? null : sanitized;
  }

  @override
  Future<String?> readGeminiKey() async => _geminiKey;

  @override
  Future<void> writeGeminiKey(String value) async {
    _geminiKey = _normalize(value);
  }

  @override
  Future<void> deleteGeminiKey() async {
    _geminiKey = null;
  }

  @override
  Future<String?> readClaudeKey() async => _claudeKey;

  @override
  Future<void> writeClaudeKey(String value) async {
    _claudeKey = _normalize(value);
  }

  @override
  Future<void> deleteClaudeKey() async {
    _claudeKey = null;
  }
}
