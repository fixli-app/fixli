// lib/services/push_notification_service.dart

import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:fixli_app/data/repositories/auth_repository.dart';
import 'package:fixli_app/data/repositories/request_repository.dart';
import 'package:fixli_app/main.dart'; // För navigatorKey
import 'package:fixli_app/presentation/screens/forum/thread_detail_screen.dart'; // ✅ TILLAGD IMPORT
import 'package:fixli_app/presentation/screens/news_screen.dart';
import 'package:fixli_app/presentation/widgets/detail_dialogs.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PushNotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final AuthRepository _authRepository = locator<AuthRepository>();

  // ✅ Hanterar navigering och hämtar data säkert
  Future<void> _handleMessageNavigation(RemoteMessage message) async {
    // Vänta lite så navigatorn är redo (viktigt vid kallstart)
    await Future.delayed(const Duration(milliseconds: 500));

    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      debugPrint("Navigator är null, kan inte navigera från notis.");
      return;
    }

    final context = navigator.context;
    final data = message.data;

    debugPrint("Hanterar notis-data: $data");

    // 1. Artikel (Nyheter)
    if (data['article_id'] != null) {
      navigator.push(
        MaterialPageRoute(
          builder: (context) => ArticleDetailScreen(articleId: data['article_id']),
        ),
      );
    }
    // 2. Uppdrag (Request)
    else if (data['request_id'] != null) {
      try {
        final requestRepo = locator<RequestRepository>();
        // ✅ Convert to string to be safe
        final requestId = data['request_id'].toString();

        // Hämta uppdraget färskt från servern
        final targetRequest = await requestRepo.getRequestById(requestId);

        if (targetRequest != null && context.mounted) {
          showDialog(
            context: context,
            builder: (_) => ProviderScope(
              parent: ProviderScope.containerOf(context),
              child: RequestDialog(requestWithUser: targetRequest),
            ),
          );
        } else {
          debugPrint("Kunde inte hitta uppdrag med id: $requestId");
        }
      } catch (e) {
        debugPrint("Fel vid navigering till uppdrag: $e");
      }
    }
    // 3. ✅ Forumtråd (Thread)
    else if (data['thread_id'] != null) {
      final threadId = data['thread_id'].toString();
      navigator.push(
        MaterialPageRoute(
          builder: (context) => ThreadDetailScreen(threadId: threadId),
        ),
      );
    }
  }

  // ✅ Visar overlay (Toast)
  void _showForegroundNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    final overlayState = navigatorKey.currentState?.overlay;
    if (overlayState == null) return;

    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: SafeArea(
          child: _NotificationToast(
            title: notification.title ?? 'Ny notis',
            body: notification.body ?? '',
            onTap: () {
              _handleMessageNavigation(message);
              if (overlayEntry.mounted) overlayEntry.remove();
            },
            onDismiss: () {
              if (overlayEntry.mounted) {
                overlayEntry.remove();
              }
            },
          ),
        ),
      ),
    );

    overlayState.insert(overlayEntry);
  }

  Future<void> initialize() async {
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    final fcmToken = await _firebaseMessaging.getToken();
    if (fcmToken != null) {
      debugPrint("--- FCM Token: $fcmToken ---");
      await _authRepository.saveFcmToken(fcmToken);
    }

    _firebaseMessaging.onTokenRefresh.listen((newToken) {
      _authRepository.saveFcmToken(newToken);
    });

    // 1. Appen är öppen -> Visa Overlay
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Fick en notis medan appen var öppen!');
      _showForegroundNotification(message);
    });

    // 2. Appen i bakgrunden -> Klick på notis
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('Appen öppnades från en notis (bakgrundsläge)!');
      _handleMessageNavigation(message);
    });

    // 3. Appen stängd -> Klick på notis
    final initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('Appen startades från en notis (stängt läge)!');
      _handleMessageNavigation(initialMessage);
    }
  }
}

// ✅ INTERN WIDGET: Toast (Nu helt låst, försvinner bara via timer)
class _NotificationToast extends StatefulWidget {
  final String title;
  final String body;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _NotificationToast({
    required this.title,
    required this.body,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  State<_NotificationToast> createState() => _NotificationToastState();
}

class _NotificationToastState extends State<_NotificationToast> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  Timer? _dismissTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0.0, -1.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    ));

    _controller.forward();

    // ✅ Tiden är satt till 3 sekunder innan den försvinner automatiskt
    _dismissTimer = Timer(const Duration(seconds: 3), () {
      _close();
    });
  }

  Future<void> _close() async {
    if (!mounted) return;
    await _controller.reverse();
    widget.onDismiss();
  }

  @override
  void dispose() {
    _controller.dispose();
    _dismissTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _offsetAnimation,
      // ✅ BORTTAGET: Dismissible är borta. Inget swipe up.
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: InkWell(
            onTap: widget.onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: Colors.teal.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.notifications_active, color: Colors.teal, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.body,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  // ✅ BORTTAGET: Inget kryss, inget handtag. Bara information.
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}