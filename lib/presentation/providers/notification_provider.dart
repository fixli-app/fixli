// lib/presentation/providers/notification_provider.dart

import 'dart:async';
import 'package:fixli_app/data/datasources/app_database.dart';
import 'package:fixli_app/data/repositories/notification_repository.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ✅ "CHEFEN": Hanterar nu både Realtime och Polling.
final notificationRepositoryProvider = Provider.autoDispose<NotificationRepository>((ref) {
  final user = ref.watch(authProvider).user;
  final repo = locator<NotificationRepository>();

  if (user != null) {
    // Startar både lyssnare och den nya polling-timern
    repo.listenForNewNotifications(user.id);
    // Kör en omedelbar synk också
    repo.syncNotifications(user.id);
  }

  ref.onDispose(() {
    repo.dispose();
  });

  // Håll vid liv
  final _keepAlive = ref.keepAlive();

  ref.listen(authProvider, (prev, next) {
    final u = next.user;
    if (u != null) {
      repo.listenForNewNotifications(u.id);
      unawaited(repo.syncNotifications(u.id));
    } else {
      repo.dispose();
    }
  });

  return repo;
});

// "Arbetare": Visar listan
final notificationsProvider = StreamProvider.autoDispose<List<Notification>>((ref) {
  final user = ref.watch(authProvider).user;
  if (user == null) {
    return Stream.value([]);
  }
  final repo = ref.watch(notificationRepositoryProvider);
  return repo.watchNotifications(user.id);
});

// "Arbetare": Utför handlingar
final notificationActionsProvider = Provider.autoDispose((ref) {
  final repo = ref.watch(notificationRepositoryProvider);
  final user = ref.watch(authProvider).user;

  return NotificationActions(
      repo: repo,
      userId: user?.id,
      refresh: () => ref.invalidate(notificationRepositoryProvider)
  );
});

class NotificationActions {
  final NotificationRepository repo;
  final String? userId;
  final void Function() refresh;

  NotificationActions({required this.repo, required this.userId, required this.refresh});

  Future<void> markAllAsRead() async {
    if (userId != null) {
      await repo.markAllAsRead(userId!);
    }
  }

  Future<void> manualRefresh() async {
    if (userId != null) {
      await repo.syncNotifications(userId!);
    }
  }
}

// ✅ RÄKNARE: Denna kod är kritisk och var korrekt i ditt exempel,
// men jag inkluderar den för fullständighet.
final unreadNotificationCountProvider = StreamProvider.autoDispose<int>((ref) {
  final user = ref.watch(authProvider).user;
  if (user == null) return Stream.value(0);

  // Detta väcker repositoryt (och därmed pollingen) så fort du är på HomeScreen
  final repo = ref.watch(notificationRepositoryProvider);

  return repo.watchUnreadNotificationCount(user.id);
});

// Extra bootstrap
final notificationRealtimeBootstrapProvider = Provider.autoDispose<void>((ref) {
  ref.watch(notificationRepositoryProvider);
  final _keepAlive = ref.keepAlive();
});