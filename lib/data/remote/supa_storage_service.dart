// lib/data/remote/supa_storage_service.dart

import 'dart:io';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart'; // För debugPrint

class SupaStorageService {
  final _client = Supabase.instance.client;

  String _makeFileName(File file, {String prefix = 'img'}) {
    final ext = p.extension(file.path);
    final ts = DateTime.now().millisecondsSinceEpoch;
    return '$prefix-$ts$ext';
  }

  String _publicUrl(String bucket, String path) {
    return _client.storage.from(bucket).getPublicUrl(path);
  }

  Future<String> uploadProfilePicture({required String uid, required File file}) async {
    final fileName = _makeFileName(file, prefix: 'profile');
    final path = '$uid/$fileName';
    final mime = lookupMimeType(file.path) ?? 'application/octet-stream';

    await _client.storage.from('profile-pictures').upload(
      path,
      file,
      fileOptions: FileOptions(contentType: mime, upsert: true),
    );

    return _publicUrl('profile-pictures', path);
  }

  Future<String> uploadRequestImage({required String uid, required File file}) async {
    final fileName = _makeFileName(file, prefix: 'request');
    final path = '$uid/$fileName';
    final mime = lookupMimeType(file.path) ?? 'application/octet-stream';

    await _client.storage.from('request-images').upload(
      path,
      file,
      fileOptions: FileOptions(contentType: mime, upsert: true),
    );

    return _publicUrl('request-images', path);
  }

  Future<String> uploadAdLogo({required File file}) async {
    final fileName = _makeFileName(file, prefix: 'adlogo');
    final path = fileName;
    final mime = lookupMimeType(file.path) ?? 'application/octet-stream';

    await _client.storage.from('ad-logos').upload(
      path,
      file,
      fileOptions: FileOptions(contentType: mime, upsert: true),
    );

    return _publicUrl('ad-logos', path);
  }

  Future<String> uploadNewsImage({required File file}) async {
    final fileName = _makeFileName(file, prefix: 'news');
    final path = fileName;
    final mime = lookupMimeType(file.path) ?? 'application/octet-stream';

    await _client.storage.from('news-images').upload(
      path,
      file,
      fileOptions: FileOptions(contentType: mime, upsert: true),
    );

    return _publicUrl('news-images', path);
  }

  Future<String> uploadReportImage({required String uid, required File file}) async {
    final fileName = _makeFileName(file, prefix: 'proof');
    final path = '$uid/$fileName';
    final mime = lookupMimeType(file.path) ?? 'application/octet-stream';

    await _client.storage.from('report_images').upload(
      path,
      file,
      fileOptions: FileOptions(contentType: mime, upsert: true),
    );

    return _publicUrl('report_images', path);
  }

  // ✅ KIRURGISK TILLÄGG: Ladda upp forumbild ELLER video
  Future<String> uploadForumImage({required String uid, required File file}) async {
    final mime = lookupMimeType(file.path);
    final isVideo = mime?.startsWith('video') ?? false;
    final prefix = isVideo ? 'forum_vid' : 'forum_img';
    final fileName = _makeFileName(file, prefix: prefix);
    final path = '$uid/$fileName';
    final contentType = mime ?? (isVideo ? 'video/mp4' : 'application/octet-stream');

    await _client.storage.from('forum_images').upload(
      path,
      file,
      fileOptions: FileOptions(contentType: contentType, upsert: true),
    );

    return _publicUrl('forum_images', path);
  }

  // ✅ KIRURGISK TILLÄGG: Radera forumbild
  Future<void> deleteForumImage(String publicUrl) async {
    try {
      final uri = Uri.parse(publicUrl);
      final pathSegments = uri.pathSegments;
      int bucketIndex = pathSegments.indexOf('forum_images');
      if (bucketIndex != -1 && bucketIndex < pathSegments.length - 1) {
        final path = pathSegments.sublist(bucketIndex + 1).join('/');
        await _client.storage.from('forum_images').remove([path]);
      }
    } catch (e) {
      debugPrint('Fel vid radering av forumbild: $e');
    }
  }

