import 'dart:convert';
import 'dart:io';

import 'package:duwitku/domain/models/receipt_item.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/data/services/ai_proxy_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class ReceiptService {
  ReceiptService({SupabaseClient? client, AiProxyService? aiProxyService})
    : _supabase = client ?? Supabase.instance.client,
      _aiProxyService =
          aiProxyService ??
          AiProxyService(client: client ?? Supabase.instance.client);

  static const String receiptBucket = 'duwitku-receipt';

  final SupabaseClient _supabase;
  final AiProxyService _aiProxyService;
  final Uuid _uuid = const Uuid();

  /// Mengekstrak path objek Storage (mis. `<user_id>/<uuid>.jpg`) dari public URL.
  static String? extractStoragePath(
    String publicUrl, {
    String bucket = receiptBucket,
  }) {
    final marker = '/object/public/$bucket/';
    final idx = publicUrl.indexOf(marker);
    if (idx == -1) return null;
    final path = Uri.decodeComponent(
      publicUrl.substring(idx + marker.length).split('?').first,
    );
    return path.isEmpty ? null : path;
  }

  /// Menghapus foto struk yatim di Supabase Storage bila proses dibatalkan/gagal (BR-13).
  Future<void> deleteReceiptImageByUrl(String publicUrl) async {
    final path = extractStoragePath(publicUrl);
    if (path == null) return;
    try {
      await _supabase.storage.from(receiptBucket).remove([path]);
    } catch (e) {
      debugPrint('Warning: gagal menghapus foto struk yatim ($path): $e');
    }
  }

  // Compress image for storage (low quality)
  Future<File> _compressImage(File file) async {
    final dir = await getTemporaryDirectory();
    final targetPath = '${dir.path}/${_uuid.v4()}.jpg';

    final result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 30, // Low quality untuk storage
      minWidth: 800,
      minHeight: 800,
    );

    if (result == null) throw Exception('Failed to compress image');
    return File(result.path);
  }

  // Upload COMPRESSED image to Supabase Storage and return public URL
  Future<String> uploadReceiptImage(File file) async {
    File? compressedFile;
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not logged in');

      // Compress image before upload
      compressedFile = await _compressImage(file);

      final fileExt = compressedFile.path.split('.').last;
      final fileName = '${_uuid.v4()}.$fileExt';
      final filePath = '$userId/$fileName';

      await _supabase.storage
          .from(receiptBucket)
          .upload(
            filePath,
            compressedFile,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );

      return _supabase.storage.from(receiptBucket).getPublicUrl(filePath);
    } catch (e) {
      throw Exception('Failed to upload receipt: $e');
    } finally {
      if (compressedFile != null && await compressedFile.exists()) {
        try {
          await compressedFile.delete();
        } catch (e) {
          debugPrint('Warning: gagal menghapus file kompresi sementara: $e');
        }
      }
    }
  }

  // Analyze receipt using Supabase Edge Function (Gemini 2.5 Flash proxy)
  Future<List<ReceiptItem>> analyzeReceipt(
    File imageFile,
    List<Wallet> wallets,
  ) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);
      final mimeType = imageFile.path.toLowerCase().endsWith('.png')
          ? 'image/png'
          : 'image/jpeg';

      return await _aiProxyService.analyzeReceipt(
        imageBase64: base64Image,
        mimeType: mimeType,
      );
    } catch (e) {
      throw Exception('Gagal menganalisis struk: $e');
    }
  }
}
