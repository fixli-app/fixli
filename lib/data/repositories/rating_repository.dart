// lib/data/repositories/rating_repository.dart

import 'dart:io';
import 'package:fixli_app/data/datasources/app_database.dart' as db;
import 'package:fixli_app/data/remote/supa_database_service.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:fixli_app/data/repositories/chat_repository.dart';

// ✅ UPPDATERAD KLASS: Nu med fält för delbetygen
class AverageRating {
  final double average;
  final int count;
  final double avgQuality;
  final double avgTime;
  final double avgCommunication;
  final double avgTotalExp;

  AverageRating(
      this.average,
      this.count, {
        this.avgQuality = 0.0,
        this.avgTime = 0.0,
        this.avgCommunication = 0.0,
        this.avgTotalExp = 0.0,
      });
}

class RatingDetails {
  final db.Rating rating;
  final db.User rater;
  final String requestTitle;
  RatingDetails({required this.rating, required this.rater, required this.requestTitle});
}

class AdRatingDetails {
  final db.AdRating rating;
  final db.User rater;
  AdRatingDetails({required this.rating, required this.rater});
}

class RatingRepository {
  final db.AppDatabase _db;
  final SupaDatabaseService _supaDatabase;

  RatingRepository(this._db, this._supaDatabase);

  // --- HJÄLPMETOD: LADDA UPP BILDER ---
  Future<List<String>> _uploadReviewImages(List<File> images, String userId) async {
    if (images.isEmpty) return [];
    final List<String> urls = [];
    final storage = Supabase.instance.client.storage.from('review_images');

    for (var image in images) {
      try {
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_${image.path.split('/').last}';
        final path = '$userId/$fileName';
        await storage.upload(path, image);
        final publicUrl = storage.getPublicUrl(path);
        urls.add(publicUrl);
      } catch (e) {
        debugPrint("Kunde inte ladda upp bild: $e");
      }
    }
    return urls;
  }

  // --- HJÄLPMETOD: RADERA BILDER ---
  Future<void> _deleteReviewImages(List<String> imageUrls) async {
    if (imageUrls.isEmpty) return;
    final storage = Supabase.instance.client.storage.from('review_images');

    for (var url in imageUrls) {
      try {
        final uri = Uri.parse(url);
        final pathSegments = uri.pathSegments;
        final bucketIndex = pathSegments.indexOf('review_images');
        if (bucketIndex != -1 && bucketIndex + 1 < pathSegments.length) {
          final cleanPath = pathSegments.sublist(bucketIndex + 1).join('/');
          await storage.remove([cleanPath]);
        }
      } catch (e) {
        debugPrint("Kunde inte radera bild: $e");
      }
    }
  }

  // --- VANLIGA ANVÄNDARBETYG (Requests) ---
  Future<void> submitRating({
    required String requestId,
    required int ratingValue,
    String? comment,
    required String ratedUserId,
    required String raterUserId,
    List<File> images = const [],
  }) async {
    final imagePaths = await _uploadReviewImages(images, raterUserId);

    // 1. Skicka till Supabase
    await _supaDatabase.submitRating(
      requestId: requestId,
      ratingValue: ratingValue,
      comment: comment,
      ratedUserId: ratedUserId,
      raterUserId: raterUserId,
      imagePaths: imagePaths,
    );

    // 2. Spara lokalt
    final newRating = db.RatingsCompanion.insert(
      requestId: requestId,
      ratingValue: ratingValue,
      ratedUserId: ratedUserId,
      raterUserId: raterUserId,
      createdAt: DateTime.now(),
      comment: Value(comment),
      imagePaths: Value(imagePaths),
    );
    await _db.into(_db.ratings).insert(newRating);

    // 3. ✅ NY SÄKER LOGIK: Kontrollera om båda har betygsatt och lås chatten
    try {
      final client = Supabase.instance.client;

      // Hämta betyg för detta request_id
      final res = await client
          .from('ratings')
          .select()
          .eq('request_id', requestId);

      final list = res as List;

      // Om 2 (eller fler) betyg finns, då har båda parter betygsatt.
      // OBS: Detta förutsätter att RLS tillåter läsning av betyg för uppdraget du är inblandad i.
      if (list.length >= 2) {
        debugPrint("🔐 Båda parter har betygsatt. Låser chatten för uppdrag $requestId");
        final chatRepo = locator<ChatRepository>();
        await chatRepo.lockChatRoom(requestId);
      }
    } catch (e) {
      debugPrint("⚠️ Varning: Kunde inte kontrollera/låsa chatten vid betyg: $e");
    }
  }

