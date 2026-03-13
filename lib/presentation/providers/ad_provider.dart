// lib/presentation/providers/ad_provider.dart

import 'dart:async';
import 'dart:io';
import 'package:fixli_app/data/datasources/app_database.dart';
import 'package:fixli_app/data/repositories/ad_repository.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:haversine_distance/haversine_distance.dart';

class AdListNotifier extends StateNotifier<AsyncValue<List<Ad>>> {
  final AdRepository _adRepository = locator<AdRepository>();
  final Ref _ref;

  AdListNotifier(this._ref) : super(const AsyncValue.loading()) {
    fetchAds();
  }

  Future<void> fetchAds() async {
    state = const AsyncValue.loading();
    try {
      final ads = await _adRepository.getActiveAds();
      state = AsyncValue.data(ads);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // ✅ UPPDATERAD: Tar emot prenumerationsval
  Future<bool> addAd({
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
    try {
      await _adRepository.createAd(
        title: title,
        body: body,
        city: city,
        category: category,
        userId: userId,
        ownerEmail: ownerEmail,
        orgNumber: orgNumber,
        email: email,
        phone: phone,
        website: website,
        latitude: latitude,
        longitude: longitude,
        logoFile: logoFile,
        // ✅ SKICKA VIDARE TILL REPO
        subscribeToJobs: subscribeToJobs,
        notificationRadiusKm: notificationRadiusKm,
      );
      return true;
    } catch (e) {
      debugPrint("### FEL VID SKAPANDE AV ANNONS: $e ###");
      return false;
    }
  }

  Future<void> deleteAd(String adId) async {
    try {
      await _adRepository.deleteAd(adId);
      await fetchAds();
    } catch (e) {
      debugPrint("### FEL VID RADERING AV ANNONS: $e ###");
    }
  }
}

final adListProvider = StateNotifierProvider<AdListNotifier, AsyncValue<List<Ad>>>((ref) {
  return AdListNotifier(ref);
});

// ... RESTEN AV FILEN ÄR SAMMA SOM FÖRUT ...
// (Här kommer providers för admin, filter, likes etc.
// Klistra in allt från din tidigare ad_provider.dart under denna rad om du ersätter hela filen)

final pendingAdsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final repo = locator<AdRepository>();
  return await repo.getPendingAds();
});

final adminAdActionsProvider = Provider((ref) => AdminAdActions(locator<AdRepository>()));

class AdminAdActions {
  final AdRepository _repo;
  AdminAdActions(this._repo);

  Future<void> approve(String adId, String adminId) async {
    await _repo.approveAd(adId, adminId);
  }

