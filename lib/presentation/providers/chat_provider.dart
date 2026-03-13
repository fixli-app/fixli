// lib/presentation/providers/chat_provider.dart

import 'dart:async';
import 'package:fixli_app/data/repositories/chat_repository.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final chatRepositoryProvider = Provider((ref) => locator<ChatRepository>());

// ✅ Filtrerar så att vi bara får chattar där VI är med.
final myChatsStreamProvider = StreamProvider.autoDispose((ref) {
  final client = Supabase.instance.client;
  final myId = client.auth.currentUser?.id;
  if (myId == null) return const Stream.empty();

  return client.from('chat_rooms')
      .stream(primaryKey: ['id'])
      .order('last_message_at', ascending: false)
      .map((rooms) {
    // Filtrera bort rum där jag inte är med (extra säkerhet)
    return rooms.where((room) => room['user_a'] == myId || room['user_b'] == myId).toList();
  });
});

final chatMessagesStreamProvider = StreamProvider.family.autoDispose<List<Map<String, dynamic>>, String>((ref, roomId) {
  final client = Supabase.instance.client;
  return client.from('chat_messages')
      .stream(primaryKey: ['id'])
      .eq('room_id', roomId)
      .order('created_at', ascending: true);
});

// ✅ NY PROVIDER: Lyssnar på statusen för ETT specifikt rum (för att upptäcka radering)
final singleChatRoomStreamProvider = StreamProvider.family.autoDispose<Map<String, dynamic>?, String>((ref, roomId) {
  final client = Supabase.instance.client;
  return client.from('chat_rooms')
      .stream(primaryKey: ['id'])
      .eq('id', roomId)
      .map((data) => data.isNotEmpty ? data.first : null);
});

// ✅ Robustare logik för att hitta partnern
final chatPartnerProvider = FutureProvider.family.autoDispose<Map<String, dynamic>?, String>((ref, roomId) async {
  final repo = locator<ChatRepository>();
  final myId = Supabase.instance.client.auth.currentUser?.id;

  // 1. Hämta rummet
  final room = await repo.getChatRoom(roomId);

  // Om rummet inte finns eller jag inte är inloggad, avbryt
  if (room == null || myId == null) return null;

  // 2. Säkerställ att jag faktiskt är med i rummet
  String otherUserId;
  if (room['user_a'] == myId) {
    otherUserId = room['user_b'];
  } else if (room['user_b'] == myId) {
    otherUserId = room['user_a'];
  } else {
    // Jag är inte med i detta rum!
    return null;
  }

  // 3. Hämta profilen för den andra
  return repo.getUserProfile(otherUserId);
});

final unreadChatCountProvider = StateNotifierProvider<UnreadChatCountNotifier, int>((ref) {
  return UnreadChatCountNotifier();
});

class UnreadChatCountNotifier extends StateNotifier<int> {
  UnreadChatCountNotifier() : super(0) {
    _init();
  }

  StreamSubscription? _sub;

  void _init() async {
    final client = Supabase.instance.client;
    final myId = client.auth.currentUser?.id;
    if (myId == null) return;

    final repo = locator<ChatRepository>();
    final count = await repo.getUnreadCount();
    state = count;

    _sub = client.from('chat_messages').stream(primaryKey: ['id']).listen((event) {
      refreshCount();
    });
  }

  Future<void> refreshCount() async {
    final repo = locator<ChatRepository>();
    state = await repo.getUnreadCount();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}