// lib/data/repositories/request_repository.dart

import 'dart:io';
import 'package:drift/drift.dart';
import 'package:fixli_app/data/datasources/app_database.dart' as db;
import 'package:fixli_app/data/remote/supa_database_service.dart';
import 'package:fixli_app/data/remote/supa_storage_service.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RequestWithUser {
  final db.Request request;
  final db.User user;
  RequestWithUser({required this.request, required this.user});
}

class RequestRepository {
  final db.AppDatabase _db;
  final SupaStorageService _supaStorage;
  final SupaDatabaseService _supaDatabase;

  RequestRepository(this._db, this._supaStorage, this._supaDatabase);

  // ✅ HJÄLPMETOD: Kollar om inloggad användare är admin (baserat på is_admin i profiles)
  Future<bool> _isCurrentUserAdmin() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return false;

    final localUser = await (_db.select(_db.users)..where((u) => u.id.equals(user.id))).getSingleOrNull();
    return localUser?.isAdmin ?? false;
  }

  // ✅ 1. Rapportera ett uppdrag
  Future<void> reportRequest({
    required String requestId,
    required String reporterId,
    required String reason,
  }) async {
    await Supabase.instance.client.from('reports').insert({
      'request_id': requestId,
      'reporter_id': reporterId,
      'reason': reason,
      'status': 'open',
    });
  }

  // ✅ 2. Rapportera en användare
  Future<void> reportUser({
    required String reportedUserId,
    required String reporterId,
    required String reason,
    String? relatedRequestId,
    String? proofImagePath,
  }) async {
    await Supabase.instance.client.from('reports').insert({
      'reported_user_id': reportedUserId,
      'request_id': relatedRequestId,
      'reporter_id': reporterId,
      'reason': reason,
      'proof_image_path': proofImagePath,
      'status': 'open',
    });
  }

  // ✅ 3. Hämta alla rapporter
  Future<List<Map<String, dynamic>>> getReports() async {
    try {
      final reportsResponse = await Supabase.instance.client
          .from('reports')
          .select()
          .order('created_at', ascending: false);

      final reports = List<Map<String, dynamic>>.from(reportsResponse);

      if (reports.isEmpty) return [];

      final requestIds = reports.map((r) => r['request_id']).where((id) => id != null).toSet().toList();
      final userIds = reports.map((r) => r['reported_user_id']).where((id) => id != null).toSet().toList();

      List<Map<String, dynamic>> requestsData = [];
      if (requestIds.isNotEmpty) {
        final res = await Supabase.instance.client.from('requests').select().filter('id', 'in', requestIds);
        requestsData = List<Map<String, dynamic>>.from(res);
      }

      List<Map<String, dynamic>> profilesData = [];
      if (userIds.isNotEmpty) {
        final res = await Supabase.instance.client.from('profiles').select().filter('id', 'in', userIds);
        profilesData = List<Map<String, dynamic>>.from(res);
      }

      for (var report in reports) {
        if (report['request_id'] != null) {
          final req = requestsData.firstWhere((r) => r['id'] == report['request_id'], orElse: () => <String, dynamic>{});
          if (req.isNotEmpty) report['requests'] = req;
        }
        if (report['reported_user_id'] != null) {
          final user = profilesData.firstWhere((p) => p['id'] == report['reported_user_id'], orElse: () => <String, dynamic>{});
          if (user.isNotEmpty) report['reported_user'] = user;
        }
      }
      return reports;
    } catch (e) {
      debugPrint('Fel vid hämtning av rapporter: $e');
      return [];
    }
  }

  // ✅ 4. RADERA RAPPORT
  Future<void> resolveReport(int reportId) async {
    try {
      final report = await Supabase.instance.client
          .from('reports')
          .select('proof_image_path')
          .eq('id', reportId)
          .maybeSingle();

      if (report != null && report['proof_image_path'] != null) {
        await _supaStorage.deleteReportImage(report['proof_image_path']);
      }

      await Supabase.instance.client.from('reports').delete().eq('id', reportId);
    } catch (e) {
      debugPrint("Fel vid radering av rapport: $e");
      await Supabase.instance.client.from('reports').delete().eq('id', reportId);
    }
  }

  // ✅ 5. BANNA ANVÄNDARE
  Future<void> banUser(String userId) async {
    final banUntil = DateTime.now().add(const Duration(days: 30)).toIso8601String();
    await Supabase.instance.client
        .from('profiles')
        .update({'banned_until': banUntil})
        .eq('id', userId);
  }

  Future<List<RequestWithUser>> getRequests() async {
    final query = _db.select(_db.requests).join([
      innerJoin(_db.users, _db.users.id.equalsExp(_db.requests.uploadedBy)),
    ]);
    query.orderBy([OrderingTerm(expression: _db.requests.createdAt, mode: OrderingMode.desc)]);
    return _mapRowsToRequestsWithUsers(query);
  }

  // ✅ Rensad från manuell notis-logik. Triggern i Supabase sköter nu detta.
  Future<void> createRequest({
    required String title,
    required String location,
    required String time,
    required String price,
    required String userId,
    String? body,
    String? contactPreference,
    File? imageFile,
    double? latitude,
    double? longitude,
    String? category,
    String? type,
    bool isEmergency = false,
  }) async {
    final newRequestId = const Uuid().v4();
    String? publicImageUrl;

    if (imageFile != null) {
      publicImageUrl = await _supaStorage.uploadRequestImage(uid: userId, file: imageFile);
    }

    await _supaDatabase.createRequest(
      id: newRequestId,
      title: title,
      body: body,
      location: location,
      price: price,
      uploadedBy: userId,
      imagePath: publicImageUrl,
      latitude: latitude,
      longitude: longitude,
      contactPreference: contactPreference,
      category: category,
      type: type,
      isEmergency: isEmergency,
    );

    final now = DateTime.now();
    final newRequest = db.RequestsCompanion.insert(
      id: newRequestId,
      title: title,
      body: Value(body),
      location: location,
      price: price,
      uploadedBy: userId,
      createdAt: now,
      expiresAt: Value(now.add(const Duration(days: 7))),
      contactPreference: Value(contactPreference),
      imagePath: Value(publicImageUrl),
      status: const Value('open'),
      latitude: Value(latitude),
      longitude: Value(longitude),
      category: Value(category),
      type: Value(type ?? 'seeking'),
      isEmergency: Value(isEmergency),
    );
    await _db.into(_db.requests).insert(newRequest);
  }

  // ✅ HJÄLPMETOD FÖR ATT RADERA VIDEOS
  Future<void> _deleteVideosForArchivedRequest(String requestId) async {
    try {
      // 1. Hämta alla video-URLs kopplade till ansökningar för detta uppdrag
      final videoUrls = await _supaDatabase.getApplicationVideos(requestId);

      // 2. Radera varje video
      for (final url in videoUrls) {
        debugPrint("🗑️ Raderar application_video: $url");
        await _supaStorage.deleteVideoFromUrl(url);
      }
    } catch (e) {
      debugPrint("⚠️ Kunde inte radera videos vid arkivering: $e");
    }
  }

  Future<void> updateRequest({
    required String requestId,
    required String title,
    required String body,
    required String location,
    required String price,
    required String contactPreference,
  }) async {
    final currentUser = Supabase.instance.client.auth.currentUser;
    final isAdmin = await _isCurrentUserAdmin();

    final existing = await (_db.select(_db.requests)..where((r) => r.id.equals(requestId))).getSingleOrNull();

    if (existing == null) return;

    // Om inte admin och inte ägare -> Avbryt
    if (!isAdmin && existing.uploadedBy != currentUser?.id) {
      debugPrint('[RequestRepository] Du har inte behörighet att redigera detta uppdrag.');
      return;
    }

    final updates = {
      'title': title,
      'body': body,
      'location': location,
      'price': price,
      'contact_preference': contactPreference,
    };

    await _supaDatabase.updateRequest(requestId: requestId, data: updates);

    final companion = db.RequestsCompanion(
      title: Value(title),
      body: Value(body),
      location: Value(location),
      price: Value(price),
      contactPreference: Value(contactPreference),
    );
    await (_db.update(_db.requests)..where((r) => r.id.equals(requestId))).write(companion);
  }

  // ✅ UPPDATERAD: Kör radering om status sätts till 'archived'
  Future<void> deleteRequest(String requestId) async {
    final currentUser = Supabase.instance.client.auth.currentUser;
    final isAdmin = await _isCurrentUserAdmin(); // ✅ Kolla DB

    final requestToDelete = await (_db.select(_db.requests)..where((r) => r.id.equals(requestId))).getSingleOrNull();

    if (requestToDelete == null) return;

    // Om inte admin och inte ägare -> Avbryt
    if (!isAdmin && requestToDelete.uploadedBy != currentUser?.id) {
      debugPrint('[RequestRepository] Du har inte behörighet att ta bort detta uppdrag.');
      return;
    }

    // ✅ Om funktionen används för att arkivera/ta bort, städa videos!
    await _deleteVideosForArchivedRequest(requestId);

    await _supaDatabase.deleteRequest(requestId: requestId);

    if (requestToDelete.imagePath != null) {
      await _supaStorage.deleteRequestImage(requestToDelete.imagePath!);
    }

    await (_db.delete(_db.requests)..where((r) => r.id.equals(requestId))).go();
  }

  // ✅ UPPDATERAD: Om vi sätter status till 'archived' via uppdatering, kör radering
  Future<void> assignFixerToRequest({required String requestId, required String fixerId}) async {
    await _supaDatabase.updateRequest(
        requestId: requestId,
        data: {'fixer_id': fixerId, 'status': 'in_progress'});

    final companion = db.RequestsCompanion(
      status: const Value('in_progress'),
      fixerId: Value(fixerId),
    );
    await (_db.update(_db.requests)..where((r) => r.id.equals(requestId))).write(companion);
  }

  // ✅ FIXAD: Markera som slutförd (Nu med Admin-koll)
  Future<void> markRequestAsCompleted({required String requestId}) async {
    final currentUser = Supabase.instance.client.auth.currentUser;
    final isAdmin = await _isCurrentUserAdmin(); // ✅ Kolla Admin-status

    final existing = await (_db.select(_db.requests)..where((r) => r.id.equals(requestId))).getSingleOrNull();

    if (existing == null) return;

    // Om inte admin och inte ägare -> Avbryt
    if (!isAdmin && existing.uploadedBy != currentUser?.id) {
      debugPrint('[RequestRepository] Du har inte behörighet att slutföra detta uppdrag.');
      return;
    }

    await _supaDatabase.updateRequest(requestId: requestId, data: {'status': 'completed'});

    final companion = db.RequestsCompanion(status: const Value('completed'));
    await (_db.update(_db.requests)..where((r) => r.id.equals(requestId))).write(companion);
  }

  Future<List<RequestWithUser>> getActiveRequests() async {
    try {
      final remoteData = await _supaDatabase.getRequests();
      await _db.requests.deleteAll();

      for (final data in remoteData) {
        final requestMap = data;
        final profileMap = data['profiles'];

        if (profileMap != null) {
          final userCompanion = db.UsersCompanion.insert(
            id: profileMap['id'],
            name: profileMap['name'],
            email: profileMap['email'],
            profilePicturePath: Value(profileMap['profile_picture_url']),
            isAdmin: Value(profileMap['is_admin'] ?? false),
            bio: Value(profileMap['bio']),
            location: Value(profileMap['location']),
            phone: Value(profileMap['phone']),
            hashedPassword: '',
          );
          await _db.into(_db.users).insertOnConflictUpdate(userCompanion);
        }

        final requestCompanion = db.RequestsCompanion.insert(
          id: requestMap['id'],
          title: requestMap['title'],
          body: Value(requestMap['body']),
          location: requestMap['location'],
          price: requestMap['price'],
          uploadedBy: requestMap['uploaded_by'],
          createdAt: DateTime.parse(requestMap['created_at']),
          expiresAt: requestMap['expires_at'] != null ? Value(DateTime.parse(requestMap['expires_at'])) : const Value.absent(),
          contactPreference: Value(requestMap['contact_preference']),
          imagePath: Value(requestMap['image_path']),
          status: Value(requestMap['status']),
          fixerId: Value(requestMap['fixer_id']),
          latitude: Value(requestMap['latitude']),
          longitude: Value(requestMap['longitude']),
          category: Value(requestMap['category']),
          type: Value(requestMap['type'] ?? 'seeking'),
          isEmergency: Value(requestMap['is_emergency'] ?? false),
        );
        await _db.into(_db.requests).insertOnConflictUpdate(requestCompanion);
      }
    } catch (e) {
      debugPrint("[RequestRepository] FEL vid synkronisering: $e");
    }

    final query = _db.select(_db.requests).join([
      innerJoin(_db.users, _db.users.id.equalsExp(_db.requests.uploadedBy))
    ])
      ..where(_db.requests.status.isNotIn(['archived']))
      ..orderBy([OrderingTerm(expression: _db.requests.createdAt, mode: OrderingMode.desc)]);
    return _mapRowsToRequestsWithUsers(query);
  }

  Future<List<RequestWithUser>> _mapRowsToRequestsWithUsers(dynamic aQuery) async {
    final rows = await aQuery.get();
    final mappedIterable = rows.map((row) {
      return RequestWithUser(
        request: row.readTable(_db.requests),
        user: row.readTable(_db.users),
      );
    });
    return List<RequestWithUser>.from(mappedIterable);
  }

  Future<List<RequestWithUser>> getLatestRequests({int limit = 5}) async {
    final allActive = await getActiveRequests();
    return allActive.take(limit).toList();
  }

  Future<List<RequestWithUser>> getRequestsForUser(String userId) async {
    final query = _db.select(_db.requests).join([
      innerJoin(_db.users, _db.users.id.equalsExp(_db.requests.uploadedBy))
    ])
      ..where(_db.requests.uploadedBy.equals(userId))
      ..orderBy([OrderingTerm(expression: _db.requests.createdAt, mode: OrderingMode.desc)]);
    return _mapRowsToRequestsWithUsers(query);
  }

  Future<List<RequestWithUser>> getMyApplications(String applicantId) async {
    final applicationsQuery = _db.select(_db.jobApplications)..where((tbl) => tbl.applicantId.equals(applicantId));
    final applications = await applicationsQuery.get();
    final requestIds = applications.map((app) => app.requestId).toList();

    if (requestIds.isEmpty) return [];

    final query = _db.select(_db.requests).join([
      innerJoin(_db.users, _db.users.id.equalsExp(_db.requests.uploadedBy))
    ])
      ..where(_db.requests.id.isIn(requestIds))
      ..orderBy([OrderingTerm(expression: _db.requests.createdAt, mode: OrderingMode.desc)]);

    return _mapRowsToRequestsWithUsers(query);
  }

  Future<List<RequestWithUser>> getMyFixerJobs(String fixerId) async {
    final query = _db.select(_db.requests).join([
      innerJoin(_db.users, _db.users.id.equalsExp(_db.requests.uploadedBy))
    ])
      ..where(_db.requests.fixerId.equals(fixerId))
      ..orderBy([OrderingTerm(expression: _db.requests.createdAt, mode: OrderingMode.desc)]);
    return _mapRowsToRequestsWithUsers(query);
  }

  Future<void> syncMyFixerJobs(String fixerId) async {
    try {
      final remoteJobs = await _supaDatabase.getFixerJobs(fixerId);
      for (final data in remoteJobs) {
        final requestMap = data;
        final profileMap = data['profiles'];

        if (profileMap != null) {
          final userCompanion = db.UsersCompanion.insert(
            id: profileMap['id'],
            name: profileMap['name'],
            email: profileMap['email'],
            profilePicturePath: Value(profileMap['profile_picture_url']),
            isAdmin: Value(profileMap['is_admin'] ?? false),
            bio: Value(profileMap['bio']),
            location: Value(profileMap['location']),
            phone: Value(profileMap['phone']),
            hashedPassword: '',
          );
          await _db.into(_db.users).insertOnConflictUpdate(userCompanion);
        }

        final requestCompanion = db.RequestsCompanion.insert(
          id: requestMap['id'],
          title: requestMap['title'],
          body: Value(requestMap['body']),
          location: requestMap['location'],
          price: requestMap['price'],
          uploadedBy: requestMap['uploaded_by'],
          createdAt: DateTime.parse(requestMap['created_at']),
          expiresAt: requestMap['expires_at'] != null ? Value(DateTime.parse(requestMap['expires_at'])) : const Value.absent(),
          contactPreference: Value(requestMap['contact_preference']),
          imagePath: Value(requestMap['image_path']),
          status: Value(requestMap['status']),
          fixerId: Value(requestMap['fixer_id']),
          latitude: Value(requestMap['latitude']),
          longitude: Value(requestMap['longitude']),
          category: Value(requestMap['category']),
          type: Value(requestMap['type'] ?? 'seeking'),
          isEmergency: Value(requestMap['is_emergency'] ?? false),
        );
        await _db.into(_db.requests).insertOnConflictUpdate(requestCompanion);
      }
    } catch (e) {
      debugPrint("[RequestRepository] Fel vid synk av 'Mina Jobb': $e");
    }
  }

  Future<RequestWithUser?> getRequestById(String requestId) async {
    final query = _db.select(_db.requests).join([
      innerJoin(_db.users, _db.users.id.equalsExp(_db.requests.uploadedBy)),
    ])..where(_db.requests.id.equals(requestId));

    final result = await query.getSingleOrNull();
    if (result == null) return null;

    return RequestWithUser(
      request: result.readTable(_db.requests),
      user: result.readTable(_db.users),
    );
  }
}