// lib/presentation/screens/radius_filter_screen.dart

import 'dart:ui' as ui;
import 'package:fixli_app/data/repositories/request_repository.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/presentation/providers/request_provider.dart';
import 'package:fixli_app/presentation/widgets/detail_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart'; // ✅ TILLAGD IMPORT
import 'package:google_maps_flutter/google_maps_flutter.dart';

class RadiusFilterScreen extends ConsumerStatefulWidget {
  const RadiusFilterScreen({super.key});

  @override
  ConsumerState<RadiusFilterScreen> createState() => _RadiusFilterScreenState();
}

class _RadiusFilterScreenState extends ConsumerState<RadiusFilterScreen> {
  static const _initialPosition = LatLng(62.0, 15.0);

  LatLng _currentCenter = _initialPosition;
  double _currentRadiusKm = 10.0;
  Set<Circle> _circles = {};
  Set<Marker> _markers = {};

  // ✅ NYA VARIABLER
  GoogleMapController? _mapController;
  bool _myLocationEnabled = false;

  // Filter-state för kartan
  String _selectedType = 'Alla';
  bool _showOnlyEmergency = false; // ✅ NYTT FILTER

  BitmapDescriptor? _seekingIcon;
  BitmapDescriptor? _offeringIcon;
  // Kanske en röd pin för akut? Vi använder seekingIcon (röd) för det tills vidare, men logiken är viktigast.

  @override
  void initState() {
    super.initState();
    _currentCenter = ref.read(radiusCenterProvider) ?? _initialPosition;
    _currentRadiusKm = ref.read(radiusDistanceProvider);
    _updateCircle();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _buildMarkers();
      _checkLocationPermission(); // ✅ KOLLA BEHÖRIGHET VID START
    });
  }

  // ✅ LOGIK FÖR KNAPP OCH DIALOG OCH ZOOM
  Future<void> _onMyLocationPressed() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1. Service check (GPS på/av)
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      // Visa dialog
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

    // 2. Permission check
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

    // 3. Success -> Aktivera och Zooma
    setState(() {
      _myLocationEnabled = true;
    });

    final position = await Geolocator.getCurrentPosition();

    // ✅ HÄR ZOOMAR VI IN (Nivå 14)
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
          LatLng(position.latitude, position.longitude),
          14.0
      ),
    );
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

  Future<void> _buildMarkers() async {
    _seekingIcon ??= await _createCustomPinMarker(Colors.red);
    _offeringIcon ??= await _createCustomPinMarker(Colors.blue);

    final allRequests = ref.read(requestListProvider).asData?.value ?? [];
    final allItems = ref.read(mappableItemsProvider);
    final Set<Marker> markers = {};

    final nonSponsoredItems = allItems.where((item) => !item.isSponsored).toList();

    for (final item in nonSponsoredItems) {
      final req = allRequests.firstWhere(
              (r) => r.request.id == item.id,
          orElse: () => allRequests.first // Fallback (borde inte hända pga filtrering ovan)
      );

      final type = req.request.type ?? 'seeking';
      final isOffering = type == 'offering';
      final isEmergency = req.request.isEmergency; // ✅ HÄMTA

      // 1. Filter på typ
      if (_selectedType != 'Alla' && _selectedType != type) {
        continue;
      }

      // 2. Filter på AKUT
      if (_showOnlyEmergency && !isEmergency) {
        continue;
      }

      markers.add(
        Marker(
          markerId: MarkerId(item.id),
          position: item.position,
          icon: isOffering ? _offeringIcon! : _seekingIcon!, // Röd pin passar bra för akut också
          infoWindow: InfoWindow(
            title: isEmergency ? '🚨 ${item.title}' : item.title, // ✅ VISA UTRIPSTECKEN OM AKUT
            snippet: isOffering ? 'Erbjudes - Tryck för mer info' : (isEmergency ? 'AKUT HJÄLP SÖKES!' : 'Sökes - Tryck för mer info'),
            onTap: () {
              Navigator.of(context).pop();
              final isGuest = ref.read(authProvider).isGuest;

              if (isGuest) {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Logga in krävs'),
                    content: const Text('För att se ytterligare detaljer så var vänlig och logga in.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
                    ],
                  ),
                );
              } else {
                showRequestDetailDialog(context, req, ref);
              }
            },
          ),
        ),
      );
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
          fillColor: Colors.teal.withOpacity(0.2),
          strokeColor: Colors.teal,
          strokeWidth: 2,
        )
      };
    });
  }

  // ✅ SPARA CONTROLLER
  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void _onCameraMove(CameraPosition position) {
    setState(() { _currentCenter = position.target; });
    _updateCircle();
  }

  void _applyFilter() {
    ref.read(radiusCenterProvider.notifier).state = _currentCenter;
    ref.read(radiusDistanceProvider.notifier).state = _currentRadiusKm;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Filtrera på avstånd'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            // ✅ STACK MED KNAPP OVANPÅ
            child: Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(target: _currentCenter, zoom: 5.2),
                  circles: _circles,
                  markers: _markers,
                  onMapCreated: _onMapCreated, // ✅ Kopplad
                  onCameraMove: _onCameraMove,
                  myLocationEnabled: _myLocationEnabled,
                  myLocationButtonEnabled: false, // ✅ Vi har en egen knapp
                  zoomControlsEnabled: false,
                ),
                // ✅ POSITIONERAD KNAPP (Top Right)
                Positioned(
                  top: 16,
                  right: 16,
                  child: Material(
                    elevation: 4,
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: _onMyLocationPressed, // Dialog + Zoom
                      customBorder: const CircleBorder(),
                      child: const Padding(
                        padding: EdgeInsets.all(10.0),
                        child: Icon(Icons.my_location, color: Colors.teal),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.background,
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      _buildTypeButton('Alla', 'Alla'),
                      _buildTypeButton('Sökes', 'seeking'),
                      _buildTypeButton('Erbjudes', 'offering'),
                    ],
                  ),
                ),

                // ✅ SWITCH FÖR AKUTA JOBB
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Visa endast akuta jobb', style: TextStyle(fontWeight: FontWeight.w600)),
                  value: _showOnlyEmergency,
                  activeColor: Colors.red,
                  onChanged: (val) {
                    setState(() {
                      _showOnlyEmergency = val;
                    });
                    _buildMarkers(); // Uppdatera markörer
                  },
                ),

                const Divider(),

                Text('Sök inom ${_currentRadiusKm.toStringAsFixed(1)} km', style: Theme.of(context).textTheme.titleLarge),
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
                    onPressed: _applyFilter,
                    child: const Text('Tillämpa'),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTypeButton(String label, String value) {
    final isSelected = _selectedType == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedType = value;
          });
          _buildMarkers();
        },
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.teal.shade50 : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.teal : Colors.black87,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}