// lib/presentation/screens/map_picker_screen.dart

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class PickedLocation {
  final String address;
  final LatLng coordinates;
  PickedLocation({required this.address, required this.coordinates});
}

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});
  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  static const _initialPosition = LatLng(62.0, 15.0);

  GoogleMapController? _mapController;
  LatLng? _pickedLocation;
  String _selectedAddress = 'Tryck på kartan för att välja en plats...';
  bool _isLoadingAddress = false;

  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ✅ Metod för att hämta nuvarande plats
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1. Service check med dialog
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

    // 2. Permission check
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showError('Behörighet till plats nekades.');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _showError('Platsbehörighet är permanent nekad, ändra i inställningar.');
      return;
    }

    // 3. Hämta och flytta kamera
    try {
      final position = await Geolocator.getCurrentPosition();
      final newPosition = LatLng(position.latitude, position.longitude);

      _mapController?.animateCamera(CameraUpdate.newLatLngZoom(newPosition, 16.0));

      // ✅ HÄR ÄR ÄNDRINGEN: Vi anropar _selectLocation direkt när GPS-positionen hittats.
      // Detta sätter markören och hämtar adress-texten automatiskt.
      _selectLocation(newPosition);

    } catch (e) {
      _showError('Kunde inte hämta plats.');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  // ✅ Metod för att hantera sökning
  Future<void> _searchAddress() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isLoadingAddress = true;
      _selectedAddress = 'Söker...';
    });

    try {
      List<Location> locations = await locationFromAddress(query, localeIdentifier: 'sv_SE');

      if (locations.isNotEmpty && mounted) {
        final location = locations.first;
        final newPosition = LatLng(location.latitude, location.longitude);

        _mapController?.animateCamera(CameraUpdate.newLatLngZoom(newPosition, 16.0));
        _selectLocation(newPosition);
      } else {
        setState(() {
          _isLoadingAddress = false;
          _selectedAddress = 'Kunde inte hitta platsen. Försök igen.';
        });
      }
    } catch (e) {
      if(mounted) {
        setState(() {
          _isLoadingAddress = false;
          _selectedAddress = 'Ett fel uppstod vid sökning.';
        });
      }
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void _selectLocation(LatLng position) async {
    setState(() {
      _pickedLocation = position;
      _isLoadingAddress = true;
      _selectedAddress = 'Hämtar adress...';
    });

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
        localeIdentifier: 'sv_SE',
      );

      if (mounted && placemarks.isNotEmpty) {
        final p = placemarks.first;
        final street = p.street ?? '';
        final postalCode = p.postalCode ?? '';
        String city = p.locality ?? '';
        if (city.isEmpty) { city = p.subAdministrativeArea ?? ''; }
        if (city.isEmpty) { city = p.subLocality ?? ''; }
        final cityLine = '$postalCode $city'.trim();
        final fullAddress = [street, cityLine].where((part) => part.isNotEmpty).join(', ');

        setState(() {
          _selectedAddress = fullAddress.isEmpty ? 'Kunde inte hitta adressen' : fullAddress;
          _searchController.text = _selectedAddress;
        });
      }
    } catch (e) {
      if(mounted) { setState(() { _selectedAddress = 'Kunde inte hitta adressen.'; }); }
    } finally {
      if(mounted) { setState(() { _isLoadingAddress = false; }); }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Välj plats på kartan'),
        actions: [
          if (_pickedLocation != null && !_isLoadingAddress)
            IconButton(
              icon: const Icon(Icons.check),
              tooltip: 'Välj denna plats',
              onPressed: () => Navigator.of(context).pop(
                PickedLocation(
                  address: _selectedAddress,
                  coordinates: _pickedLocation!,
                ),
              ),
            )
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: const CameraPosition(target: _initialPosition, zoom: 5.3),
            onTap: _selectLocation,
            markers: _pickedLocation == null ? {} : { Marker(markerId: const MarkerId('m1'), position: _pickedLocation!) },
            myLocationButtonEnabled: false,
            myLocationEnabled: true,
            zoomControlsEnabled: false,
          ),

          // ✅ Sökfält och GPS-knapp (Flytande)
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: SafeArea(
              child: Material(
                elevation: 4.0,
                borderRadius: BorderRadius.circular(8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          hintText: 'Sök efter en adress...',
                          prefixIcon: const Icon(Icons.search),
                          contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 15.0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onSubmitted: (_) => _searchAddress(),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.send),
                      onPressed: _searchAddress,
                      tooltip: 'Sök',
                    ),
                    // ✅ GPS-knapp i sökfältet
                    IconButton(
                      icon: const Icon(Icons.my_location),
                      onPressed: _getCurrentLocation,
                      tooltip: 'Min plats',
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Adress-rutan längst ner
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.black.withOpacity(0.7),
              padding: const EdgeInsets.all(16.0),
              child: Text(
                _selectedAddress,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}