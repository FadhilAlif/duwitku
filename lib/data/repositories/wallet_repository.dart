import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/domain/models/wallet_transfer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class WalletRepository {
  final SupabaseClient _client;

  WalletRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Stream<List<Wallet>> getWalletsStream() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    return _client
        .from('wallets')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: true)
        .map((maps) => maps.map((map) => Wallet.fromJson(map)).toList());
  }

  Stream<List<WalletTransfer>> getTransfersStream() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    return _client
        .from('wallet_transfers')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map(
          (maps) => maps.map((map) => WalletTransfer.fromJson(map)).toList(),
        );
  }

  Future<void> addWallet(Wallet wallet) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    final data = wallet.toJson();
    // Remove id if it's empty or generated client-side but we want DB to generate it
    // But since we pass full object, we just ensure user_id is correct
    data['user_id'] = userId;
    // If id is empty string or we want DB to gen it, we shouldn't send it usually unless we gen UUIDs client side.
    // Based on schema: id UUID NOT NULL DEFAULT gen_random_uuid()
    // So we don't send ID for insert usually.

    await _client.from('wallets').insert(data);
  }

  Future<void> updateWallet(Wallet wallet) async {
    final data = wallet.toJson();
    // Don't update user_id typically
    data.remove('user_id');
    data.remove('created_at');

    await _client.from('wallets').update(data).eq('id', wallet.id);
  }

  Future<void> deleteWallet(String id) async {
    await _client.from('wallets').delete().eq('id', id);
  }

  /// Transfer dana dari satu dompet ke dompet lainnya secara atomik via RPC.
  ///
  /// [fromWalletId] - ID dompet sumber (pengirim).
  /// [toWalletId] - ID dompet tujuan (penerima).
  /// [amount] - Jumlah dana yang ditransfer (harus > 0).
  /// [note] - Catatan transfer opsional.
  ///
  /// Throws [Exception] jika validasi gagal atau saldo tidak cukup.
  Future<WalletTransfer> transferFunds({
    required String fromWalletId,
    required String toWalletId,
    required double amount,
    String? note,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    if (amount <= 0) {
      throw Exception('Jumlah transfer harus lebih dari 0');
    }

    if (fromWalletId == toWalletId) {
      throw Exception('Dompet asal dan tujuan tidak boleh sama');
    }

    final trimmedNote = note?.trim();
    final response = await _client.rpc(
      'transfer_funds_atomic',
      params: {
        'p_from_wallet_id': fromWalletId,
        'p_to_wallet_id': toWalletId,
        'p_amount': amount,
        'p_note': (trimmedNote == null || trimmedNote.isEmpty)
            ? null
            : trimmedNote,
      },
    );

    return WalletTransfer.fromJson(Map<String, dynamic>.from(response as Map));
  }
}
