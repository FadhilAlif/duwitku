import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/models/user_profile.dart';
import 'package:duwitku/repositories/profile_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(client: ref.watch(supabaseClientProvider));
});

final profileStreamProvider = StreamProvider.autoDispose<UserProfile>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) {
    return const Stream.empty();
  }

  final repository = ref.watch(profileRepositoryProvider);
  return repository.getProfileStream(userId);
});