  Future<List<RatingDetails>> getRatingsForUser(String userId) async {
    debugPrint("[RatingRepository] Synkroniserar betyg för användare $userId...");
    try {
      final remoteRatings = await _supaDatabase.getRatingsForUser(userId);
      await (_db.delete(_db.ratings)..where((r) => r.ratedUserId.equals(userId))).go();

      for (final ratingMap in remoteRatings) {
        final raterProfile = ratingMap['rater'];
        if (raterProfile != null) {
          final userCompanion = db.UsersCompanion.insert(
            id: raterProfile['id'],
            name: raterProfile['name'],
            email: raterProfile['email'],
            hashedPassword: '',
          );
          await _db.into(_db.users).insertOnConflictUpdate(userCompanion);
        }

        List<String> imgs = [];
        if (ratingMap['image_paths'] != null) {
          imgs = List<String>.from(ratingMap['image_paths']);
        }

        final ratingCompanion = db.RatingsCompanion.insert(
          id: Value(ratingMap['id']),
          requestId: ratingMap['request_id'],
          ratingValue: ratingMap['rating_value'],
          comment: Value(ratingMap['comment']),
          ratedUserId: ratingMap['rated_user_id'],
          raterUserId: ratingMap['rater_user_id'],
          createdAt: DateTime.parse(ratingMap['created_at']),
          imagePaths: Value(imgs),
          replyText: Value(ratingMap['reply_text']),
          replyAt: Value(ratingMap['reply_at'] != null ? DateTime.parse(ratingMap['reply_at']) : null),
        );
        await _db.into(_db.ratings).insertOnConflictUpdate(ratingCompanion);
      }
    } catch (e) {
      debugPrint("[RatingRepository] FEL vid synk av betyg: $e");
    }

    final query = _db.select(_db.ratings).join([
      innerJoin(_db.users, _db.users.id.equalsExp(_db.ratings.raterUserId)),
      leftOuterJoin(_db.requests, _db.requests.id.equalsExp(_db.ratings.requestId)),
    ])
      ..where(_db.ratings.ratedUserId.equals(userId));

    return query.get().then((rows) {
      return rows.map((row) {
        return RatingDetails(
          rating: row.readTable(_db.ratings),
          rater: row.readTable(_db.users),
          requestTitle: row.readTableOrNull(_db.requests)?.title ?? "Borttaget uppdrag",
        );
      }).toList();
    });
  }

  Future<bool> hasUserRatedRequest({required String requestId, required String raterUserId}) async {
    final existingRating = await (_db.select(_db.ratings)
      ..where((r) => r.requestId.equals(requestId) & r.raterUserId.equals(raterUserId)))
        .getSingleOrNull();
    return existingRating != null;
  }

  Future<AverageRating> getAverageRatingForUser(String userId) async {
    await getRatingsForUser(userId);
    final ratingsQuery = _db.select(_db.ratings)..where((r) => r.ratedUserId.equals(userId));
    final ratings = await ratingsQuery.get();
    if (ratings.isEmpty) return AverageRating(0.0, 0);
    final totalStars = ratings.map((r) => r.ratingValue).reduce((a, b) => a + b);
    final average = totalStars / ratings.length;
    return AverageRating((average * 10).round() / 10, ratings.length);
  }

  // --- ANNONSER (ADS) ---

