import 'package:collection/collection.dart';
import 'package:duwitku/domain/models/user_profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRepository {
  ProfileRepository({SupabaseClient? client})
    : _supabase = client ?? Supabase.instance.client;

  final SupabaseClient _supabase;

  Future<UserProfile> getProfile(String userId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (response == null) {
        throw Exception('Profil tidak ditemukan');
      }
      return UserProfile.fromJson(response);
    } catch (e) {
      throw Exception('Gagal mengambil profil: $e');
    }
  }

  Future<String?> getPhoneNumber(String userId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select('phone_number')
          .eq('id', userId)
          .maybeSingle();
      return response?['phone_number'] as String?;
    } catch (e) {
      throw Exception('Gagal memeriksa nomor telepon: $e');
    }
  }

  /// Menggunakan `.upsert()` agar aman meski row profile belum dibuat trigger (BR-10).
  Future<void> upsertPhoneNumber({
    required String userId,
    required String phoneNumber,
    String? email,
    String? displayName,
  }) async {
    try {
      await _supabase.from('profiles').upsert({
        'id': userId,
        'phone_number': phoneNumber,
        if (email != null) 'email': email,
        if (displayName != null) 'display_name': displayName,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Gagal menyimpan nomor WhatsApp: $e');
    }
  }

  Future<void> updateProfile(UserProfile profile) async {
    try {
      final updateData = {
        'display_name': profile.displayName,
        'phone_number': profile.phoneNumber,
        'default_wallet_id': profile.defaultWalletId,
        'updated_at': DateTime.now().toIso8601String(),
      };

      await _supabase.from('profiles').update(updateData).eq('id', profile.id);
    } catch (e) {
      throw Exception('Gagal memperbarui profil: $e');
    }
  }

  Stream<UserProfile> getProfileStream(String userId) {
    return _supabase
        .from('profiles')
        .stream(primaryKey: ['id'])
        .eq('id', userId)
        .map((data) => data.firstOrNull)
        .where((row) => row != null)
        .map((row) => UserProfile.fromJson(row!));
  }
}
