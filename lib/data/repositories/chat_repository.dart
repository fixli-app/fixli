// lib/data/repositories/chat_repository.dart

import 'dart:io';
import 'package:fixli_app/data/remote/supa_storage_service.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatRepository {
  final SupaStorageService _storageService;
  final SupabaseClient _client = Supabase.instance.client;

  ChatRepository(this._storageService);

  Future<String> getOrCreateChatRoom(String requestId, String otherUserId) async {
    final myId = _client.auth.currentUser!.id;

    final response = await _client.from('chat_rooms').select()
        .eq('request_id', requestId)
        .or('and(user_a.eq.$myId,user_b.eq.$otherUserId),and(user_a.eq.$otherUserId,user_b.eq.$myId)')
        .maybeSingle();

    if (response != null) {
      return response['id'];
    }

    final newRoom = await _client.from('chat_rooms').insert({
      'request_id': requestId,
      'user_a': myId,
      'user_b': otherUserId,
      'last_message': 'Chatten startad',
    }).select().single();

    return newRoom['id'];
  }

  Future<Map<String, dynamic>?> getChatRoom(String roomId) async {
    return await _client.from('chat_rooms').select().eq('id', roomId).maybeSingle();
  }

  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    return await _client.from('profiles').select().eq('id', userId).maybeSingle();
  }

  Future<void> sendMessage({
    required String roomId,
    String? content,
    File? imageFile,
    required String receiverId,
  }) async {
    final myId = _client.auth.currentUser!.id;
    String? imageUrl;

    if (imageFile != null) {
      final fileExt = imageFile.path.split('.').last;
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      await _client.storage.from('chat_images').upload(fileName, imageFile);
      imageUrl = _client.storage.from('chat_images').getPublicUrl(fileName);
    }

    if ((content == null || content.isEmpty) && imageUrl == null) return;

    final finalMessage = content ?? (imageUrl != null ? '📷 Bild' : '');

    await _client.from('chat_messages').insert({
      'room_id': roomId,
      'sender_id': myId,
      'content': finalMessage,
      'image_url': imageUrl,
      'message_type': 'text',
    });

    await _client.from('chat_rooms').update({
      'last_message': finalMessage,
      'last_message_at': DateTime.now().toIso8601String(),
    }).eq('id', roomId);

    _sendPush(receiverId, roomId, 'Nytt meddelande', finalMessage);
  }

  Future<void> sendContractMessage({
    required String roomId,
    required File videoFile,
    required String receiverId,
  }) async {
    final myId = _client.auth.currentUser!.id;

    final videoUrl = await _storageService.uploadContractVideo(uid: myId, file: videoFile);

    await _client.from('chat_messages').insert({
      'room_id': roomId,
      'sender_id': myId,
      'content': 'Videoavtal skapat',
      'video_url': videoUrl,
      'message_type': 'contract',
      'is_contract_accepted': false,
      'is_contract_rejected': false, // Initialt false
    });

    await _client.from('chat_rooms').update({
      'last_message': '📄 Förslag till videoavtal',
      'last_message_at': DateTime.now().toIso8601String(),
    }).eq('id', roomId);

    _sendPush(receiverId, roomId, 'Nytt avtalsförslag', 'Du har fått ett förslag till videoavtal.');
  }

  // ✅ UPPDATERAD: Godkänn kontrakt OCH rensa andra chattar
  Future<void> acceptContract({
    required int messageId,
    required String requestId,
    required String fixerId,
  }) async {
    // 1. Markera meddelandet som accepterat
    await _client.from('chat_messages').update({
      'is_contract_accepted': true,
      'is_contract_rejected': false
    }).eq('id', messageId);

    // 2. Uppdatera uppdragets status till 'in_progress' och sätt fixer_id
    await _client.from('requests').update({
      'status': 'in_progress',
      'fixer_id': fixerId,
    }).eq('id', requestId);

    // 3. ✅ SÄKERHETSÅTGÄRD: Radera alla ANDRA chattar kopplade till detta uppdrag
    await deleteConflictingChats(requestId, fixerId);
  }

  Future<void> rejectContract({
    required int messageId,
  }) async {
    await _client.from('chat_messages').update({
      'is_contract_rejected': true,
      'is_contract_accepted': false
    }).eq('id', messageId);
  }

  Future<void> markMessagesAsRead(String roomId) async {
    final myId = _client.auth.currentUser!.id;
    await _client.from('chat_messages').update({'is_read': true})
        .eq('room_id', roomId)
        .neq('sender_id', myId)
        .eq('is_read', false);
  }

  Future<int> getUnreadCount() async {
    final myId = _client.auth.currentUser?.id;
    if (myId == null) return 0;

    final res = await _client.from('chat_messages').select('id')
        .neq('sender_id', myId)
        .eq('is_read', false);
    return (res as List).length;
  }

  // Tar bort videos från Storage när en chatt raderas
  Future<void> deleteChat(String roomId) async {
    try {
      // 1. Hämta alla meddelanden med bilder
      final messagesWithImages = await _client
          .from('chat_messages')
          .select('image_url')
          .eq('room_id', roomId)
          .not('image_url', 'is', null);

      for (final msg in messagesWithImages) {
        final imageUrl = msg['image_url'] as String?;
        if (imageUrl != null) {
          await _deleteFileFromStorageFromUrl(imageUrl, 'chat_images');
        }
      }

      // 2. Hämta alla meddelanden med video (kontrakt)
      final messagesWithVideos = await _client
          .from('chat_messages')
          .select('video_url')
          .eq('room_id', roomId)
          .not('video_url', 'is', null);

      for (final msg in messagesWithVideos) {
        final videoUrl = msg['video_url'] as String?;
        if (videoUrl != null) {
          await _storageService.deleteVideoFromUrl(videoUrl);
        }
      }

      await _client.from('chat_rooms').delete().eq('id', roomId);
    } catch (e) {
      debugPrint('Fel vid radering av chatt: $e');
      rethrow;
    }
  }

  // ✅ VIKTIGT: Denna MÅSTE vara publik (inget _) och returnera Future<void>
  Future<void> deleteConflictingChats(String requestId, String winningFixerId) async {
    try {
      // 1. Hämta ALLA rum för detta uppdrag
      final allRooms = await _client.from('chat_rooms')
          .select('id, user_a, user_b')
          .eq('request_id', requestId);

      for (final room in allRooms) {
        final String roomId = room['id'];
        final String userA = room['user_a'];
        final String userB = room['user_b'];

        // Om INGEN av parterna är den vinnande fixaren -> Radera rummet!
        // (Ägaren är alltid med, så vi kollar om FIXAREN är med)
        if (userA != winningFixerId && userB != winningFixerId) {
          debugPrint('🧹 Rensar konkurrerande chatt: $roomId');
          await deleteChat(roomId); // Återanvänder deleteChat för att städa bilder/videos också
        }
      }
    } catch (e) {
      debugPrint('⚠️ Kunde inte rensa konkurrerande chattar: $e');
    }
  }

  // ✅ NY FUNKTION: Lås chatten (sätt is_locked = true)
  Future<void> lockChatRoom(String requestId) async {
    try {
      debugPrint('🔒 Låser chatten för uppdrag $requestId');
      // Vi uppdaterar alla rum kopplade till detta uppdrag
      await _client.from('chat_rooms')
          .update({'is_locked': true})
          .eq('request_id', requestId);
    } catch (e) {
      debugPrint('⚠️ Kunde inte låsa chatten: $e');
    }
  }

  Future<void> _deleteFileFromStorageFromUrl(String url, String bucket) async {
    try {
      final uri = Uri.parse(url);
      final pathSegments = uri.pathSegments.map((e) => Uri.decodeComponent(e)).toList();
      final bucketIndex = pathSegments.indexOf(bucket);

      if (bucketIndex != -1 && bucketIndex + 1 < pathSegments.length) {
        final storagePath = pathSegments.sublist(bucketIndex + 1).join('/');
        await _client.storage.from(bucket).remove([storagePath]);
      }
    } catch (e) {
      debugPrint('❌ [Chat] Kunde inte radera fil: $e');
    }
  }

  Future<void> _sendPush(String receiverId, String roomId, String title, String body) async {
    try {
      await _client.functions.invoke('send-push-notification', body: {
        'user_id': receiverId,
        'title': title,
        'body': body,
        'data': {
          'chat_room_id': roomId,
          'click_action': 'FLUTTER_NOTIFICATION_CLICK'
        }
      });
    } catch (e) {
      debugPrint('Kunde inte skicka push-notis: $e');
    }
  }
}