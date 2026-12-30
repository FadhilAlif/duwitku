import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/domain/models/wallet_group.dart';
import 'package:duwitku/data/repositories/wallet_group_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final walletGroupRepositoryProvider = Provider<WalletGroupRepository>((ref) {
  return WalletGroupRepository(client: ref.watch(supabaseClientProvider));
});

final walletGroupsStreamProvider =
    StreamProvider.autoDispose<List<WalletGroup>>((ref) {
      final userId = ref.watch(currentUserIdProvider);
      if (userId == null) return Stream.value(const <WalletGroup>[]);

      final repository = ref.watch(walletGroupRepositoryProvider);
      return repository.getGroupsStream();
    });
