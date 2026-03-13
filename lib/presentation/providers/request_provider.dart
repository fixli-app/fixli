// lib/presentation/providers/request_provider.dart

import 'dart:async';
import 'dart:io';
import 'package:fixli_app/data/repositories/job_application_repository.dart';
import 'package:fixli_app/data/repositories/request_repository.dart';
import 'package:fixli_app/presentation/providers/ad_provider.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:haversine_distance/haversine_distance.dart';

const List<String> requestCategories = [
  'Djur & Gårdshjälp',
  'El & Installation',
  'Event & Festhjälp',
  'Flytt, Transport & Leverans',
  'Fordon, Maskin & Reparation',
  'Glas & Fönster',
  'IT-support & Teknikhjälp',
  'Lås & Säkerhet',
  'Läxhjälp & Lektioner',
  'Marknadsföring & Sociala Medier',
  'Montering & Ihopsättning',
  'Måleri, Tapetsering & Textil',
  'Rörmokeri & VVS',
  'Sanering & Skadedjur',
  'Snickeri & Bygg',
  'Städ & Hemvård',
  'Trädgård & Utemiljö',
  'Diverse & Övriga tjänster'
];

class RequestListNotifier extends StateNotifier<AsyncValue<List<RequestWithUser>>> {
  final RequestRepository _requestRepository = locator<RequestRepository>();
  final Ref _ref;
  RequestListNotifier(this._ref) : super(const AsyncValue.loading()) {
    fetchRequests();
  }

