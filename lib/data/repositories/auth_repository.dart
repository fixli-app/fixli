// lib/data/repositories/auth_repository.dart

import 'dart:io';
import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:fixli_app/data/datasources/app_database.dart' as db;
import 'package:fixli_app/data/models/user_model.dart';
import 'package:fixli_app/data/remote/supa_auth_service.dart';
import 'package:fixli_app/data/remote/supa_storage_service.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

// ✅ Eget undantag
class BannedException implements Exception {
  final String message;
  BannedException(this.message);
  @override
  String toString() => message;
}

class AuthRepository {
  final db.AppDatabase _localDb;
  final SupaAuthService _supaAuth;
  final SupaStorageService _supaStorage;
  final SupabaseClient _supabaseClient;

  // En "brevlåda" för att spara bann-meddelandet
  static String? pendingBanMessage;

  RealtimeChannel? _banListener;

  AuthRepository(this._localDb, this._supaAuth, this._supaStorage, this._supabaseClient);

  Stream<User?> get authStateChanges => _supaAuth.authStateChanges;
  User? get currentUser => _supaAuth.currentUser;

  static const String _tempProfileDataFile = 'temp_profile.json';

  Future<UserModel> login({required String email, required String password}) async {
    pendingBanMessage = null;

    // 1. Logga in
    await _supaAuth.signInEmail(email: email, password: password);

    if (currentUser != null) {
      // ✅ 2. KONTROLLERA BANN DIREKT
      try {
        await _checkIfBanned(currentUser!.id);
      } catch (e) {
        if (e is BannedException) {
          pendingBanMessage = e.message;
        }
        await _supaAuth.signOut();
        rethrow;
      }

      return await finishRegistration(userId: currentUser!.id, email: currentUser!.email!);
    } else {
      throw 'Inloggningen misslyckades, ingen användare returnerades.';
    }
  }

  Future<void> _checkIfBanned(String userId) async {
    try {
      final profileData = await _supabaseClient
          .from('profiles')
          .select('banned_until')
          .eq('id', userId)
          .maybeSingle();

      if (profileData != null && profileData['banned_until'] != null) {
        final bannedUntil = DateTime.parse(profileData['banned_until']);

        if (bannedUntil.isAfter(DateTime.now())) {
          final dateStr = DateFormat('yyyy-MM-dd').format(bannedUntil);
          throw BannedException(
              'Ditt konto är avstängt till $dateStr.\n\nVid frågor kontakta:\nFixli-konto@outlook.com'
          );
        }
      }
    } catch (e) {
      if (e is BannedException) rethrow;
      debugPrint('Fel vid kontroll av ban-status: $e');
    }
  }

