// lib/data/repositories/ad_repository.dart

import 'dart:io';
import 'package:drift/drift.dart';
import 'package:fixli_app/data/datasources/app_database.dart' as db;
import 'package:fixli_app/data/remote/supa_database_service.dart';
import 'package:fixli_app/data/remote/supa_storage_service.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class AdRepository {
  final db.AppDatabase _db;
  final SupaDatabaseService _supaDatabase;
  final SupaStorageService _supaStorage;

  AdRepository(this._db, this._supaDatabase, this._supaStorage);

  Future<int> getLikeCount(String adId) async {
    try {
      final response = await Supabase.instance.client
          .from('ad_likes')
          .count(CountOption.exact)
          .eq('ad_id', adId);
      return response;
    } catch (e) {
      return 0;
    }
  }

  Future<bool> hasUserLiked(String adId, String userId) async {
    try {
      final response = await Supabase.instance.client
          .from('ad_likes')
          .select()
          .eq('ad_id', adId)
          .eq('user_id', userId)
          .maybeSingle();
      return response != null;
    } catch (e) {
      return false;
    }
  }

  Future<bool> toggleLike(String adId, String userId) async {
    final client = Supabase.instance.client;
    try {
      final existing = await client
          .from('ad_likes')
          .select()
          .eq('ad_id', adId)
          .eq('user_id', userId)
          .maybeSingle();

      if (existing != null) {
        await client.from('ad_likes').delete().eq('id', existing['id']);
        return false;
      } else {
        await client.from('ad_likes').insert({
          'ad_id': adId,
          'user_id': userId,
        });
        return true;
      }
    } catch (e) {
      debugPrint('Fel vid toggleLike: $e');
      rethrow;
    }
  }

  // ✅ UPPDATERAD: Sparar prenumerationsval
  Future<void> createAd({
    required String title,
    required String body,
    required String city,
    required String category,
    required String userId,
    required String ownerEmail,
    required String orgNumber,
    String? email,
    String? phone,
    String? website,
    double? latitude,
    double? longitude,
    File? logoFile,
    // ✅ NYA PARAMETRAR
    bool subscribeToJobs = false,
    int? notificationRadiusKm,
  }) async {
    final newAdId = const Uuid().v4();
    String? publicLogoUrl;

    if (logoFile != null) {
      publicLogoUrl = await _supaStorage.uploadAdLogo(file: logoFile);
    }

    final now = DateTime.now();
    final adData = {
      'id': newAdId,
      'title': title,
      'body': body,
      'city': city,
      'category': category,
      'email': email,
      'phone': phone,
      'website': website,
      'owner_email': ownerEmail,
      'user_id': userId,
      'org_number': orgNumber,
      'status': 'pending',
      'latitude': latitude,
      'longitude': longitude,
      'logo_path': publicLogoUrl,
      'created_at': now.toIso8601String(),
      'expires_at': now.add(const Duration(days: 365)).toIso8601String(),
      // ✅ SPARA DE NYA FÄLTEN
      'subscribes_to_nearby_jobs': subscribeToJobs,
      'notification_radius_km': notificationRadiusKm,
    };

    await _supaDatabase.createAd(data: adData);
  }

  // ... (RESTEN AV ADREPOSITORY ÄR SAMMA SOM FÖRUT) ...
  // För att spara plats har jag inte klistrat in dem igen eftersom de var
  // oförändrade.
  Future<List<Map<String, dynamic>>> getPendingAds() async {
    try {
      final response = await Supabase.instance.client
          .from('sponsored_ads')
          .select()
          .eq('status', 'pending')
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint("Fel vid hämtning av pending ads: $e");
      return [];
    }
  }

  Future<void> approveAd(String adId, String adminId) async {
    await Supabase.instance.client.from('sponsored_ads').update({
      'status': 'approved',
      'approved_by': adminId,
    }).eq('id', adId);
  }

  Future<void> rejectAd(String adId) async {
    await deleteAd(adId);
  }

  Future<void> updateAd({
    required String adId,
    String? title,
    String? body,
    String? website,
    String? phone,
    String? email,
  }) async {
    try {
      final Map<String, dynamic> updates = {};
      if (title != null) updates['title'] = title;
      if (body != null) updates['body'] = body;
      if (website != null) updates['website'] = website;
      if (phone != null) updates['phone'] = phone;
      if (email != null) updates['email'] = email;

      if (updates.isNotEmpty) {
        await Supabase.instance.client
            .from('sponsored_ads')
            .update(updates)
            .eq('id', adId);
      }
    } catch (e) {
      debugPrint('Fel vid uppdatering av annons: $e');
      rethrow;
    }
  }

  Future<List<db.Ad>> getActiveAds() async {
    debugPrint("[AdRepository] Synkroniserar annonser från Supabase...");
    try {
      final remoteAds = await _supaDatabase.getAds();

      await _db.transaction(() async {
        await _db.sponsoredAds.deleteAll();

        for (final adMap in remoteAds) {
          if (adMap['status'] == 'approved' || adMap['status'] == null) {
            final companion = db.SponsoredAdsCompanion.insert(
              id: adMap['id'],
              title: adMap['title'],
              body: adMap['body'],
              city: adMap['city'],
              category: Value(adMap['category']),
              email: Value(adMap['email']),
              phone: Value(adMap['phone']),
              website: Value(adMap['website']),
              ownerEmail: Value(adMap['owner_email']),
              latitude: Value(adMap['latitude']),
              longitude: Value(adMap['longitude']),
              logoPath: Value(adMap['logo_path']),
              status: Value(adMap['status'] ?? 'approved'),
              orgNumber: Value(adMap['org_number']),
              userId: Value(adMap['user_id']),
              approvedBy: Value(adMap['approved_by']),
              createdAt: DateTime.parse(adMap['created_at']),
              expiresAt: DateTime.parse(adMap['expires_at']),
            );
            await _db.into(_db.sponsoredAds).insert(companion);
          }
        }
      });

      debugPrint("[AdRepository] Synkronisering av annonser klar.");
    } catch (e) {
      debugPrint('[AdRepository] Fel vid synk av annonser: $e');
    }

    final now = DateTime.now();
    await (_db.delete(_db.sponsoredAds)..where((ad) => ad.expiresAt.isSmallerThan(Constant(now)))).go();

    final query = _db.select(_db.sponsoredAds)..orderBy([(ad) => OrderingTerm(expression: ad.createdAt, mode: OrderingMode.desc)]);
    return query.get();
  }

  Future<void> deleteAd(String adId) async {
    final adToDelete = await (_db.select(_db.sponsoredAds)..where((ad) => ad.id.equals(adId))).getSingleOrNull();

    await _supaDatabase.deleteAd(adId);

    if (adToDelete?.logoPath != null && adToDelete!.logoPath!.startsWith('http')) {
      await _supaStorage.deleteAdLogo(adToDelete.logoPath!);
    }

    await (_db.delete(_db.sponsoredAds)..where((ad) => ad.id.equals(adId))).go();
  }

  Future<List<Map<String, dynamic>>> getPortfolioProjects(String adId) async {
    try {
      final response = await Supabase.instance.client
          .from('portfolio_projects')
          .select('*, portfolio_items(*)')
          .eq('ad_id', adId)
          .order('created_at', ascending: false);

      final List<Map<String, dynamic>> projects = [];
      for (var p in response) {
        final items = p['portfolio_items'] as List<dynamic>? ?? [];
        int videoCount = 0;
        int imageCount = 0;

        for (var item in items) {
          if (item['media_type'] == 'video') {
            videoCount++;
          } else {
            imageCount++;
          }
        }

        final projectData = Map<String, dynamic>.from(p);
        projectData['video_count'] = videoCount;
        projectData['image_count'] = imageCount;
        projectData.remove('portfolio_items');

        projects.add(projectData);
      }

      return projects;
    } catch (e) {
      debugPrint('Fel vid hämtning av projekt: $e');
      return [];
    }
  }

  Future<void> createPortfolioProject({
    required String adId,
    required String title,
    File? coverImage,
  }) async {
    try {
      String? coverUrl;
      if (coverImage != null) {
        final fileExt = coverImage.path.split('.').last;
        final fileName = 'covers/${const Uuid().v4()}.$fileExt';

        await Supabase.instance.client.storage
            .from('portfolio-media')
            .upload(fileName, coverImage);

        coverUrl = Supabase.instance.client.storage
            .from('portfolio-media')
            .getPublicUrl(fileName);
      }

      await Supabase.instance.client.from('portfolio_projects').insert({
        'ad_id': adId,
        'title': title,
        'cover_image': coverUrl,
      });
    } catch (e) {
      debugPrint('Fel vid skapande av projekt: $e');
      rethrow;
    }
  }

  Future<void> deletePortfolioProject(String projectId) async {
    try {
      final client = Supabase.instance.client;

      final projectData = await client
          .from('portfolio_projects')
          .select('cover_image')
          .eq('id', projectId)
          .maybeSingle();

      final items = await client
          .from('portfolio_items')
          .select('media_url, before_image_url')
          .eq('project_id', projectId);

      for (var item in items) {
        if (item['media_url'] != null) {
          await _deleteFileFromStorageFromUrl(item['media_url']);
        }
        if (item['before_image_url'] != null) {
          await _deleteFileFromStorageFromUrl(item['before_image_url']);
        }
      }

      if (projectData != null && projectData['cover_image'] != null) {
        await _deleteFileFromStorageFromUrl(projectData['cover_image']);
      }

      await client.from('portfolio_projects').delete().eq('id', projectId);

    } catch (e) {
      debugPrint('Fel vid borttagning av projekt och filer: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getProjectItems(String projectId) async {
    try {
      final response = await Supabase.instance.client
          .from('portfolio_items')
          .select()
          .eq('project_id', projectId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Fel vid hämtning av items: $e');
      return [];
    }
  }

  Future<void> addPortfolioItemToProject({
    required String projectId,
    required String adId,
    required String title,
    required String description,
    required File mediaFile,
    File? beforeFile,
    String mediaType = 'image',
  }) async {
    try {
      final fileExt = mediaFile.path.split('.').last;
      final fileName = '${const Uuid().v4()}.$fileExt';
      final path = '$adId/$fileName';

      await Supabase.instance.client.storage
          .from('portfolio-media')
          .upload(path, mediaFile);

      final mediaUrl = Supabase.instance.client.storage
          .from('portfolio-media')
          .getPublicUrl(path);

      String? beforeUrl;
      if (beforeFile != null) {
        final beforeExt = beforeFile.path.split('.').last;
        final beforeName = 'before_${const Uuid().v4()}.$beforeExt';
        final beforePath = '$adId/$beforeName';

        await Supabase.instance.client.storage
            .from('portfolio-media')
            .upload(beforePath, beforeFile);

        beforeUrl = Supabase.instance.client.storage
            .from('portfolio-media')
            .getPublicUrl(beforePath);
      }

      await Supabase.instance.client.from('portfolio_items').insert({
        'project_id': projectId,
        'ad_id': adId,
        'title': title,
        'description': description,
        'media_url': mediaUrl,
        'before_image_url': beforeUrl,
        'media_type': mediaType,
      });
    } catch (e) {
      debugPrint('Fel vid uppladdning av item: $e');
      rethrow;
    }
  }

  Future<void> deletePortfolioItem(String itemId, String mediaUrl, {String? beforeUrl}) async {
    try {
      await Supabase.instance.client.from('portfolio_items').delete().eq('id', itemId);
      await _deleteFileFromStorageFromUrl(mediaUrl);
      if (beforeUrl != null) {
        await _deleteFileFromStorageFromUrl(beforeUrl);
      }
    } catch (e) {
      debugPrint('Fel vid borttagning av item: $e');
    }
  }

  Future<void> _deleteFileFromStorageFromUrl(String url) async {
    try {
      debugPrint("🔍 Analyserar URL för radering: $url");
      final uri = Uri.parse(url);
      final pathSegments = uri.pathSegments.map((e) => Uri.decodeComponent(e)).toList();
      final bucketIndex = pathSegments.indexOf('portfolio-media');

      if (bucketIndex != -1 && bucketIndex + 1 < pathSegments.length) {
        final storagePath = pathSegments.sublist(bucketIndex + 1).join('/');
        debugPrint("🗑️ Försöker radera sökväg: $storagePath");

        final List<FileObject> result = await Supabase.instance.client.storage
            .from('portfolio-media')
            .remove([storagePath]);

        if (result.isNotEmpty) {
          debugPrint("✅ SUCCÉ: Filen raderades faktiskt från Storage!");
        } else {
          debugPrint("⚠️ VARNING: Kommandot kördes, men inga filer raderades.");
        }
      } else {
        debugPrint("❌ FEL: Kunde inte hitta bucket-namnet i URL:en.");
      }
    } catch (e) {
      debugPrint('❌ KRASCH vid radering av fil: $e');
    }
  }
}