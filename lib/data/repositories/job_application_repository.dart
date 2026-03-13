// lib/data/repositories/job_application_repository.dart

import 'dart:io';
import 'package:drift/drift.dart';
import 'package:fixli_app/data/datasources/app_database.dart' as db;
import 'package:fixli_app/data/remote/supa_database_service.dart';
import 'package:fixli_app/data/remote/supa_storage_service.dart';
import 'package:fixli_app/data/repositories/rating_repository.dart';
// ✅ Behövs för att rensa chatten
import 'package:fixli_app/data/repositories/chat_repository.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/foundation.dart';

class ApplicantWithDetails {
  final db.JobApplication application;
  final db.User applicant;
  final AverageRating averageRating;

  ApplicantWithDetails({
    required this.application,
    required this.applicant,
    required this.averageRating,
  });
}

class JobApplicationRepository {
  final db.AppDatabase _db;
  final SupaDatabaseService _supaDatabase;

  JobApplicationRepository(this._db, this._supaDatabase);

  Future<void> applyForJob({
    required String requestId,
    required String applicantId,
    required String message,
    File? videoFile,
  }) async {
    String? publicVideoUrl;

    if (videoFile != null) {
      final storage = locator<SupaStorageService>();
      try {
        publicVideoUrl = await storage.uploadApplicationVideo(uid: applicantId, file: videoFile);
      } catch (e) {
        debugPrint("Kunde inte ladda upp ansökningsvideo: $e");
      }
    }

    await _supaDatabase.createJobApplication(
      requestId: requestId,
      applicantId: applicantId,
      message: message,
      videoUrl: publicVideoUrl,
    );

    final newApplication = db.JobApplicationsCompanion.insert(
      requestId: requestId,
      applicantId: applicantId,
      message: message,
      videoUrl: Value(publicVideoUrl),
      createdAt: DateTime.now(),
    );
    await _db.into(_db.jobApplications).insert(newApplication);
  }

  Future<List<ApplicantWithDetails>> getApplicantsForRequest(String requestId) async {
    final ratingRepo = locator<RatingRepository>();
    debugPrint("[JobApplicationRepo] Synkar sökande för uppdrag $requestId");
    try {
      final remoteApplicants = await _supaDatabase.getApplicantsForRequest(requestId);

      if (remoteApplicants.isEmpty) {
        return [];
      }

      final results = await Future.wait(remoteApplicants.map((appData) async {
        final applicantProfile = appData['profiles'];
        if (applicantProfile == null) throw 'Applicant profile was null for application ${appData['id']}';

        final userCompanion = db.UsersCompanion.insert(
          id: applicantProfile['id'],
          name: applicantProfile['name'],
          email: applicantProfile['email'],
          profilePicturePath: Value(applicantProfile['profile_picture_url']),
          isAdmin: Value(applicantProfile['is_admin'] ?? false),
          bio: Value(applicantProfile['bio']),
          location: Value(applicantProfile['location']),
          phone: Value(applicantProfile['phone']),
          hashedPassword: '',
        );
        await _db.into(_db.users).insertOnConflictUpdate(userCompanion);

        final appCompanion = db.JobApplicationsCompanion.insert(
          id: Value(appData['id']),
          requestId: appData['request_id'],
          applicantId: appData['applicant_id'],
          message: appData['message'],
          status: Value(appData['status']),
          videoUrl: Value(appData['video_url']),
          createdAt: DateTime.parse(appData['created_at']),
        );
        final localApp = await _db.into(_db.jobApplications).insertReturning(appCompanion, onConflict: DoUpdate((_) => appCompanion));

        final localUser = await (_db.select(_db.users)..where((u) => u.id.equals(localApp.applicantId))).getSingle();
        final rating = await ratingRepo.getAverageRatingForUser(localUser.id);

        return ApplicantWithDetails(application: localApp, applicant: localUser, averageRating: rating);
      }));
      return results;
    } catch (e) {
      debugPrint("[JobApplicationRepo] Fel vid hämtning av sökande: $e");
      return [];
    }
  }

  // ✅ UPPDATERAD METOD: Raderar videor för nekade ansökningar
  Future<void> acceptApplicant({
    required int applicationId,
    required String requestId,
  }) async {
    // 0. ✅ Hämta alla ansökningar FÖRST för att hitta videos att radera
    try {
      final allApplicants = await _supaDatabase.getApplicantsForRequest(requestId);
      final storage = locator<SupaStorageService>();

      for (var app in allApplicants) {
        // Om det INTE är den valda ansökan, och den har en video -> Radera den
        if (app['id'] != applicationId) {
          final String? vUrl = app['video_url'];
          if (vUrl != null && vUrl.isNotEmpty) {
            debugPrint("🗑️ Raderar nekad video: $vUrl");
            await storage.deleteVideoFromUrl(vUrl);
          }
        }
      }
    } catch (e) {
      debugPrint("⚠️ Varning: Kunde inte städa bort gamla videos: $e");
    }

    // 1. Acceptera i databasen
    await _supaDatabase.acceptApplicant(applicationId, requestId);

    // 2. Hämta fixer ID
    final app = await (_db.select(_db.jobApplications)..where((t) => t.id.equals(applicationId))).getSingle();
    final fixerId = app.applicantId;

    // 3. Anropa ChatRepository för att städa bort andra chattar
    final chatRepo = locator<ChatRepository>();
    await chatRepo.deleteConflictingChats(requestId, fixerId);
  }

  Future<void> syncMyApplications(String userId) async {
    debugPrint("[JobApplicationRepo] Synkar ansökningar för användare $userId");
    try {
      final remoteApps = await _supaDatabase.getJobApplicationsForUser(userId);
      await (_db.delete(_db.jobApplications)..where((tbl) => tbl.applicantId.equals(userId))).go();

      for (final appMap in remoteApps) {
        final companion = db.JobApplicationsCompanion.insert(
            id: Value(appMap['id']),
            requestId: appMap['request_id'],
            applicantId: appMap['applicant_id'],
            message: appMap['message'],
            status: Value(appMap['status']),
            videoUrl: Value(appMap['video_url']),
            createdAt: DateTime.parse(appMap['created_at'])
        );
        await _db.into(_db.jobApplications).insertOnConflictUpdate(companion);
      }
    } catch(e) {
      debugPrint("[JobApplicationRepo] Fel vid synk av ansökningar: $e");
    }
  }

  Future<bool> hasUserApplied(String requestId, String applicantId) async {
    final existing = await (_db.select(_db.jobApplications)
      ..where((tbl) => tbl.requestId.equals(requestId) & tbl.applicantId.equals(applicantId)))
        .getSingleOrNull();
    return existing != null;
  }
}