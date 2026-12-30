import 'package:duwitku/data/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Single source of truth untuk SupabaseClient agar mudah di-override di test.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(client: ref.watch(supabaseClientProvider));
});

/// Stream event perubahan sesi auth. Seluruh data provider bergantung pada
/// [currentUserIdProvider] sehingga logout / ganti akun otomatis mereset cache (BR-16).
final authStateProvider = StreamProvider<AuthState>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.onAuthStateChange;
});

final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  final client = ref.watch(supabaseClientProvider);
  return authState.when(
    data: (state) => state.session?.user,
    loading: () => client.auth.currentUser,
    error: (_, __) => client.auth.currentUser,
  );
});

final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(currentUserProvider)?.id;
});
