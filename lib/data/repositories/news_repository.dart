// lib/data/repositories/news_repository.dart

import 'dart:io';
import 'package:drift/drift.dart';
import 'package:fixli_app/data/datasources/app_database.dart' as db;
import 'package:fixli_app/data/models/article_model.dart';
import 'package:fixli_app/data/remote/supa_database_service.dart';
import 'package:fixli_app/data/remote/supa_storage_service.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

class NewsRepository {
  final db.AppDatabase _db;
  final SupaDatabaseService _supaDatabase;
  final SupaStorageService _supaStorage;

  NewsRepository(this._db, this._supaDatabase, this._supaStorage);

  Future<void> syncNews() async {
    debugPrint("[NewsRepository] Synkroniserar nyheter från Supabase...");
    try {
      final remoteArticles = await _supaDatabase.getNewsArticles();
      await _db.newsArticles.deleteAll();

      for (final articleMap in remoteArticles) {
        final companion = db.NewsArticlesCompanion.insert(
          id: articleMap['id'],
          title: articleMap['title'],
          content: articleMap['content'],
          imageUrl: Value(articleMap['image_url']),
          authorId: articleMap['author_id'],
          createdAt: DateTime.parse(articleMap['created_at']),
          updatedAt: articleMap['updated_at'] != null ? Value(DateTime.parse(articleMap['updated_at'])) : const Value.absent(),
        );
        await _db.into(_db.newsArticles).insertOnConflictUpdate(companion);
      }
      debugPrint("[NewsRepository] Synkronisering av nyheter klar.");
    } catch(e) {
      debugPrint("[NewsRepository] Fel vid synk av nyheter: $e");
    }
  }

  Stream<List<ArticleModel>> watchAllArticles() {
    return (_db.select(_db.newsArticles)
      ..orderBy([(n) => OrderingTerm(expression: n.createdAt, mode: OrderingMode.desc)]))
        .watch()
        .map((listOfNewsArticles) =>
        listOfNewsArticles.map((article) => ArticleModel.fromDrift(article)).toList());
  }

  Future<ArticleModel?> getArticleById(String id) async {
    final newsArticle = await (_db.select(_db.newsArticles)..where((n) => n.id.equals(id))).getSingleOrNull();
    return newsArticle != null ? ArticleModel.fromDrift(newsArticle) : null;
  }

  Future<void> createArticle({
    required String title,
    required String content,
    required String authorId,
    String? authorName, // Inte nödvändig för Supabase-anropet
    String? imageUrl,   // Inte nödvändig, vi använder imageFile
    File? imageFile,
  }) async {
    final newArticleId = const Uuid().v4();
    String? publicImageUrl;

    if (imageFile != null) {
      publicImageUrl = await _supaStorage.uploadNewsImage(file: imageFile);
    }

    final now = DateTime.now();
    final articleData = {
      'id': newArticleId,
      'title': title,
      'content': content,
      'author_id': authorId,
      'image_url': publicImageUrl,
      'created_at': now.toIso8601String(),
      'updated_at': now.toIso8601String(),
    };

    await _supaDatabase.createNewsArticle(data: articleData);
  }

  Future<void> updateArticle({
    required String id,
    required String title,
    required String content,
    String? imageUrl,
    File? imageFile,
    bool deleteExistingImage = false,
  }) async {
    String? publicImageUrl = imageUrl;

    if (deleteExistingImage && imageUrl != null && imageUrl.startsWith('http')) {
      await _supaStorage.deleteNewsImage(imageUrl);
      publicImageUrl = null;
    } else if (imageFile != null) {
      if (imageUrl != null && imageUrl.startsWith('http')) {
        await _supaStorage.deleteNewsImage(imageUrl);
      }
      publicImageUrl = await _supaStorage.uploadNewsImage(file: imageFile);
    }

    final updates = {
      'title': title,
      'content': content,
      'image_url': publicImageUrl,
      'updated_at': DateTime.now().toIso8601String(),
    };

    await _supaDatabase.updateNewsArticle(articleId: id, data: updates);
  }

  Future<void> deleteArticle(String id) async {
    final articleToDelete = await getArticleById(id);

    await _supaDatabase.deleteNewsArticle(id);

    if (articleToDelete?.imageUrl != null && articleToDelete!.imageUrl!.startsWith('http')) {
      await _supaStorage.deleteNewsImage(articleToDelete.imageUrl!);
    }
  }
}