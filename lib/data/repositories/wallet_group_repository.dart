import 'package:duwitku/core/utils/supabase_realtime_stream.dart';
import 'package:duwitku/domain/models/wallet_group.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class WalletGroupRepository {
  WalletGroupRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Stream semua grup dompet milik user beserta wallet member IDs.
  /// Menggunakan single batch query `.inFilter` (bebas N+1) dan dua langganan Realtime.
  Stream<List<WalletGroup>> getGroupsStream() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    return createRealtimeQueryStream<List<WalletGroup>>(
      client: _client,
      channelName: 'wallet_groups_$userId',
      subscriptions: [
        RealtimeTableSubscription(
          table: 'wallet_groups',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
        ),
        const RealtimeTableSubscription(table: 'wallet_group_members'),
      ],
      fetcher: () => _fetchGroupsWithMembers(userId),
    );
  }

  Future<List<WalletGroup>> _fetchGroupsWithMembers(String userId) async {
    final groupsResponse = await _client
        .from('wallet_groups')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: true);

    final groupMaps = (groupsResponse as List)
        .map((e) => e as Map<String, dynamic>)
        .toList();

    if (groupMaps.isEmpty) return [];

    final groupIds = groupMaps.map((g) => g['id'] as String).toList();

    final membersResponse = await _client
        .from('wallet_group_members')
        .select('group_id, wallet_id')
        .inFilter('group_id', groupIds);

    final membersByGroup = <String, List<String>>{};
    for (final row in (membersResponse as List)) {
      final map = row as Map<String, dynamic>;
      final groupId = map['group_id'] as String;
      final walletId = map['wallet_id'] as String;
      membersByGroup.putIfAbsent(groupId, () => []).add(walletId);
    }

    return groupMaps.map((groupMap) {
      final groupId = groupMap['id'] as String;
      return WalletGroup.fromJson(
        groupMap,
        walletIds: membersByGroup[groupId] ?? const [],
      );
    }).toList();
  }

  /// Buat grup baru dengan daftar wallet.
  Future<void> addGroup({
    required String name,
    required List<String> walletIds,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    // 1. Insert grup
    final groupResponse = await _client
        .from('wallet_groups')
        .insert({'user_id': userId, 'name': name})
        .select('id')
        .single();

    final groupId = groupResponse['id'] as String;

    // 2. Insert members
    if (walletIds.isNotEmpty) {
      final members = walletIds
          .map((wId) => {'group_id': groupId, 'wallet_id': wId})
          .toList();
      await _client.from('wallet_group_members').insert(members);
    }
  }

  /// Update nama grup dan sync wallet members.
  Future<void> updateGroup({
    required String groupId,
    required String name,
    required List<String> walletIds,
  }) async {
    // 1. Update nama
    await _client
        .from('wallet_groups')
        .update({'name': name})
        .eq('id', groupId);

    // 2. Hapus semua member lama
    await _client.from('wallet_group_members').delete().eq('group_id', groupId);

    // 3. Insert member baru
    if (walletIds.isNotEmpty) {
      final members = walletIds
          .map((wId) => {'group_id': groupId, 'wallet_id': wId})
          .toList();
      await _client.from('wallet_group_members').insert(members);
    }
  }

  /// Hapus grup (members terhapus otomatis via CASCADE).
  Future<void> deleteGroup(String groupId) async {
    await _client.from('wallet_groups').delete().eq('id', groupId);
  }
}
