// lib/data/repositories/notification_repository.dart

import 'dart:async';
import 'package:drift/drift.dart';
import 'package:fixli_app/data/datasources/app_database.dart' as db;
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationRepository {
  final db.AppDatabase _db;
  final SupabaseClient _client;
  RealtimeChannel? _channel;

  Timer? _pollingTimer;
  String? _listeningUserId;

  NotificationRepository(this._db, this._client);

  Future<void> _saveNotificationToDb(Map<String, dynamic> nMap) async {
    final companion = db.NotificationsCompanion.insert(
      id: Value(nMap['id']),
      userId: nMap['user_id'],
      title: nMap['title'],
      body: nMap['body'],
      requestId: Value(nMap['request_id']),
      threadId: Value(nMap['thread_id']), // ✅ TILLAGD: Sparar tråd-ID
      isRead: Value(nMap['is_read']),
      createdAt: DateTime.parse(nMap['created_at']),
      articleId: Value(nMap['article_id']),
    );
    await _db.into(_db.notifications).insertOnConflictUpdate(companion);
  }

  Future<void> syncNotifications(String userId) async {
    try {
      final remoteNotifications = await _client
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      await _db.transaction(() async {
        await (_db.delete(_db.notifications)..where((tbl) => tbl.userId.equals(userId))).go();
        for (final nMap in remoteNotifications) {
          await _saveNotificationToDb(nMap);
        }
      });

    } catch (e) {
      debugPrint('[NotificationRepository] Fel vid synk av notiser: $e');
    }
  }

  void listenForNewNotifications(String userId, [VoidCallback? onNewNotification]) {
    if (_listeningUserId == userId && _channel != null) {
      debugPrint('[NotificationRepository] Lyssnar redan på $userId. Ignorerar dubbel-anrop.');
      return;
    }

    dispose();

    _listeningUserId = userId;
    final channelName = 'public:notifications:user_id=eq.$userId';

    _channel = _client
        .channel(channelName)
        .onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'notifications',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'user_id',
        value: userId,
      ),
      callback: (payload) async {
        debugPrint('[NotificationRepository] Ny notis (INSERT)!');
        await _saveNotificationToDb(payload.newRecord);
        onNewNotification?.call();
      },
    )
        .onPostgresChanges(
      event: PostgresChangeEvent.update,
      schema: 'public',
      table: 'notifications',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'user_id',
        value: userId,
      ),
      callback: (payload) async {
        debugPrint('[NotificationRepository] Notis uppdaterad (UPDATE)!');
        await _saveNotificationToDb(payload.newRecord);
        onNewNotification?.call();
      },
    )
        .subscribe((status, error) {
      if (status == RealtimeSubscribeStatus.subscribed) {
        debugPrint('[NotificationRepository] Realtid ansluten.');
      }
    });

    _pollingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      syncNotifications(userId);
    });

    debugPrint('[NotificationRepository] Startade lyssning + auto-sync för $userId');
  }

  void dispose() {
    _listeningUserId = null;
    _pollingTimer?.cancel();
    _channel?.unsubscribe();
    _channel = null;
    debugPrint('[NotificationRepository] Avslutade prenumeration och auto-sync.');
  }

  Future<List<db.Notification>> getAllNotifications(String userId) {
    return (_db.select(_db.notifications)
      ..where((n) => n.userId.equals(userId))
      ..orderBy([(n) => OrderingTerm(expression: n.createdAt, mode: OrderingMode.desc)]))
        .get();
  }

  Stream<List<db.Notification>> watchNotifications(String userId) {
    final q = (_db.select(_db.notifications)
      ..where((n) => n.userId.equals(userId))
      ..orderBy([
            (n) => OrderingTerm(expression: n.createdAt, mode: OrderingMode.desc),
      ]));
    return q.watch();
  }

  Future<void> markAsRead(int notificationId) async {
    await (_db.update(_db.notifications)..where((n) => n.id.equals(notificationId)))
        .write(const db.NotificationsCompanion(isRead: Value(true)));
    await _client.from('notifications').update({'is_read': true}).eq('id', notificationId);
  }

  Future<void> markAllAsRead(String userId) async {
    await (_db.update(_db.notifications)..where((n) => n.userId.equals(userId)))
        .write(const db.NotificationsCompanion(isRead: Value(true)));
    await _client.from('notifications').update({'is_read': true}).eq('user_id', userId).eq('is_read', false);
  }

  Stream<int> watchUnreadNotificationCount(String userId) {
    final countExpression = countAll(
      filter: _db.notifications.isRead.equals(false) &
      _db.notifications.userId.equals(userId),
    );
    final query = _db.selectOnly(_db.notifications)..addColumns([countExpression]);
    return query.map((row) => row.read(countExpression) ?? 0).watchSingle();
  }

  // ✅ NY METOD: Skicka notis till en användare
  // Detta lägger in en rad i 'notifications'-tabellen.
  // Eftersom mottagaren lyssnar på denna tabell via listenForNewNotifications,
  // så får de notisen direkt (även om de har appen öppen).
  // (För att detta ska skicka en riktig Push Notis till telefonens system
  // när appen är stängd, behöver du en Supabase Edge Function som lyssnar på inserts
  // och anropar FCM. Men detta räcker för att få in den i appens notiscenter).
  Future<void> sendNotificationToUser({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      await _client.from('notifications').insert({
        'user_id': userId,
        'title': title,
        'body': body,
        'request_id': data?['requestId'], // Om det finns
        'thread_id': data?['threadId'], // ✅ TILLAGD
        'is_read': false,
        // 'created_at' sätts automatiskt av Supabase
      });
      debugPrint('[NotificationRepository] Notis skickad till $userId');
    } catch (e) {
      debugPrint('[NotificationRepository] Fel vid sändning av notis: $e');
    }
  }
}