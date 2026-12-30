import 'dart:convert';
import 'dart:io';

import 'package:duwitku/models/receipt_item.dart';
import 'package:duwitku/models/wallet.dart';
import 'package:duwitku/services/ai_proxy_service.dart';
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

  final SupabaseClient _supabase;
  final AiProxyService _aiProxyService;
  final Uuid _uuid = const Uuid();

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
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not logged in');

      // Compress image before upload
      final compressedFile = await _compressImage(file);

      final fileExt = compressedFile.path.split('.').last;
      final fileName = '${_uuid.v4()}.$fileExt';
      final filePath = '$userId/$fileName';

      await _supabase.storage
          .from('duwitku-receipt')
          .upload(
            filePath,
            compressedFile,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );

      final publicUrl = _supabase.storage
          .from('duwitku-receipt')
          .getPublicUrl(filePath);

      // Clean up temporary compressed file
      await compressedFile.delete();

      return publicUrl;
    } catch (e) {
      throw Exception('Failed to upload receipt: $e');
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
