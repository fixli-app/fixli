// lib/data/repositories/forum_repository.dart

import 'dart:io';
import 'package:fixli_app/data/remote/supa_database_service.dart';
import 'package:fixli_app/data/remote/supa_storage_service.dart';

class ForumRepository {
  final SupaDatabaseService _db;
  final SupaStorageService _storage;

  ForumRepository(this._db, this._storage);

  // ✅ UPPDATERAD: Exclude pinned support
  Future<List<Map<String, dynamic>>> getThreads({String? category, String? searchQuery, bool excludePinned = false}) {
    return _db.getForumThreads(category: category, searchQuery: searchQuery, excludePinned: excludePinned);
  }

  Future<Map<String, dynamic>> getThreadDetails(String threadId) {
    return _db.getThreadDetails(threadId);
  }

  // ✅ UPPDATERAD: Paginering
  Future<List<Map<String, dynamic>>> getThreadReplies(String threadId, {int page = 1, int pageSize = 20}) {
    return _db.getThreadReplies(threadId, page: page, pageSize: pageSize);
  }

  // ✅ NY: Hämta antal svar
  Future<int> getThreadReplyCount(String threadId) {
    return _db.getThreadReplyCount(threadId);
  }

  Future<void> createThread({
    required String userId,
    required String category,
    required String title,
    required String content,
    List<File> images = const [],
  }) async {
    List<String> imageUrls = [];
    // Ladda upp alla bilder (eller videos)
    for (var file in images) {
      final url = await _storage.uploadForumImage(uid: userId, file: file);
      imageUrls.add(url);
    }

    await _db.createForumThread(
      userId: userId,
      category: category,
      title: title,
      content: content,
      imageUrls: imageUrls,
    );
  }

  Future<void> createReply({
    required String threadId,
    required String userId,
    required String content,
    List<File> images = const [],
  }) async {
    List<String> imageUrls = [];
    for (var file in images) {
      final url = await _storage.uploadForumImage(uid: userId, file: file);
      imageUrls.add(url);
    }

    await _db.createForumReply(
      threadId: threadId,
      userId: userId,
      content: content,
      imageUrls: imageUrls,
    );
  }

  // ✅ KIRURGISKT TILLAGD: Uppdatera tråd
  Future<void> updateThread({required String threadId, required String title, required String content}) async {
    await _db.updateForumThread(threadId: threadId, title: title, content: content);
  }

  // ✅ NY: Admin funktioner för lock/pin
  Future<void> updateThreadStatus({required String threadId, bool? isPinned, bool? isLocked}) async {
    await _db.updateThreadStatus(threadId: threadId, isPinned: isPinned, isLocked: isLocked);
  }

  // ✅ KIRURGISKT TILLAGD: Uppdatera svar
  Future<void> updateReply({required String replyId, required String content}) async {
    await _db.updateForumReply(replyId: replyId, content: content);
  }

  Future<void> toggleLike({required String userId, String? threadId, String? replyId}) async {
    await _db.toggleForumLike(userId: userId, threadId: threadId, replyId: replyId);
  }

  Future<void> deleteThread(String threadId, List<dynamic> imageUrls) async {
    // Städa bilder först
    for (var url in imageUrls) {
      await _storage.deleteForumImage(url.toString());
    }
    await _db.deleteForumThread(threadId);
  }

  Future<void> deleteReply(String replyId, List<dynamic> imageUrls) async {
    for (var url in imageUrls) {
      await _storage.deleteForumImage(url.toString());
    }
    await _db.deleteForumReply(replyId);
  }

  Future<void> reportContent({required String reporterId, required String reason, String? threadId, String? replyId}) async {
    await _db.reportForumContent(reporterId: reporterId, reason: reason, threadId: threadId, replyId: replyId);
  }
}