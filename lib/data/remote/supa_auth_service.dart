// lib/data/remote/supa_auth_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';

class SupaAuthService {
  final SupabaseClient _client = Supabase.instance.client;

  Stream<User?> get authStateChanges => _client.auth.onAuthStateChange.map((event) => event.session?.user);

  Future<User> signUpEmail({
    required String email,
    required String password,
    String? displayName,
    // ✅ TILLAGD: Vi skickar med djuplänken för e-postbekräftelse
    String? emailRedirectTo,
  }) async {
    final res = await _client.auth.signUp(
      email: email,
      password: password,
      emailRedirectTo: emailRedirectTo, // ✅ TILLAGD
      data: {
        if (displayName != null) 'name': displayName,
      },
    );
    if (res.user == null) {
      throw 'Kunde inte skapa användare. Vänligen försök igen.';
    }
    return res.user!;
  }

  Future<void> signInEmail({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> sendPasswordResetEmail(String email, {String? redirectTo}) async {
    await _client.auth.resetPasswordForEmail(email, redirectTo: redirectTo);
  }

  User? get currentUser => _client.auth.currentUser;

  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}