  Future<void> reject(String adId) async {
    await _repo.rejectAd(adId);
  }
}

final adProjectsProvider = FutureProvider.family.autoDispose<List<Map<String, dynamic>>, String>((ref, adId) async {
  final repo = locator<AdRepository>();
  return await repo.getPortfolioProjects(adId);
});

final projectItemsProvider = FutureProvider.family.autoDispose<List<Map<String, dynamic>>, String>((ref, projectId) async {
  final repo = locator<AdRepository>();
  return await repo.getProjectItems(projectId);
});

final adSearchQueryProvider = StateProvider.autoDispose<String>((ref) => '');
final adCityFilterProvider = StateProvider.autoDispose<String>((ref) => 'Alla');
final adCategoryFilterProvider = StateProvider.autoDispose<String>((ref) => 'Alla');
final showAdListProvider = StateProvider.autoDispose<bool>((ref) => false);

final adRadiusCenterProvider = StateProvider.autoDispose<LatLng?>((ref) => null);
final adRadiusDistanceProvider = StateProvider.autoDispose<double>((ref) => 10.0);

final adUniqueCitiesProvider = Provider.autoDispose<List<String>>((ref) {
  final allAds = ref.watch(adListProvider);
  return allAds.when(
    data: (ads) {
      final cities = ads.map((ad) => ad.city).toSet().toList();
      cities.sort();
      return ['Alla', ...cities];
    },
    loading: () => ['Alla'],
    error: (e, st) => ['Alla'],
  );
});

final filteredAdsProvider = FutureProvider.autoDispose<List<Ad>>((ref) async {
  final allAdsAsync = ref.watch(adListProvider);
  final searchQuery = ref.watch(adSearchQueryProvider);

  return allAdsAsync.when(
      data: (ads) async {
        if (searchQuery.isNotEmpty) {
          await Future.delayed(const Duration(milliseconds: 300));
        }

        final selectedCity = ref.watch(adCityFilterProvider);
        final selectedCategory = ref.watch(adCategoryFilterProvider);
        final radiusCenter = ref.watch(adRadiusCenterProvider);
        final radiusDistance = ref.watch(adRadiusDistanceProvider);

        final filtered = ads.where((ad) {
          final query = searchQuery.toLowerCase();
          final searchMatch = query.isEmpty ||
              ad.title.toLowerCase().contains(query) ||
              ad.body.toLowerCase().contains(query) ||
              ad.city.toLowerCase().contains(query);

          if (!searchMatch) return false;

          final categoryMatch = selectedCategory == 'Alla' || ad.category == selectedCategory;
          if (!categoryMatch) return false;

          final isRadiusFilterActive = radiusCenter != null;

          if (isRadiusFilterActive) {
            if (ad.latitude != null && ad.longitude != null) {
              final start = Location(radiusCenter.latitude, radiusCenter.longitude);
              final end = Location(ad.latitude!, ad.longitude!);
              final distanceInKm = HaversineDistance().haversine(start, end, Unit.KM);
              return distanceInKm <= radiusDistance;
            }
            return false;
          } else {
            return selectedCity == 'Alla' || ad.city == selectedCity;
          }
        }).toList();

        return filtered;
      },
      loading: () async {
        return Completer<List<Ad>>().future;
      },
      error: (e, st) async {
        throw e;
      }
  );
});

final adsByCategoryProvider = Provider.family.autoDispose<AsyncValue<List<Ad>>, String>((ref, categoryName) {
  final allAdsAsync = ref.watch(adListProvider);
  final searchQuery = ref.watch(adSearchQueryProvider).toLowerCase();
  final radiusCenter = ref.watch(adRadiusCenterProvider);
  final radiusDistance = ref.watch(adRadiusDistanceProvider);

  return allAdsAsync.whenData((allAds) {
    return allAds.where((ad) {
      if (ad.category != categoryName) return false;

      if (searchQuery.isNotEmpty) {
        final matchesSearch = ad.title.toLowerCase().contains(searchQuery) ||
            ad.body.toLowerCase().contains(searchQuery) ||
            ad.city.toLowerCase().contains(searchQuery);
        if (!matchesSearch) return false;
      }

      if (radiusCenter != null) {
        if (ad.latitude != null && ad.longitude != null) {
          final start = Location(radiusCenter.latitude, radiusCenter.longitude);
          final end = Location(ad.latitude!, ad.longitude!);
          final distanceInKm = HaversineDistance().haversine(start, end, Unit.KM);
          return distanceInKm <= radiusDistance;
        }
        return false;
      }

      return true;
    }).toList();
  });
});

class AdLikeState {
  final int count;
  final bool isLiked;
  const AdLikeState({required this.count, required this.isLiked});
}

final adLikesProvider = StateNotifierProvider.family.autoDispose<AdLikesNotifier, AsyncValue<AdLikeState>, String>((ref, adId) {
  return AdLikesNotifier(ref, adId);
});

class AdLikesNotifier extends StateNotifier<AsyncValue<AdLikeState>> {
  final Ref _ref;
  final String _adId;
  final AdRepository _repo = locator<AdRepository>();

  AdLikesNotifier(this._ref, this._adId) : super(const AsyncValue.loading()) {
    _init();
  }

  Future<void> _init() async {
    try {
      final count = await _repo.getLikeCount(_adId);
      final user = _ref.read(authProvider).user;
      bool liked = false;
      if (user != null) {
        liked = await _repo.hasUserLiked(_adId, user.id);
      }
      state = AsyncValue.data(AdLikeState(count: count, isLiked: liked));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleLike() async {
    final currentState = state.asData?.value;
    if (currentState == null) return;

    final user = _ref.read(authProvider).user;
    if (user == null) return;

    final newLikedStatus = !currentState.isLiked;
    final newCount = newLikedStatus ? currentState.count + 1 : currentState.count - 1;

    state = AsyncValue.data(AdLikeState(count: newCount, isLiked: newLikedStatus));

    try {
      await _repo.toggleLike(_adId, user.id);
    } catch (e) {
      state = AsyncValue.data(currentState);
    }
  }
}