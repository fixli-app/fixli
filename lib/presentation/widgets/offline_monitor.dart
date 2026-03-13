// lib/presentation/widgets/offline_monitor.dart

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class OfflineMonitorWrapper extends StatefulWidget {
  final Widget? child;
  const OfflineMonitorWrapper({super.key, required this.child});

  @override
  State<OfflineMonitorWrapper> createState() => _OfflineMonitorWrapperState();
}

class _OfflineMonitorWrapperState extends State<OfflineMonitorWrapper> {
  late StreamSubscription<List<ConnectivityResult>> _subscription;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    // Lyssna på nätverksändringar
    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      // Om listan innehåller 'none', då har vi inget nät
      final bool offline = results.contains(ConnectivityResult.none);

      // Uppdatera bara om statusen faktiskt ändrats för att undvika onödiga omritningar
      if (_isOffline != offline) {
        setState(() {
          _isOffline = offline;
        });
      }
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (widget.child != null) widget.child!,

        // Den röda bannern som animeras in/ut
        AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          left: 0,
          right: 0,
          bottom: _isOffline ? 0 : -50, // Göm den under skärmen om online
          height: 40, // Höjd på bannern
          child: Material(
            color: Colors.redAccent,
            child: const Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.wifi_off, color: Colors.white, size: 16),
                  SizedBox(width: 8),
                  Text(
                    'Ingen internetanslutning',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}