  // ✅ Ladda upp ansökningsvideo
  Future<String> uploadApplicationVideo({required String uid, required File file}) async {
    final fileName = _makeFileName(file, prefix: 'app_vid');
    final path = '$uid/$fileName';
    final mime = lookupMimeType(file.path) ?? 'video/mp4';

    await _client.storage.from('application_videos').upload(
      path,
      file,
      fileOptions: FileOptions(contentType: mime, upsert: true),
    );

    return _publicUrl('application_videos', path);
  }

  // ✅ Ladda upp avtalsvideo
  Future<String> uploadContractVideo({required String uid, required File file}) async {
    final fileName = _makeFileName(file, prefix: 'contract');
    final path = '$uid/$fileName';
    final mime = lookupMimeType(file.path) ?? 'video/mp4';

    await _client.storage.from('contract_videos').upload(
      path,
      file,
      fileOptions: FileOptions(contentType: mime, upsert: true),
    );

    return _publicUrl('contract_videos', path);
  }

  // ✅ Metod för att radera videos från rätt bucket
  Future<void> deleteVideoFromUrl(String publicUrl) async {
    try {
      final uri = Uri.parse(publicUrl);
      final pathSegments = uri.pathSegments.map((e) => Uri.decodeComponent(e)).toList();

      String? bucket;
      if (pathSegments.contains('application_videos')) {
        bucket = 'application_videos';
      } else if (pathSegments.contains('contract_videos')) {
        bucket = 'contract_videos';
      }

      if (bucket != null) {
        final bucketIndex = pathSegments.indexOf(bucket);
        if (bucketIndex != -1 && bucketIndex < pathSegments.length - 1) {
          final storagePath = pathSegments.sublist(bucketIndex + 1).join('/');
          debugPrint('🗑️ Försöker radera video från $bucket: $storagePath');
          await _client.storage.from(bucket).remove([storagePath]);
        }
      }
    } catch (e) {
      debugPrint('⚠️ Kunde inte radera video: $e');
    }
  }

  Future<void> deleteRequestImage(String publicUrl) async {
    try {
      final uri = Uri.parse(publicUrl);
      final pathSegments = uri.pathSegments.map((e) => Uri.decodeComponent(e)).toList();
      if (pathSegments.length >= 2) {
        final path = pathSegments.sublist(pathSegments.length - 2).join('/');
        await _client.storage.from('request-images').remove([path]);
      }
    } catch (e) {
      debugPrint('Fel vid radering av bild: $e');
    }
  }

  Future<void> deleteAdLogo(String publicUrl) async {
    try {
      final path = Uri.parse(publicUrl).pathSegments.last;
      await _client.storage.from('ad-logos').remove([path]);
    } catch (_) {}
  }

  Future<void> deleteNewsImage(String publicUrl) async {
    try {
      final path = Uri.parse(publicUrl).pathSegments.last;
      await _client.storage.from('news-images').remove([path]);
    } catch (_) {}
  }

  Future<void> deleteReportImage(String publicUrl) async {
    try {
      final uri = Uri.parse(publicUrl);
      final pathSegments = uri.pathSegments;
      int bucketIndex = pathSegments.indexOf('report_images');
      if (bucketIndex != -1 && bucketIndex < pathSegments.length - 1) {
        final path = pathSegments.sublist(bucketIndex + 1).join('/');
        await _client.storage.from('report_images').remove([path]);
      }
    } catch (e) {
      debugPrint('Fel vid radering av rapportbild: $e');
    }
  }

  // ✅ NYTT: Ladda upp banner-bild
  Future<String> uploadBannerImage({required File file}) async {
    final fileName = _makeFileName(file, prefix: 'banner');
    final mime = lookupMimeType(file.path) ?? 'application/octet-stream';

    await _client.storage.from('banners').upload(
      fileName, // Vi lägger dem direkt i roten på bucketen 'banners'
      file,
      fileOptions: FileOptions(contentType: mime, upsert: true),
    );

    return _publicUrl('banners', fileName);
  }

  // ✅ NYTT: Radera banner-bild
  Future<void> deleteBannerImage(String publicUrl) async {
    try {
      final uri = Uri.parse(publicUrl);
      final path = uri.pathSegments.last; // Banners ligger i roten, så bara filnamnet behövs
      await _client.storage.from('banners').remove([path]);
    } catch (e) {
      debugPrint('Fel vid radering av bannerbild: $e');
    }
  }
}