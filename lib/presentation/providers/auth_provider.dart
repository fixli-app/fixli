// lib/presentation/providers/auth_provider.dart

import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:fixli_app/data/models/user_model.dart';
import 'package:fixli_app/data/repositories/auth_repository.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fixli_app/services/push_notification_service.dart';

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;
  final bool isGuest;

  AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isGuest = false,
  });

  bool get isAuthenticated => user != null;
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository = locator<AuthRepository>();
  final PushNotificationService _pushNotificationService = locator<PushNotificationService>();
  late final StreamSubscription<User?> _authStateSubscription;

  AuthNotifier() : super(AuthState(isLoading: true)) {
    _onAuthStateChange(_authRepository.currentUser);
    _authStateSubscription = _authRepository.authStateChanges.listen(_onAuthStateChange);
  }

  Future<void> _onAuthStateChange(User? user) async {
    if (user == null) {
      if (state.isGuest) {
        state = AuthState(isLoading: false, isGuest: true, user: null);
      } else {
        state = AuthState(isLoading: false);
      }
      return;
    }

    if (state.isAuthenticated && state.user!.id == user.id) {
      return;
    }

    try {
      state = AuthState(isLoading: true);
      final userModel = await _authRepository.finishRegistration(userId: user.id, email: user.email!);
      state = AuthState(user: userModel, isLoading: false, isGuest: false);
      await _pushNotificationService.initialize();
    } catch (e, st) {
      debugPrint('Fel vid synkning av profil: $e\n$st');
      state = AuthState(error: 'Kunde inte synkronisera din profil.', isLoading: false);
      await logout();
    }
  }

  void enterGuestMode() {
    state = AuthState(isLoading: false, isGuest: true, user: null);
  }

  Future<void> login(String emailOrName, String password) async {
    state = AuthState(isLoading: true, error: null);
    try {
      await _authRepository.login(email: emailOrName, password: password);
    } catch (e) {
      String errorMessage;

      // 1. Om det är vårt Bann-fel, behåll originaltexten
      if (e is BannedException) {
        errorMessage = e.toString();
      }
      // 2. Om e-post ej bekräftad
      else if (e is AuthException && e.message.contains('Email not confirmed')) {
        errorMessage = 'Du måste bekräfta din e-postadress. Kolla din inkorg eller skräppost.';
      }
      // 3. Alla andra fel (t.ex. fel lösenord)
      else {
        errorMessage = 'Felaktig e-post eller lösenord.';
      }

      // Uppdatera state
      state = AuthState(error: errorMessage, isLoading: false);

      // ✅ VIKTIGT: Kasta den SNYGGA texten vidare, inte det fula felet
      throw errorMessage;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String? location,
    String? phone,
    String? bio,
    File? imageFile,
  }) async {
    state = AuthState(isLoading: true, error: null);
    try {
      await _authRepository.register(
        name: name,
        email: email,
        password: password,
        location: location,
        phone: phone,
        bio: bio,
        imageFile: imageFile,
      );
      state = AuthState(isLoading: false);
      return true;
    } on AuthException catch (e) {
      state = AuthState(error: e.message, isLoading: false);
      return false;
    } catch (e) {
      state = AuthState(error: 'Ett oväntat fel uppstod: $e', isLoading: false);
      return false;
    }
  }

  void updateUserState(UserModel updatedUser) {
    if (state.isAuthenticated) {
      state = AuthState(user: updatedUser);
    }
  }

  Future<void> logout() async {
    if (state.isGuest) {
      state = AuthState(isLoading: false, isGuest: false, user: null);
    } else {
      await _authRepository.logout();
    }
  }

  @override
  void dispose() {
    _authStateSubscription.cancel();
    super.dispose();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});