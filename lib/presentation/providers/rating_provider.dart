import 'package:fixli_app/data/models/user_model.dart';
import 'package:fixli_app/data/repositories/auth_repository.dart';
import 'package:fixli_app/data/repositories/rating_repository.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PublicUserProfile {
  final UserModel user;
  final AverageRating averageRating;
  final List<RatingDetails> allRatings;

  PublicUserProfile({
    required this.user,
    required this.averageRating,
    required this.allRatings,
  });
}

class UserRatingProfile {
  final AverageRating averageRating;
  final List<RatingDetails> allRatings;

  UserRatingProfile({required this.averageRating, required this.allRatings});
}

final publicUserProfileProvider = FutureProvider.autoDispose.family<PublicUserProfile, String>((ref, userId) async {
  final ratingRepository = locator<RatingRepository>();
  final authRepository = locator<AuthRepository>();

  // ✅ KIRURGISK FIX: Kolla lokalt först, hämta remote om det behövs
  final user = await authRepository.getLocalUserById(userId) ??
      await authRepository.getRemoteUserById(userId);

  if (user == null) {
    throw Exception('Användaren kunde inte hittas');
  }

  final averageFuture = ratingRepository.getAverageRatingForUser(userId);
  final allRatingsFuture = ratingRepository.getRatingsForUser(userId);

  final results = await Future.wait([averageFuture, allRatingsFuture]);

  final averageRating = results[0] as AverageRating;
  final allRatings = results[1] as List<RatingDetails>;

  return PublicUserProfile(
    user: user,
    averageRating: averageRating,
    allRatings: allRatings,
  );
});

final userRatingProvider = FutureProvider.autoDispose.family<UserRatingProfile, String>((ref, userId) async {
  final ratingRepository = locator<RatingRepository>();
  final averageFuture = ratingRepository.getAverageRatingForUser(userId);
  final allRatingsFuture = ratingRepository.getRatingsForUser(userId);
  final results = await Future.wait([averageFuture, allRatingsFuture]);
  final averageRating = results[0] as AverageRating;
  final allRatings = results[1] as List<RatingDetails>;
  return UserRatingProfile(averageRating: averageRating, allRatings: allRatings);
});

final hasRatedProvider = FutureProvider.autoDispose.family<bool, String>((ref, requestId) {
  final raterId = ref.watch(authProvider).user?.id;
  if (raterId == null) return true;

  final ratingRepository = locator<RatingRepository>();
  return ratingRepository.hasUserRatedRequest(requestId: requestId, raterUserId: raterId);
});

// ✅ NYA PROVIDERS FÖR ANNONSER (ADS)

final adAverageRatingProvider = FutureProvider.autoDispose.family<AverageRating, String>((ref, adId) async {
  final repo = locator<RatingRepository>();
  return repo.getAverageRatingForAd(adId);
});

final adReviewsListProvider = FutureProvider.autoDispose.family<List<AdRatingDetails>, String>((ref, adId) async {
  final repo = locator<RatingRepository>();
  return repo.getRatingsForAd(adId);
});