  Future<DateTime?> getNextAllowedRatingDate(String adId, String userId) async {
    final latestRating = await (_db.select(_db.adRatings)
      ..where((r) => r.adId.equals(adId) & r.raterUserId.equals(userId))
      ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)])
      ..limit(1))
        .getSingleOrNull();

    if (latestRating == null) return null;
    final lastDate = latestRating.createdAt;
    final nextAllowed = lastDate.add(const Duration(days: 7));
    if (DateTime.now().isAfter(nextAllowed)) {
      return null;
    } else {
      return nextAllowed;
    }
  }

  Future<void> submitAdRating({
    required String adId,
    required int quality,
    required int time,
    required int communication,
    required int totalExp,
    String? comment,
    required String raterUserId,
    List<File> images = const [],
  }) async {
    // 1. Beräkna medelvärdet (avrundat till närmaste heltal för ratingValue)
    final double average = (quality + time + communication + totalExp) / 4.0;
    final int ratingValue = average.round();

    // 2. Ladda upp bilder
    final imagePaths = await _uploadReviewImages(images, raterUserId);

    // 3. Supabase
    await _supaDatabase.submitAdRating(
      adId: adId,
      ratingValue: ratingValue,
      qRating: quality,
      tRating: time,
      cRating: communication,
      expRating: totalExp,
      comment: comment,
      raterUserId: raterUserId,
      imagePaths: imagePaths,
    );

    // 4. Lokalt (Drift)
    final newRating = db.AdRatingsCompanion.insert(
      adId: adId,
      ratingValue: ratingValue,
      raterUserId: raterUserId,
      createdAt: DateTime.now(),
      comment: Value(comment),
      imagePaths: Value(imagePaths),
      // Spara detaljerna
      ratingQuality: Value(quality),
      ratingTime: Value(time),
      ratingCommunication: Value(communication),
      ratingTotalExp: Value(totalExp),
    );
    await _db.into(_db.adRatings).insert(newRating);
  }

  Future<void> replyToAdRating({required int ratingId, required String replyText}) async {
    await Supabase.instance.client.from('ad_ratings').update({
      'reply_text': replyText,
      'reply_at': DateTime.now().toIso8601String(),
    }).eq('id', ratingId);

    await (_db.update(_db.adRatings)..where((t) => t.id.equals(ratingId))).write(
      db.AdRatingsCompanion(
        replyText: Value(replyText),
        replyAt: Value(DateTime.now()),
      ),
    );
  }

  Future<List<AdRatingDetails>> getRatingsForAd(String adId) async {
    debugPrint("[RatingRepository] Synkroniserar betyg för annons $adId...");
    try {
      final remoteRatings = await _supaDatabase.getRatingsForAd(adId);
      await (_db.delete(_db.adRatings)..where((r) => r.adId.equals(adId))).go();

      for (final ratingMap in remoteRatings) {
        final raterProfile = ratingMap['rater'];
        if (raterProfile != null) {
          final String? picUrl = raterProfile['profile_picture_url'] ?? raterProfile['profile_picture_path'];

          final userCompanion = db.UsersCompanion.insert(
            id: raterProfile['id'],
            name: raterProfile['name'],
            email: raterProfile['email'],
            profilePicturePath: Value(picUrl),
            hashedPassword: '',
          );
          await _db.into(_db.users).insertOnConflictUpdate(userCompanion);
        }

        List<String> imgs = [];
        if (ratingMap['image_paths'] != null) {
          imgs = List<String>.from(ratingMap['image_paths']);
        }

        // Mappa nya fält
        final ratingCompanion = db.AdRatingsCompanion.insert(
          id: Value(ratingMap['id']),
          adId: ratingMap['ad_id'],
          ratingValue: ratingMap['rating_value'],
          comment: Value(ratingMap['comment']),
          raterUserId: ratingMap['rater_user_id'],
          createdAt: DateTime.parse(ratingMap['created_at']),
          imagePaths: Value(imgs),
          replyText: Value(ratingMap['reply_text']),
          replyAt: Value(ratingMap['reply_at'] != null ? DateTime.parse(ratingMap['reply_at']) : null),
          // Nya fält
          ratingQuality: Value(ratingMap['rating_quality']),
          ratingTime: Value(ratingMap['rating_time']),
          ratingCommunication: Value(ratingMap['rating_communication']),
          ratingTotalExp: Value(ratingMap['rating_total_exp']),
        );
        await _db.into(_db.adRatings).insertOnConflictUpdate(ratingCompanion);
      }
    } catch (e) {
      debugPrint("[RatingRepository] FEL vid synk av annonsbetyg: $e");
    }

    final query = _db.select(_db.adRatings).join([
      innerJoin(_db.users, _db.users.id.equalsExp(_db.adRatings.raterUserId)),
    ])
      ..where(_db.adRatings.adId.equals(adId))
      ..orderBy([OrderingTerm(expression: _db.adRatings.createdAt, mode: OrderingMode.desc)]);

    return query.get().then((rows) {
      return rows.map((row) {
        return AdRatingDetails(
          rating: row.readTable(_db.adRatings),
          rater: row.readTable(_db.users),
        );
      }).toList();
    });
  }

  // ✅ UPPDATERAD METOD: Räknar ut snittet för varje kategori
  Future<AverageRating> getAverageRatingForAd(String adId) async {
    await getRatingsForAd(adId);
    final ratingsQuery = _db.select(_db.adRatings)..where((r) => r.adId.equals(adId));
    final ratings = await ratingsQuery.get();

    if (ratings.isEmpty) {
      return AverageRating(0.0, 0);
    }

    // Totalt snitt (huvudbetyget)
    final totalStars = ratings.map((r) => r.ratingValue).reduce((a, b) => a + b);
    final mainAverage = totalStars / ratings.length;

    // Hjälpfunktion för att räkna snitt på nullable kolumner
    double calculateSubAverage(int? Function(db.AdRating) selector) {
      double sum = 0;
      int count = 0;
      for (var r in ratings) {
        final val = selector(r);
        if (val != null && val > 0) {
          sum += val;
          count++;
        }
      }
      return count > 0 ? sum / count : 0.0;
    }

    final qAvg = calculateSubAverage((r) => r.ratingQuality);
    final tAvg = calculateSubAverage((r) => r.ratingTime);
    final cAvg = calculateSubAverage((r) => r.ratingCommunication);
    final eAvg = calculateSubAverage((r) => r.ratingTotalExp);

    return AverageRating(
      (mainAverage * 10).round() / 10,
      ratings.length,
      avgQuality: (qAvg * 10).round() / 10,
      avgTime: (tAvg * 10).round() / 10,
      avgCommunication: (cAvg * 10).round() / 10,
      avgTotalExp: (eAvg * 10).round() / 10,
    );
  }

  Future<void> deleteAdRating(int ratingId) async {
    final rating = await (_db.select(_db.adRatings)..where((t) => t.id.equals(ratingId))).getSingleOrNull();

    if (rating != null) {
      if (rating.imagePaths.isNotEmpty) {
        await _deleteReviewImages(rating.imagePaths);
      }
      await _supaDatabase.deleteAdRating(ratingId);
      await (_db.delete(_db.adRatings)..where((t) => t.id.equals(ratingId))).go();
    }
  }
}