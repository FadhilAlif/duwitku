import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Repository tunggal untuk autentikasi email/password & Google OAuth
/// agar seluruh layer UI terbebas dari akses langsung `Supabase.instance`.
class AuthRepository {
  AuthRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Session? get currentSession => _client.auth.currentSession;

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) {
    return _client.auth.signUp(email: email, password: password);
  }

  Future<AuthResponse> signInWithGoogle() async {
    final webClientId = dotenv.env['GOOGLE_CLIENT_ID'];
    if (webClientId == null || webClientId.isEmpty) {
      throw Exception('GOOGLE_CLIENT_ID tidak ditemukan di .env');
    }

    final googleSignIn = GoogleSignIn.instance;
    await googleSignIn.initialize(serverClientId: webClientId);

    final googleUser = await googleSignIn.authenticate();
    final idToken = googleUser.authentication.idToken;

    final authorization = await googleUser.authorizationClient
        .authorizationForScopes(<String>['email']);

    if (authorization == null) {
      throw Exception('Otorisasi tidak ditemukan');
    }

    if (idToken == null) {
      throw Exception('ID Token tidak ditemukan');
    }

    return _client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: authorization.accessToken,
    );
  }

  Future<void> resetPasswordForEmail(String email) {
    return _client.auth.resetPasswordForEmail(email.trim());
  }

  Future<void> signOut() {
    return _client.auth.signOut();
  }
}
