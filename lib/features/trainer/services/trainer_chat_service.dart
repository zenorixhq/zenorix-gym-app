import 'dart:convert';
import 'package:fitnessapp/core/sync/gym_sync_service.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatMessage {
  final String id;
  final String trainerId;
  final String sender; // 'user' (client) or 'trainer' (coach)
  final String text;
  final DateTime timestamp;
  final bool isRead;
  final String? senderName;

  const ChatMessage({
    required this.id,
    required this.trainerId,
    required this.sender,
    required this.text,
    required this.timestamp,
    this.isRead = true,
    this.senderName,
  });

  bool get isUser => sender == 'user';
  String get conversationId => trainerId;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      trainerId: (json['conversation_id'] ?? json['trainer_id']) as String,
      sender: json['sender'] as String,
      text: json['text'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isRead: json['is_read'] as bool? ?? true,
      senderName: json['sender_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trainer_id': trainerId,
      'conversation_id': trainerId,
      'sender': sender,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
      'is_read': isRead,
      if (senderName != null) 'sender_name': senderName,
    };
  }
}

class TrainerChatService {
  static const String _prefKeyPrefix = 'unit45_trainer_chat_';

  /// Reactive dictionary of conversationId -> `List<ChatMessage>`
  static final ValueNotifier<Map<String, List<ChatMessage>>> messagesNotifier =
      ValueNotifier<Map<String, List<ChatMessage>>>({});

  static bool _isInitialized = false;

  static const List<String> _seedConversationIds = [];

  static Map<String, dynamic> exportStateMap() {
    return {
      'conversations': messagesNotifier.value.map(
        (cid, msgs) => MapEntry(cid, msgs.map((m) => m.toJson()).toList()),
      ),
    };
  }

  static Future<void> importStateMap(dynamic data) async {
    if (data is Map && data['conversations'] is Map) {
      final incomingMap = data['conversations'] as Map;
      final merged = Map<String, List<ChatMessage>>.from(messagesNotifier.value);
      var changed = false;

      for (final entry in incomingMap.entries) {
        final cid = entry.key.toString();
        if (entry.value is! List) continue;
        final incomingMsgs = <ChatMessage>[];
        for (final item in entry.value as List) {
          if (item is Map) {
            try {
              incomingMsgs.add(ChatMessage.fromJson(Map<String, dynamic>.from(item)));
            } catch (_) {}
          }
        }
        if (incomingMsgs.isEmpty) continue;
        final existing = merged[cid] ?? getSeedMessagesFor(cid);
        final byId = <String, ChatMessage>{
          for (final m in existing) m.id: m,
          for (final m in incomingMsgs) m.id: m,
        };
        final combined = byId.values.toList()
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
        merged[cid] = combined;
        await _persist(cid, combined);
        changed = true;
      }

      if (changed) {
        messagesNotifier.value = merged;
        return;
      }
    }
    await _reloadFromPrefs();
  }

  static Future<void> _reloadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final Map<String, List<ChatMessage>> loaded =
          Map<String, List<ChatMessage>>.from(messagesNotifier.value);

      final allKeys = <String>{
        ..._seedConversationIds,
        ...prefs
            .getKeys()
            .where((k) => k.startsWith(_prefKeyPrefix))
            .map((k) => k.substring(_prefKeyPrefix.length)),
      };

      for (final cid in allKeys) {
        final raw = prefs.getString('$_prefKeyPrefix$cid');
        if (raw != null && raw.isNotEmpty) {
          try {
            final parsed = (jsonDecode(raw) as List)
                .map((item) => ChatMessage.fromJson(Map<String, dynamic>.from(item as Map)))
                .toList();
            final existing = loaded[cid] ?? const <ChatMessage>[];
            final byId = <String, ChatMessage>{
              for (final m in existing) m.id: m,
              for (final m in parsed) m.id: m,
            };
            loaded[cid] = byId.values.toList()
              ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
            continue;
          } catch (e) {
            debugPrint('Error parsing chat for $cid: $e');
          }
        }
        loaded.putIfAbsent(cid, () => getSeedMessagesFor(cid));
      }

      messagesNotifier.value = loaded;
    } catch (e) {
      debugPrint('TrainerChatService._reloadFromPrefs error: $e');
    }
  }

  /// Initialize chat service and load stored chats or pre-seeded conversations
  static Future<void> initialize() async {
    if (_isInitialized) {
      await _reloadFromPrefs();
      return;
    }
    _isInitialized = true;

    await _reloadFromPrefs();

    GymSyncService.registerModule(
      key: 'trainer_chat',
      exporter: exportStateMap,
      importer: importStateMap,
    );
    GymSyncService.registerHandler(_reloadFromPrefs);
  }

  static List<ChatMessage> getMessages(String conversationId) {
    return messagesNotifier.value[conversationId] ?? getSeedMessagesFor(conversationId);
  }

  /// Sends a message and triggers reactive auto-response from the other party
  static Future<void> sendMessage({
    required String trainerId,
    required String text,
    String sender = 'user',
    String? senderName,
    String? otherPartyName,
  }) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;

    final conversationId = trainerId;
    final newMsg = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}_$sender',
      trainerId: conversationId,
      sender: sender,
      senderName: senderName,
      text: cleanText,
      timestamp: DateTime.now(),
      isRead: true,
    );

    final current = Map<String, List<ChatMessage>>.from(messagesNotifier.value);
    final list = List<ChatMessage>.from(
      current[conversationId] ?? getSeedMessagesFor(conversationId),
    );
    list.add(newMsg);
    current[conversationId] = list;
    messagesNotifier.value = current;
    await _persist(conversationId, list);
    await GymSyncService.broadcast('trainer_chat_message');
  }

  static Future<void> _persist(String conversationId, List<ChatMessage> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(list.map((m) => m.toJson()).toList());
      await prefs.setString('$_prefKeyPrefix$conversationId', encoded);
    } catch (e) {
      debugPrint('Error persisting chat: $e');
    }
  }

  static List<ChatMessage> getSeedMessagesFor(String conversationId) {
    return const [];
  }
}