  void _monitorBanStatus(String userId) {
    if (_banListener != null) {
      _supabaseClient.removeChannel(_banListener!);
    }

    _banListener = _supabaseClient
        .channel('public:profiles:id=eq.$userId')
        .onPostgresChanges(
      event: PostgresChangeEvent.update,
      schema: 'public',
      table: 'profiles',
      filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'id', value: userId),
      callback: (payload) async {
        final newRecord = payload.newRecord;
        if (newRecord['banned_until'] != null) {
          final bannedUntil = DateTime.parse(newRecord['banned_until']);
          if (bannedUntil.isAfter(DateTime.now())) {
            debugPrint("🚨 ANVÄNDAREN BLEV BANNAD I REALTID! LOGGAR UT...");
            final dateStr = DateFormat('yyyy-MM-dd').format(bannedUntil);
            pendingBanMessage = 'Ditt konto har stängts av till $dateStr.';
            await logout();
          }
        }
      },
    )
        .subscribe();
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    String? location,
    String? phone,
    String? bio,
    File? imageFile,
  }) async {
    String? tempImagePath;
    if (imageFile != null) {
      final tempDir = await getTemporaryDirectory();
      tempImagePath = '${tempDir.path}/temp_profile_image.jpg';
      await imageFile.copy(tempImagePath);
    }

    final tempProfileData = {
      'name': name,
      'location': location,
      'phone': phone,
      'bio': bio,
      'temp_image_path': tempImagePath,
    };
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$_tempProfileDataFile');
    await file.writeAsString(jsonEncode(tempProfileData));

    await _supaAuth.signUpEmail(
      email: email,
      password: password,
      displayName: name,
      emailRedirectTo: 'fixliapp://callback',
    );
  }

  Future<UserModel> finishRegistration({required String userId, required String email}) async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$_tempProfileDataFile');

    if (await file.exists()) {
      try {
        final data = jsonDecode(await file.readAsString());
        String? publicImageUrl;

        if (data['temp_image_path'] != null) {
          final tempImageFile = File(data['temp_image_path']);
          if (await tempImageFile.exists()) {
            publicImageUrl = await _supaStorage.uploadProfilePicture(uid: userId, file: tempImageFile);
            await tempImageFile.delete();
          }
        }

        final updates = {
          'location': data['location'],
          'phone': data['phone'],
          'bio': data['bio'],
          'profile_picture_url': publicImageUrl,
        };
        updates.removeWhere((key, value) => value == null || value == '');

        await _supabaseClient.from('profiles').update(updates).eq('id', userId);
        await file.delete();
      } catch (e) {
        if (await file.exists()) await file.delete();
      }
    }
    return await syncAndGetUser(userId: userId, email: email);
  }

  Future<UserModel> updateUserProfile({
    required String userId,
    required String email,
    required String newLocation,
    required String newPhone,
    required String newBio,
    File? newProfilePictureFile,
  }) async {
    String? publicImageUrl;
    if (newProfilePictureFile != null) {
      publicImageUrl = await _supaStorage.uploadProfilePicture(uid: userId, file: newProfilePictureFile);
    }

    final updates = {
      'location': newLocation,
      'phone': newPhone,
      'bio': newBio,
      if (publicImageUrl != null) 'profile_picture_url': publicImageUrl,
    };

    await _supabaseClient.from('profiles').update(updates).eq('id', userId);
    return await syncAndGetUser(userId: userId, email: email);
  }

  Future<void> sendPasswordResetEmail(String email, {String? redirectTo}) async {
    await _supaAuth.sendPasswordResetEmail(email, redirectTo: redirectTo);
  }

  Future<void> changePasswordInApp(String newPassword) async {
    await _supabaseClient.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }

  Future<void> logout() async {
    if (_banListener != null) {
      _supabaseClient.removeChannel(_banListener!);
      _banListener = null;
    }
    await _supaAuth.signOut();
    await _localDb.users.deleteAll();
  }

  Future<void> deleteAccount(String userId) async {
    try {
      await _supabaseClient.from('profiles').delete().eq('id', userId);
      await _supabaseClient.rpc('delete_user', params: {'uid': userId});
      await _localDb.users.deleteAll();
      await _supaAuth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel> syncAndGetUser({required String userId, required String email}) async {
    _monitorBanStatus(userId);

    final response = await _supabaseClient.from('profiles').select().eq('id', userId).single();

    final userCompanion = db.UsersCompanion.insert(
      id: userId,
      name: response['name'] as String,
      email: response['email'] as String? ?? email,
      hashedPassword: '',
      location: Value(response['location'] as String?),
      phone: Value(response['phone'] as String?),
      bio: Value(response['bio'] as String?),
      profilePicturePath: Value(response['profile_picture_url'] as String?),
      isAdmin: Value(response['is_admin'] as bool? ?? false),
      createdAt: Value(response['created_at'] != null ? DateTime.tryParse(response['created_at'].toString()) : null),
      bannedUntil: Value(response['banned_until'] != null ? DateTime.tryParse(response['banned_until'].toString()) : null),
    );

    final localUser = await _localDb.into(_localDb.users).insertReturning(userCompanion, onConflict: DoUpdate((_) => userCompanion));

    return UserModel.fromDrift(localUser);
  }

  Future<UserModel?> getLocalUserById(String userId) async {
    final userEntity = await (_localDb.select(_localDb.users)..where((u) => u.id.equals(userId))).getSingleOrNull();

    if (userEntity != null) {
      _monitorBanStatus(userId);
      return UserModel.fromDrift(userEntity);
    }
    return null;
  }

  Future<void> saveFcmToken(String token) async {
    final user = currentUser;
    if (user != null) {
      try {
        await _supabaseClient
            .from('profiles')
            .update({'fcm_token': token})
            .eq('id', user.id);
        debugPrint("[AuthRepository] FCM Token sparad för användare ${user.id}");
      } catch (e) {
        debugPrint("[AuthRepository] Fel vid sparande av FCM Token: $e");
      }
    }
  }

  // ✅ KIRURGISK TILLÄGG: Hämtar användare från molnet om de inte finns lokalt
  Future<UserModel?> getRemoteUserById(String userId) async {
    try {
      final response = await _supabaseClient.from('profiles').select().eq('id', userId).maybeSingle();
      if (response != null) {
        return UserModel.fromMap(response);
      }
    } catch (e) {
      debugPrint('Fel vid hämtning av remote användare: $e');
    }
    return null;
  }
}