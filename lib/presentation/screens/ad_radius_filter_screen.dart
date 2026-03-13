// lib/presentation/screens/ad_radius_filter_screen.dart

import 'dart:ui' as ui;
import 'package:fixli_app/presentation/providers/ad_provider.dart';
import 'package:fixli_app/presentation/providers/request_provider.dart';
import 'package:fixli_app/presentation/widgets/detail_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class AdRadiusFilterScreen extends ConsumerStatefulWidget {
  // ✅ NYTT: Vi tar emot kategorin så vi vet vad vi ska visa på kartan
  final String categoryName;

  const AdRadiusFilterScreen({
    super.key,
    this.categoryName = 'Alla', // Default till Alla om inget anges
  });

  @override
  ConsumerState<AdRadiusFilterScreen> createState() => _AdRadiusFilterScreenState();
}

class _AdRadiusFilterScreenState extends ConsumerState<AdRadiusFilterScreen> {
  static const _initialPosition = LatLng(62.0, 15.0);

  LatLng _currentCenter = _initialPosition;
  double _currentRadiusKm = 10.0;
  Set<Circle> _circles = {};
  Set<Marker> _markers = {};

  GoogleMapController? _mapController;
  bool _myLocationEnabled = false;

  BitmapDescriptor? _adMarkerIcon;

  @override
  void initState() {
    super.initState();
    _currentCenter = ref.read(adRadiusCenterProvider) ?? _initialPosition;
    _currentRadiusKm = ref.read(adRadiusDistanceProvider);
    _updateCircle();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _buildMarkers();
      _checkLocationPermission();
    });
  }

  Future<void> _onMyLocationPressed() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      final openSettings = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Platstjänster är avstängda'),
          content: const Text('För att se din position måste du aktivera platstjänster på din enhet.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Avbryt'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Öppna inställningar', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );

      if (openSettings == true) {
        await Geolocator.openLocationSettings();
      }
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return;
    }

    setState(() {
      _myLocationEnabled = true;
    });

    final position = await Geolocator.getCurrentPosition();

    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
          LatLng(position.latitude, position.longitude),
          13.0 // Lite utzoomad för bättre överblick
      ),
    );

    // Uppdatera centret till min position
    setState(() {
      _currentCenter = LatLng(position.latitude, position.longitude);
    });
    _updateCircle();
  }

  Future<void> _checkLocationPermission() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
      if (mounted) {
        setState(() {
          _myLocationEnabled = true;
        });
      }
    }
  }

  // ✅ UPPDATERAD: Filtrerar markörer baserat på vald kategori
  Future<void> _buildMarkers() async {
    // Använder Teal för att matcha appen (proffsigare look)
    _adMarkerIcon ??= await _createCustomPinMarker(Colors.teal.shade700);

    // Hämta alla annonser direkt från providern
    final allAds = ref.read(adListProvider).asData?.value ?? [];
    final Set<Marker> markers = {};

    for (final ad in allAds) {
      // 1. Filtrera bort om det inte är rätt kategori (om vi inte valt 'Alla')
      if (widget.categoryName != 'Alla' && ad.category != widget.categoryName) {
        continue;
      }

      // 2. Säkerställ att annonsen har koordinater
      if (ad.latitude != null && ad.longitude != null) {
        markers.add(
          Marker(
            markerId: MarkerId('ad_${ad.id}'),
            position: LatLng(ad.latitude!, ad.longitude!),
            icon: _adMarkerIcon!,
            infoWindow: InfoWindow(
              title: ad.title,
              snippet: ad.category, // Visar kategorin snyggt i rutan
              onTap: () {
                Navigator.of(context).pop();
                showAdDetailDialog(context, ad);
              },
            ),
          ),
        );
      }
    }

    if (mounted) {
      setState(() {
        _markers = markers;
      });
    }
  }

  Future<BitmapDescriptor> _createCustomPinMarker(Color color) async {
    final double radius = 25.0;
    final double stemHeight = 40.0;
    final double stemWidth = 8.0;
    final double shadowOffset = 4.0;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final shadowPaint = Paint()..color = Colors.black.withOpacity(0.3);
    canvas.drawOval(Rect.fromLTWH(radius - stemWidth / 2 - shadowOffset / 2, radius + stemHeight - shadowOffset / 2, stemWidth + shadowOffset, shadowOffset * 2), shadowPaint);

    final stemPaint = Paint()..color = Colors.grey.shade600;
    canvas.drawRect(Rect.fromLTWH(radius - stemWidth / 2, radius, stemWidth, stemHeight), stemPaint);

    final circlePaint = Paint()..color = color;
    canvas.drawCircle(Offset(radius, radius), radius, circlePaint);

    final highlightPaint = Paint()..color = Colors.white.withOpacity(0.4);
    canvas.drawCircle(Offset(radius * 1.3, radius * 0.7), radius * 0.4, highlightPaint);

    final picture = recorder.endRecording();
    final img = await picture.toImage((radius * 2).toInt() + stemWidth.toInt(), (radius * 2 + stemHeight).toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);

    return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
  }

  void _updateCircle() {
    setState(() {
      _circles = {
        Circle(
          circleId: const CircleId('radius_circle'),
          center: _currentCenter,
          radius: _currentRadiusKm * 1000,
          fillColor: Colors.teal.withOpacity(0.15), // Lite mer transparent för bättre läsbarhet
          strokeColor: Colors.teal,
          strokeWidth: 2,
        )
      };
    });
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void _onCameraMove(CameraPosition position) {
    setState(() { _currentCenter = position.target; });
    _updateCircle();
  }

  void _applyFilter() {
    ref.read(adRadiusCenterProvider.notifier).state = _currentCenter;
    ref.read(adRadiusDistanceProvider.notifier).state = _currentRadiusKm;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // Snyggare titel baserat på kategori
    final title = widget.categoryName == 'Alla' ? 'Filtrera alla' : widget.categoryName;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(target: _currentCenter, zoom: 5.2),
                  circles: _circles,
                  markers: _markers,
                  onMapCreated: _onMapCreated,
                  onCameraMove: _onCameraMove,
                  myLocationEnabled: _myLocationEnabled,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false, // Tar bort Google-knapparna för renare look
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: Material(
                    elevation: 4,
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: _onMyLocationPressed,
                      customBorder: const CircleBorder(),
                      child: const Padding(
                        padding: EdgeInsets.all(10.0),
                        child: Icon(Icons.my_location, color: Colors.teal), // Teal ikon
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24), // Lite mer luft
            decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.background,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  )
                ]
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Sökradie', style: Theme.of(context).textTheme.titleMedium),
                    Text('${_currentRadiusKm.toStringAsFixed(0)} km', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.teal)),
                  ],
                ),
                const SizedBox(height: 10),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: Colors.teal,
                    inactiveTrackColor: Colors.teal.withOpacity(0.2),
                    thumbColor: Colors.teal,
                    overlayColor: Colors.teal.withOpacity(0.2),
                  ),
                  child: Slider(
                    value: _currentRadiusKm,
                    min: 1,
                    max: 100, // Ökade max till 100km
                    divisions: 99,
                    label: '${_currentRadiusKm.toStringAsFixed(0)} km',
                    onChanged: (value) {
                      setState(() { _currentRadiusKm = value; });
                      _updateCircle();
                    },
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _applyFilter,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Använd filter', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}