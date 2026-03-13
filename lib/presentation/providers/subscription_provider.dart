// lib/presentation/providers/subscription_provider.dart
import 'package:fixli_app/data/remote/supa_database_service.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/foundation.dart'; // ✅ TILLAGD FÖR FELSÖKNING
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

// Denna modell håller datan för en prenumeration
class JobSubscription {
  final LatLng center;
  final double radiusKm;
  final String id;

  JobSubscription({required this.id, required this.center, required this.radiusKm});
}

// Denna provider kommer att hämta och spara prenumerationen från Supabase
class SubscriptionNotifier extends StateNotifier<AsyncValue<JobSubscription?>> {
  final SupaDatabaseService _supaDatabase = locator<SupaDatabaseService>();
  final String? _userId;

  SubscriptionNotifier(this._userId) : super(const AsyncValue.loading()) {
    _loadSubscription();
  }

  Future<void> _loadSubscription() async {
    if (_userId == null) {
      state = const AsyncValue.data(null);
      return;
    }
    try {
      final subData = await _supaDatabase.getSubscription(userId: _userId!);
      if (subData != null) {
        state = AsyncValue.data(JobSubscription(
          id: subData['id'],
          radiusKm: (subData['radius_km'] as num).toDouble(),
          center: LatLng(
            subData['center_lat'], // Namnen från vår SQL-query
            subData['center_lon'], // Namnen från vår SQL-query
          ),
        ));
      } else {
        state = const AsyncValue.data(null);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> saveSubscription(LatLng center, double radiusKm) async {
    if (_userId == null) return false;
    state = const AsyncValue.loading();
    try {
      final sub = await _supaDatabase.saveSubscription(
        userId: _userId!,
        latitude: center.latitude,
        longitude: center.longitude,
        radiusKm: radiusKm,
      );
      state = AsyncValue.data(JobSubscription(
        id: sub['id'],
        radiusKm: (sub['radius_km'] as num).toDouble(),
        center: LatLng(sub['center_lat'], sub['center_lon']),
      ));
      return true;
    } catch (e, st) {
      // ✅ TILLAGD: Skriver ut det exakta felet i din konsol
      debugPrint("### FEL VID SPARANDE AV BEVAKNING: $e ###");
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> cancelSubscription() async {
    if (_userId == null) return false;
    state = const AsyncValue.loading();
    try {
      await _supaDatabase.deleteSubscription(userId: _userId!);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      // ✅ TILLAGD: Skriver ut det exakta felet i din konsol
      debugPrint("### FEL VID RADERING AV BEVAKNING: $e ###");
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final subscriptionProvider = StateNotifierProvider.autoDispose<SubscriptionNotifier, AsyncValue<JobSubscription?>>((ref) {
  final userId = ref.watch(authProvider).user?.id;
  return SubscriptionNotifier(userId);
});