  Future<void> fetchRequests() async {
    state = const AsyncValue.loading();
    try {
      final requests = await _requestRepository.getActiveRequests();
      state = AsyncValue.data(requests);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> addRequest({
    required String title,
    required String location,
    required String time,
    required String price,
    required String userId,
    String? body,
    String? contactPreference,
    File? imageFile,
    double? latitude,
    double? longitude,
    String? category,
    String? type,
    bool isEmergency = false,
  }) async {
    try {
      await _requestRepository.createRequest(
        title: title,
        location: location,
        time: time,
        price: price,
        userId: userId,
        body: body,
        contactPreference: contactPreference,
        imageFile: imageFile,
        latitude: latitude,
        longitude: longitude,
        category: category,
        type: type,
        isEmergency: isEmergency,
      );

      await fetchRequests();

      return true;
    } catch (e, st) {
      debugPrint("### FEL UPPTÄCKT I addRequest Provider ###");
      debugPrint("Fel: $e");
      debugPrint("Stack Trace: $st");
      debugPrint("#########################################");
      return false;
    }
  }

  Future<bool> updateRequest({
    required String requestId,
    required String title,
    required String body,
    required String location,
    required String price,
    required String contactPreference,
  }) async {
    try {
      await _requestRepository.updateRequest(
        requestId: requestId,
        title: title,
        body: body,
        location: location,
        price: price,
        contactPreference: contactPreference,
      );
      await fetchRequests();
      return true;
    } catch (e) {
      return false;
    }
  }
}

final requestListProvider =
StateNotifierProvider<RequestListNotifier, AsyncValue<List<RequestWithUser>>>(
        (ref) {
      return RequestListNotifier(ref);
    });

final latestRequestsProvider = Provider.autoDispose<AsyncValue<List<RequestWithUser>>>((ref) {
  final allRequestsAsync = ref.watch(requestListProvider);
  return allRequestsAsync.whenData(
        (requests) => requests.take(5).toList(),
  );
});

final myRequestsProvider = FutureProvider.autoDispose<List<RequestWithUser>>((ref) {
  final authState = ref.watch(authProvider);
  final userId = authState.user?.id;
  if (userId != null) {
    final requestRepository = locator<RequestRepository>();
    return requestRepository.getRequestsForUser(userId);
  } else {
    return <RequestWithUser>[];
  }
});

final searchQueryProvider = StateProvider.autoDispose<String>((ref) => '');
final cityFilterProvider = StateProvider.autoDispose<String>((ref) => 'Alla');
final requestCategoryFilterProvider = StateProvider.autoDispose<String>((ref) => 'Alla');
final radiusCenterProvider = StateProvider.autoDispose<LatLng?>((ref) => null);
final radiusDistanceProvider = StateProvider.autoDispose<double>((ref) => 10.0);
final isEmergencyFilterProvider = StateProvider.autoDispose<bool>((ref) => false);

final uniqueCitiesProvider = Provider.autoDispose<List<String>>((ref) {
  final allRequests = ref.watch(requestListProvider);
  return allRequests.when(
    data: (requests) {
      final cities = requests.map((r) => r.request.location).toSet().toList();
      cities.sort();
      return ['Alla', ...cities];
    },
    loading: () => ['Alla'],
    error: (e, st) => ['Alla'],
  );
});

final filteredRequestsProvider = FutureProvider.autoDispose<List<RequestWithUser>>((ref) async {

  final allRequestsAsync = ref.watch(requestListProvider);
  final searchQuery = ref.watch(searchQueryProvider);

  return allRequestsAsync.when(
      data: (requests) async {

        if (searchQuery.isNotEmpty) {
          await Future.delayed(const Duration(milliseconds: 300));
        }

        final selectedCity = ref.watch(cityFilterProvider);
        final selectedCategory = ref.watch(requestCategoryFilterProvider);
        final radiusCenter = ref.watch(radiusCenterProvider);
        final radiusDistance = ref.watch(radiusDistanceProvider);
        final isEmergencyFilter = ref.watch(isEmergencyFilterProvider);

        final filteredList = requests.where((requestWithUser) {
          final request = requestWithUser.request;
          final user = requestWithUser.user;

          if (request.status == 'archived') return false;

          if (isEmergencyFilter) {
            if (!request.isEmergency) return false;
          }

          if (selectedCategory != 'Alla') {
            if (request.category == null || request.category != selectedCategory) {
              return false;
            }
          }

          final query = searchQuery.toLowerCase();
          final searchMatch = query.isEmpty ||
              request.title.toLowerCase().contains(query) ||
              (request.body?.toLowerCase().contains(query) ?? false) ||
              request.location.toLowerCase().contains(query) ||
              request.price.toLowerCase().contains(query) ||
              user.name.toLowerCase().contains(query);

          if (!searchMatch) return false;

          final isRadiusFilterActive = radiusCenter != null;
          final isCityFilterActive = selectedCity != 'Alla';

          if (!isRadiusFilterActive && !isCityFilterActive) return true;

          if (isRadiusFilterActive && request.latitude != null && request.longitude != null) {
            final start = Location(radiusCenter.latitude, radiusCenter.longitude);
            final end = Location(request.latitude!, request.longitude!);
            final distanceInKm = HaversineDistance().haversine(start, end, Unit.KM);
            return distanceInKm <= radiusDistance;
          }

          if (isCityFilterActive) {
            return request.location.contains(selectedCity);
          }

          return true;
        }).toList();

        return filteredList;
      },
      loading: () async {
        return Completer<List<RequestWithUser>>().future;
      },
      error: (e, st) async {
        throw e;
      }
  );
});

final userRequestsProvider =
FutureProvider.autoDispose.family<List<RequestWithUser>, String>((ref, userId) {
  final requestRepository = locator<RequestRepository>();
  return requestRepository.getRequestsForUser(userId);
});

final myApplicationsProvider = FutureProvider.autoDispose<List<RequestWithUser>>((ref) async {
  final authState = ref.watch(authProvider);
  final userId = authState.user?.id;
  if (userId != null) {
    final requestRepository = locator<RequestRepository>();
    final jobAppRepo = locator<JobApplicationRepository>();

    await jobAppRepo.syncMyApplications(userId);

    return requestRepository.getMyApplications(userId);
  } else {
    return [];
  }
});

final myFixerJobsProvider = FutureProvider.autoDispose<List<RequestWithUser>>((ref) async {
  final authState = ref.watch(authProvider);
  final userId = authState.user?.id;
  if (userId != null) {
    final requestRepository = locator<RequestRepository>();
    await requestRepository.syncMyFixerJobs(userId);
    return requestRepository.getMyFixerJobs(userId);
  } else {
    return [];
  }
});

class MappableItem {
  final String id;
  final String title;
  final LatLng position;
  final bool isSponsored;

  MappableItem({
    required this.id,
    required this.title,
    required this.position,
    this.isSponsored = false,
  });
}

final mappableItemsProvider = Provider.autoDispose<List<MappableItem>>((ref) {
  final allRequests = ref.watch(requestListProvider).asData?.value ?? [];
  final allAds = ref.watch(adListProvider).asData?.value ?? [];

  final List<MappableItem> items = [];

  for (final req in allRequests) {
    if (req.request.latitude != null && req.request.longitude != null) {
      items.add(MappableItem(
        id: req.request.id,
        title: req.request.title,
        position: LatLng(req.request.latitude!, req.request.longitude!),
      ));
    }
  }

  for (final ad in allAds) {
    if (ad.latitude != null && ad.longitude != null) {
      items.add(MappableItem(
        id: ad.id,
        title: ad.title,
        position: LatLng(ad.latitude!, ad.longitude!),
        isSponsored: true,
      ));
    }
  }

  return items;
});

// Hämta ett enskilt uppdrag baserat på ID
final requestByIdProvider = FutureProvider.family.autoDispose<RequestWithUser?, String>((ref, requestId) async {
  final repo = locator<RequestRepository>();
  return repo.getRequestById(requestId);
});

// ✅ NY PROVIDER: Hämtar alla rapporter för Admin-vyn
final adminReportsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final repo = locator<RequestRepository>();
  return await repo.getReports();
});