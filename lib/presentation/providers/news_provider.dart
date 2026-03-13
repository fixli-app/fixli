// lib/presentation/providers/news_provider.dart

import 'dart:async';
import 'dart:io';
import 'package:fixli_app/data/models/article_model.dart';
import 'package:fixli_app/data/repositories/news_repository.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NewsListNotifier extends StateNotifier<AsyncValue<List<ArticleModel>>> {
  final NewsRepository _newsRepository = locator<NewsRepository>();
  final Ref _ref;
  StreamSubscription? _articlesSubscription;

  NewsListNotifier(this._ref) : super(const AsyncValue.loading()) {
    _initialize();
  }

  Future<void> _initialize() async {
    await _newsRepository.syncNews();
    _startListeningToArticles();
  }

  void _startListeningToArticles() {
    _articlesSubscription?.cancel();
    _articlesSubscription = _newsRepository.watchAllArticles().listen(
          (articles) {
        state = AsyncValue.data(articles);
      },
      onError: (e, st) {
        state = AsyncValue.error(e, st);
      },
    );
  }

  Future<bool> createArticle({
    required String title,
    required String content,
    String? imageUrl,
    File? imageFile,
  }) async {
    final currentUser = _ref.read(authProvider).user;
    if (currentUser == null) return false;

    try {
      await _newsRepository.createArticle(
        title: title,
        content: content,
        authorId: currentUser.id,
        imageFile: imageFile,
      );
      await _newsRepository.syncNews();
      return true;
    } catch (e, st) {
      debugPrint("### FEL VID SKAPANDE AV NYHET: $e ###");
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> updateArticle({
    required String id,
    required String title,
    required String content,
    String? imageUrl,
    File? imageFile,
    bool deleteExistingImage = false,
  }) async {
    try {
      await _newsRepository.updateArticle(
        id: id,
        title: title,
        content: content,
        imageUrl: imageUrl,
        imageFile: imageFile,
        deleteExistingImage: deleteExistingImage,
      );
      await _newsRepository.syncNews();
      return true;
    } catch (e, st) {
      debugPrint("### FEL VID UPPDATERING AV NYHET: $e ###");
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<void> deleteArticle(String articleId) async {
    try {
      await _newsRepository.deleteArticle(articleId);
      await _newsRepository.syncNews();
    } catch (e, st) {
      debugPrint("### FEL VID RADERING AV NYHET: $e ###");
      state = AsyncValue.error(e, st);
    }
  }

  @override
  void dispose() {
    _articlesSubscription?.cancel();
    super.dispose();
  }
}

final newsListProvider = StateNotifierProvider<NewsListNotifier, AsyncValue<List<ArticleModel>>>((ref) {
  return NewsListNotifier(ref);
});

final singleArticleProvider = FutureProvider.autoDispose.family<ArticleModel?, String>((ref, articleId) async {
  final newsRepo = locator<NewsRepository>();
  // Säkerställ att listan är synkad innan vi försöker hämta en enskild artikel
  await ref.read(newsListProvider.notifier)._initialize();
  return newsRepo.getArticleById(articleId);
});