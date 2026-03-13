// lib/presentation/screens/subscription_screen.dart

import 'package:fixli_app/presentation/providers/subscription_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class SubscriptionScreen extends ConsumerStatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  ConsumerState<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends ConsumerState<SubscriptionScreen> {
  static const _initialPosition = LatLng(56.1982, 12.5649);

  LatLng _currentCenter = _initialPosition;
  double _currentRadiusKm = 10.0;
  Set<Circle> _circles = {};
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final currentSub = ref.watch(subscriptionProvider).asData?.value;
      if (currentSub != null) {
        _currentCenter = currentSub.center;
        _currentRadiusKm = currentSub.radiusKm;
      }
      _updateCircle();
      _isInitialized = true;
    }
  }

  void _updateCircle() {
    setState(() {
      _circles = {
        Circle(
          circleId: const CircleId('radius_circle'),
          center: _currentCenter,
          radius: _currentRadiusKm * 1000, // Radie i meter
          fillColor: Colors.teal.withOpacity(0.2),
          strokeColor: Colors.teal,
          strokeWidth: 2,
        )
      };
    });
  }

  void _onCameraMove(CameraPosition position) {
    setState(() { _currentCenter = position.target; });
    _updateCircle();
  }

  Future<void> _saveSubscription() async {
    final success = await ref.read(subscriptionProvider.notifier).saveSubscription(_currentCenter, _currentRadiusKm);
    if (mounted && success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bevakning sparad!'), backgroundColor: Colors.green),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kunde inte spara bevakning.'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _cancelSubscription() async {
    final success = await ref.read(subscriptionProvider.notifier).cancelSubscription();
    if (mounted && success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bevakning borttagen!'), backgroundColor: Colors.grey),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final subAsync = ref.watch(subscriptionProvider);
    final hasActiveSub = subAsync.asData?.value != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jobbevakning'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: subAsync.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Expanded(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(target: _currentCenter, zoom: 10),
              circles: _circles,
              onCameraMove: _onCameraMove,
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.background,
            child: Column(
              children: [
                Text('Bevaka inom ${_currentRadiusKm.toStringAsFixed(1)} km', style: Theme.of(context).textTheme.titleLarge),
                Slider(
                  value: _currentRadiusKm,
                  min: 1,
                  max: 50,
                  divisions: 49,
                  label: '${_currentRadiusKm.toStringAsFixed(1)} km',
                  onChanged: (value) {
                    setState(() { _currentRadiusKm = value; });
                    _updateCircle();
                  },
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saveSubscription,
                    child: const Text('Spara bevakning'),
                  ),
                ),
                if (hasActiveSub)
                  TextButton(
                      onPressed: _cancelSubscription,
                      child: const Text('Avbryt och ta bort bevakning', style: TextStyle(color: Colors.red))
                  ),
              ],
            ),
          )
        ],
      ),
    );
  }
}