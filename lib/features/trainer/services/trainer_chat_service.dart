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

  static const List<String> _seedConversationIds = [
    'trainer-georgia',
    'trainer-alex',
    'trainer-elena',
    'trainer-marcus',
    'trainer-georgia_david_kim',
    'trainer-georgia_sarah_jenkins',
    'trainer-georgia_priya_sharma',
    'trainer-georgia_marcus_lee',
  ];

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
    final now = DateTime.now();

    if (conversationId == 'trainer-georgia') {
      return [
        ChatMessage(
          id: 'seed_g_1',
          trainerId: conversationId,
          sender: 'trainer',
          senderName: 'Coach Georgia',
          text:
              'Welcome to Unit 45! I saw your recent workout logs in the app. Solid volume on barbell squats!',
          timestamp: now.subtract(const Duration(hours: 18)),
        ),
        ChatMessage(
          id: 'seed_g_2',
          trainerId: conversationId,
          sender: 'user',
          senderName: 'Anagh Sanil',
          text: 'Thanks Georgia! Working hard to hit depth and maintain brace.',
          timestamp: now.subtract(const Duration(hours: 17)),
        ),
        ChatMessage(
          id: 'seed_g_3',
          trainerId: conversationId,
          sender: 'trainer',
          senderName: 'Coach Georgia',
          text:
              'Exactly what we want. Book our 1-on-1 PT slot whenever you want to test your 3-rep max or optimize form!',
          timestamp: now.subtract(const Duration(hours: 16)),
        ),
      ];
    } else if (conversationId == 'trainer-georgia_david_kim') {
      return [
        ChatMessage(
          id: 'seed_dk_1',
          trainerId: conversationId,
          sender: 'trainer',
          senderName: 'Coach Georgia',
          text: 'Hey David! Great work hitting your deadlift target yesterday.',
          timestamp: now.subtract(const Duration(hours: 14)),
        ),
        ChatMessage(
          id: 'seed_dk_2',
          trainerId: conversationId,
          sender: 'user',
          senderName: 'David Kim',
          text: 'Thanks Coach! Grip felt rock solid with the chalk.',
          timestamp: now.subtract(const Duration(hours: 12)),
        ),
      ];
    } else if (conversationId == 'trainer-georgia_sarah_jenkins') {
      return [
        ChatMessage(
          id: 'seed_sj_1',
          trainerId: conversationId,
          sender: 'trainer',
          senderName: 'Coach Georgia',
          text: 'Hi Sarah! How are the glutes feeling after the Romanian deadlifts?',
          timestamp: now.subtract(const Duration(days: 1)),
        ),
        ChatMessage(
          id: 'seed_sj_2',
          trainerId: conversationId,
          sender: 'user',
          senderName: 'Sarah Jenkins',
          text: 'Definitely feeling it! Doing my hip stretches today.',
          timestamp: now.subtract(const Duration(hours: 20)),
        ),
      ];
    } else if (conversationId == 'trainer-alex') {
      return [
        ChatMessage(
          id: 'seed_a_1',
          trainerId: conversationId,
          sender: 'trainer',
          senderName: 'Coach Alex',
          text:
              'Hey athlete! Ready to push your VO2 max in HIIT Metabolic Blast this week?',
          timestamp: now.subtract(const Duration(days: 1)),
        ),
      ];
    } else if (conversationId == 'trainer-elena') {
      return [
        ChatMessage(
          id: 'seed_e_1',
          trainerId: conversationId,
          sender: 'trainer',
          senderName: 'Coach Elena',
          text:
              'Hi there! If your hamstrings or hips feel tight after leg day, join our Power Yoga & Deep Mobility session.',
          timestamp: now.subtract(const Duration(days: 2)),
        ),
      ];
    } else {
      return [
        ChatMessage(
          id: 'seed_m_1',
          trainerId: conversationId,
          sender: 'trainer',
          senderName: 'Coach Marcus',
          text:
              'Hey! We have high-cadence climb intervals scheduled in Spin Cycle. Come ready to sweat!',
          timestamp: now.subtract(const Duration(days: 2)),
        ),
      ];
    }
  }
}
