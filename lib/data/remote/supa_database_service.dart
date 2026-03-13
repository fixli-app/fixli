// lib/data/remote/supa_database_service.dart

import 'package:supabase_flutter/supabase_flutter.dart';

class SupaDatabaseService {
  final _client = Supabase.instance.client;

  Future<void> createRequest({
    required String id,
    required String title,
    String? body,
    required String location,
    required String price,
    required String uploadedBy,
    String? imagePath,
    double? latitude,
    double? longitude,
    String? contactPreference,
    String? category,
    String? type,
    bool isEmergency = false,
  }) async {
    await _client.from('requests').insert({
      'id': id,
      'title': title,
      'body': body,
      'location': location,
      'price': price,
      'uploaded_by': uploadedBy,
      'image_path': imagePath,
      'latitude': latitude,
      'longitude': longitude,
      'contact_preference': contactPreference,
      'category': category,
      'type': type ?? 'seeking',
      'is_emergency': isEmergency,
    });
  }

  Future<List<Map<String, dynamic>>> getRequests() async {
    final response = await _client
        .from('requests')
        .select('*, profiles:uploaded_by (*)');
    return List<Map<String, dynamic>>.from(response);
  }

  Future<List<Map<String, dynamic>>> getRequestsWhereNotCompleted() async {
    final response = await _client
        .from('requests')
        .select('*, profiles:uploaded_by (*)')
        .not('status', 'eq', 'completed');
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> updateRequest({required String requestId, required Map<String, dynamic> data}) async {
    await _client.from('requests').update(data).eq('id', requestId);
  }

  Future<void> deleteRequest({required String requestId}) async {
    await _client.from('requests').delete().eq('id', requestId);
  }

  // ✅ UPPDATERAD: Tar emot videoUrl
  Future<void> createJobApplication({
    required String requestId,
    required String applicantId,
    required String message,
    String? videoUrl,
  }) async {
    await _client.from('job_applications').insert({
      'request_id': requestId,
      'applicant_id': applicantId,
      'message': message,
      'video_url': videoUrl,
    });
  }

  Future<List<Map<String, dynamic>>> getJobApplicationsForUser(String userId) async {
    final response = await _client
        .from('job_applications')
        .select()
        .eq('applicant_id', userId);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<List<Map<String, dynamic>>> getApplicantsForRequest(String requestId) async {
    final response = await _client
        .from('job_applications')
        .select('*, profiles:applicant_id (*)')
        .eq('request_id', requestId);
    return List<Map<String, dynamic>>.from(response);
  }

  // ✅ NY METOD: Hämta enbart video-URL:er för ett uppdrag (för städning)
  Future<List<String>> getApplicationVideos(String requestId) async {
    final response = await _client
        .from('job_applications')
        .select('video_url')
        .eq('request_id', requestId)
        .not('video_url', 'is', null);

    // Extrahera URL-strängar från listan av mappar
    return (response as List).map((e) => e['video_url'] as String).toList();
  }

  Future<void> acceptApplicant(int applicationId, String requestId) async {
    await _client.rpc('accept_applicant', params: {
      'p_application_id': applicationId,
      'p_request_id': requestId,
    });
  }

  Future<void> submitRating({
    required String requestId,
    required int ratingValue,
    String? comment,
    required String ratedUserId,
    required String raterUserId,
    List<String> imagePaths = const [],
  }) async {
    await _client.from('ratings').insert({
      'request_id': requestId,
      'rating_value': ratingValue,
      'comment': comment,
      'rated_user_id': ratedUserId,
      'rater_user_id': raterUserId,
      'image_paths': imagePaths,
    });
  }

  Future<List<Map<String, dynamic>>> getRatingsForUser(String userId) async {
    final response = await _client
        .from('ratings')
        .select('*, rater:rater_user_id (*), request:request_id (title)')
        .eq('rated_user_id', userId);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> submitAdRating({
    required String adId,
    required int ratingValue,
    required int qRating,
    required int tRating,
    required int cRating,
    required int expRating,
    String? comment,
    required String raterUserId,
    List<String> imagePaths = const [],
  }) async {
    await _client.from('ad_ratings').insert({
      'ad_id': adId,
      'rating_value': ratingValue,
      'comment': comment,
      'rater_user_id': raterUserId,
      'image_paths': imagePaths,
      'rating_quality': qRating,
      'rating_time': tRating,
      'rating_communication': cRating,
      'rating_total_exp': expRating,
    });
  }

  Future<List<Map<String, dynamic>>> getRatingsForAd(String adId) async {
    final response = await _client
        .from('ad_ratings')
        .select('*, rater:rater_user_id (*)')
        .eq('ad_id', adId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> deleteAdRating(int ratingId) async {
    await _client.from('ad_ratings').delete().eq('id', ratingId);
  }

  Future<List<Map<String, dynamic>>> getAds() async {
    final response = await _client.from('sponsored_ads').select();
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> createAd({required Map<String, dynamic> data}) async {
    await _client.from('sponsored_ads').insert(data);
  }

  Future<void> deleteAd(String adId) async {
    await _client.from('sponsored_ads').delete().eq('id', adId);
  }

  Future<List<Map<String, dynamic>>> getNewsArticles() async {
    final response = await _client.from('news_articles').select().order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> createNewsArticle({required Map<String, dynamic> data}) async {
    await _client.from('news_articles').insert(data);
  }

  Future<void> updateNewsArticle({required String articleId, required Map<String, dynamic> data}) async {
    await _client.from('news_articles').update(data).eq('id', articleId);
  }

  Future<void> deleteNewsArticle(String articleId) async {
    await _client.from('news_articles').delete().eq('id', articleId);
  }

  Future<List<Map<String, dynamic>>> getFixerJobs(String fixerId) async {
    final response = await _client
        .from('requests')
        .select('*, profiles:uploaded_by (*)')
        .eq('fixer_id', fixerId);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>?> getSubscription({required String userId}) async {
    final response = await _client
        .rpc('get_user_subscription', params: {'p_user_id': userId})
        .maybeSingle();
    return response;
  }

  Future<Map<String, dynamic>> saveSubscription({
    required String userId,
    required double latitude,
    required double longitude,
    required double radiusKm,
  }) async {
    final response = await _client
        .rpc('save_user_subscription', params: {
      'p_user_id': userId,
      'p_latitude': latitude,
      'p_longitude': longitude,
      'p_radius_km': radiusKm,
    })
        .single();
    return response;
  }

  Future<void> deleteSubscription({required String userId}) async {
    await _client.from('job_subscriptions').delete().eq('user_id', userId);
  }

  // --- KIRURGISKT TILLAGDA FORUM FUNKTIONER ---

  // ✅ UPPDATERAD: Stödjer excludePinned för Hemskärmen + Sortering
  Future<List<Map<String, dynamic>>> getForumThreads({
    String? category,
    String? searchQuery,
    bool excludePinned = false,
  }) async {
    var query = _client
        .from('forum_threads')
        .select('*, profiles:user_id (*), forum_likes!left(user_id), _count_replies:forum_replies(count)');

    if (category != null && category != 'Alla') {
      query = query.eq('category', category);
    }

    if (excludePinned) {
      query = query.eq('is_pinned', false);
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query.or('title.ilike.%$searchQuery%,content.ilike.%$searchQuery%');
    }

    final response = await query
        .order('is_pinned', ascending: false) // Nålade först
        .order('last_activity_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>> getThreadDetails(String threadId) async {
    final response = await _client
        .from('forum_threads')
        .select('*, profiles:user_id (*), forum_likes!left(user_id)')
        .eq('id', threadId)
        .single();
    return response;
  }

  Future<List<Map<String, dynamic>>> getThreadReplies(String threadId, {int page = 1, int pageSize = 20}) async {
    final start = (page - 1) * pageSize;
    final end = start + pageSize - 1;

    final response = await _client
        .from('forum_replies')
        .select('*, profiles:user_id (*), forum_likes!left(user_id)')
        .eq('thread_id', threadId)
        .order('created_at', ascending: true)
        .range(start, end);

    return List<Map<String, dynamic>>.from(response);
  }

  Future<int> getThreadReplyCount(String threadId) async {
    final response = await _client
        .from('forum_replies')
        .count(CountOption.exact)
        .eq('thread_id', threadId);
    return response;
  }

  Future<void> createForumThread({
    required String userId,
    required String category,
    required String title,
    required String content,
    List<String> imageUrls = const [],
  }) async {
    await _client.from('forum_threads').insert({
      'user_id': userId,
      'category': category,
      'title': title,
      'content': content,
      'image_urls': imageUrls,
    });
  }

  Future<void> createForumReply({
    required String threadId,
    required String userId,
    required String content,
    List<String> imageUrls = const [],
  }) async {
    await _client.from('forum_replies').insert({
      'thread_id': threadId,
      'user_id': userId,
      'content': content,
      'image_urls': imageUrls,
    });
  }

  Future<void> deleteForumThread(String threadId) async {
    await _client.from('forum_threads').delete().eq('id', threadId);
  }

  Future<void> deleteForumReply(String replyId) async {
    await _client.from('forum_replies').delete().eq('id', replyId);
  }

  Future<void> updateForumThread({required String threadId, required String title, required String content}) async {
    await _client.from('forum_threads').update({
      'title': title,
      'content': content,
    }).eq('id', threadId);
  }

  Future<void> updateThreadStatus({required String threadId, bool? isPinned, bool? isLocked}) async {
    final Map<String, dynamic> updates = {};
    if (isPinned != null) updates['is_pinned'] = isPinned;
    if (isLocked != null) updates['is_locked'] = isLocked;

    if (updates.isNotEmpty) {
      await _client.from('forum_threads').update(updates).eq('id', threadId);
    }
  }

  Future<void> updateForumReply({required String replyId, required String content}) async {
    await _client.from('forum_replies').update({
      'content': content,
    }).eq('id', replyId);
  }

  Future<void> toggleForumLike({required String userId, String? threadId, String? replyId}) async {
    var query = _client.from('forum_likes').select().eq('user_id', userId);

    if (threadId != null) {
      query = query.eq('thread_id', threadId);
    }
    if (replyId != null) {
      query = query.eq('reply_id', replyId);
    }

    final existing = await query.maybeSingle();

    if (existing != null) {
      await _client.from('forum_likes').delete().eq('id', existing['id']);
    } else {
      await _client.from('forum_likes').insert({
        'user_id': userId,
        'thread_id': threadId,
        'reply_id': replyId,
      });
    }
  }

  Future<void> reportForumContent({
    required String reporterId,
    required String reason,
    String? threadId,
    String? replyId,
  }) async {
    await _client.from('reports').insert({
      'reporter_id': reporterId,
      'reason': reason,
      'forum_thread_id': threadId,
      'forum_reply_id': replyId,
      'status': 'open',
    });
  }

  // --- APP BANNERS FUNKTIONER (✅ NYTT) ---

  // Hämta aktiva banners
  Future<List<Map<String, dynamic>>> getAppBanners() async {
    final now = DateTime.now().toIso8601String();
    final response = await _client
        .from('app_banners')
        .select()
        .eq('is_active', true)
        .gt('expires_at', now) // Hämtar bara de som INTE gått ut än
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  // Skapa en banner
  Future<void> createAppBanner({
    required String imageUrl,
    String? linkUrl,
    required int daysActive,
  }) async {
    final expiresAt = DateTime.now().add(Duration(days: daysActive)).toIso8601String();
    await _client.from('app_banners').insert({
      'image_url': imageUrl,
      'link_url': linkUrl,
      'expires_at': expiresAt,
      'is_active': true,
    });
  }

  // Ta bort banner (Radera eller sätta is_active=false)
  Future<void> deleteAppBanner(String id) async {
    await _client.from('app_banners').delete().eq('id', id);
  }
}