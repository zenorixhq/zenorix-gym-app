import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatMessage {
  final String id;
  final String trainerId;
  final String sender; // 'user' or 'trainer'
  final String text;
  final DateTime timestamp;
  final bool isRead;

  const ChatMessage({
    required this.id,
    required this.trainerId,
    required this.sender,
    required this.text,
    required this.timestamp,
    this.isRead = true,
  });

  bool get isUser => sender == 'user';

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      trainerId: json['trainer_id'] as String,
      sender: json['sender'] as String,
      text: json['text'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isRead: json['is_read'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trainer_id': trainerId,
      'sender': sender,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
      'is_read': isRead,
    };
  }
}

class TrainerChatService {
  static const String _prefKeyPrefix = 'unit45_trainer_chat_';

  /// Reactive dictionary of trainerId -> `List<ChatMessage>`
  static final ValueNotifier<Map<String, List<ChatMessage>>> messagesNotifier =
      ValueNotifier<Map<String, List<ChatMessage>>>({});

  static bool _isInitialized = false;

  /// Initialize chat service and load stored chats or pre-seeded conversations
  static Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;

    final prefs = await SharedPreferences.getInstance();
    final Map<String, List<ChatMessage>> loaded = {};

    final trainerIds = [
      'trainer-georgia',
      'trainer-alex',
      'trainer-elena',
      'trainer-marcus',
    ];

    for (final tid in trainerIds) {
      final raw = prefs.getString('$_prefKeyPrefix$tid');
      if (raw != null && raw.isNotEmpty) {
        try {
          final list = (jsonDecode(raw) as List)
              .map((item) => ChatMessage.fromJson(item as Map<String, dynamic>))
              .toList();
          loaded[tid] = list;
          continue;
        } catch (e) {
          debugPrint('Error parsing chat for $tid: $e');
        }
      }

      // Default pre-seeded conversations
      loaded[tid] = _getSeedMessagesFor(tid);
    }

    messagesNotifier.value = loaded;
  }

  static List<ChatMessage> getMessages(String trainerId) {
    return messagesNotifier.value[trainerId] ?? [];
  }

  static Future<void> sendMessage({
    required String trainerId,
    required String text,
  }) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;

    final userMsg = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      trainerId: trainerId,
      sender: 'user',
      text: cleanText,
      timestamp: DateTime.now(),
      isRead: true,
    );

    final current = Map<String, List<ChatMessage>>.from(messagesNotifier.value);
    final list = List<ChatMessage>.from(current[trainerId] ?? []);
    list.add(userMsg);
    current[trainerId] = list;
    messagesNotifier.value = current;
    await _persist(trainerId, list);

    // Simulate coach reading and replying
    _simulateCoachReply(trainerId, cleanText);
  }

  static void _simulateCoachReply(String trainerId, String userPrompt) {
    Future.delayed(const Duration(milliseconds: 1400), () async {
      final replyText = _generateCoachResponse(trainerId, userPrompt);
      final coachMsg = ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}_coach',
        trainerId: trainerId,
        sender: 'trainer',
        text: replyText,
        timestamp: DateTime.now(),
        isRead: true,
      );

      final current =
          Map<String, List<ChatMessage>>.from(messagesNotifier.value);
      final list = List<ChatMessage>.from(current[trainerId] ?? []);
      list.add(coachMsg);
      current[trainerId] = list;
      messagesNotifier.value = current;
      await _persist(trainerId, list);
    });
  }

  static String _generateCoachResponse(String trainerId, String text) {
    final lower = text.toLowerCase();

    if (lower.contains('sore') || lower.contains('pain') || lower.contains('hurt')) {
      return 'Take it easy today! Foam roll, do 10 mins of gentle mobility, and hydrate. We can lower the working weights when we hit the gym floor.';
    }
    if (lower.contains('food') || lower.contains('diet') || lower.contains('protein') || lower.contains('eat')) {
      return 'Aim for 1.6-2g of protein per kg of bodyweight! Keep your carbs centered around your workout window for maximum glycogen replenishment.';
    }
    if (lower.contains('ready') || lower.contains('time') || lower.contains('slot') || lower.contains('tomorrow')) {
      return 'Locked in on my schedule! Bring your lifting shoes, water bottle, and get 8 hours of solid sleep tonight. See you on the floor! 💪';
    }
    if (lower.contains('hi') || lower.contains('hey') || lower.contains('hello')) {
      return 'Hey there! How is your training feeling this week? Any PRs or exercises you want to hone in on?';
    }

    if (trainerId == 'trainer-georgia') {
      return 'Great focus! Remember: progressive overload is about consistent form, not just adding weight every session. You got this! 🏋️‍♀️';
    } else if (trainerId == 'trainer-alex') {
      return 'Keep that heart rate up! Interval recovery is where the cardiovascular adaptation happens. Finish strong! ⚡';
    } else if (trainerId == 'trainer-elena') {
      return 'Remember to breathe through every movement. Mobility creates longevity in your strength training. Namaste! 🧘‍♀️';
    } else {
      return 'Maintain your cadence and push through the threshold resistance! See you in the saddle. 🚴‍♂️';
    }
  }

  static Future<void> _persist(String trainerId, List<ChatMessage> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(list.map((m) => m.toJson()).toList());
      await prefs.setString('$_prefKeyPrefix$trainerId', encoded);
    } catch (e) {
      debugPrint('Error persisting chat: $e');
    }
  }

  static List<ChatMessage> _getSeedMessagesFor(String trainerId) {
    final now = DateTime.now();

    if (trainerId == 'trainer-georgia') {
      return [
        ChatMessage(
          id: 'seed_g_1',
          trainerId: trainerId,
          sender: 'trainer',
          text:
              'Welcome to Unit 45! I saw your recent workout logs in the app. Solid volume on barbell squats!',
          timestamp: now.subtract(const Duration(hours: 18)),
        ),
        ChatMessage(
          id: 'seed_g_2',
          trainerId: trainerId,
          sender: 'user',
          text: 'Thanks Georgia! Working hard to hit depth and maintain brace.',
          timestamp: now.subtract(const Duration(hours: 17)),
        ),
        ChatMessage(
          id: 'seed_g_3',
          trainerId: trainerId,
          sender: 'trainer',
          text:
              'Exactly what we want. Book our 1-on-1 PT slot whenever you want to test your 3-rep max or optimize form!',
          timestamp: now.subtract(const Duration(hours: 16)),
        ),
      ];
    } else if (trainerId == 'trainer-alex') {
      return [
        ChatMessage(
          id: 'seed_a_1',
          trainerId: trainerId,
          sender: 'trainer',
          text:
              'Hey athlete! Ready to push your VO2 max in HIIT Metabolic Blast this week?',
          timestamp: now.subtract(const Duration(days: 1)),
        ),
      ];
    } else if (trainerId == 'trainer-elena') {
      return [
        ChatMessage(
          id: 'seed_e_1',
          trainerId: trainerId,
          sender: 'trainer',
          text:
              'Hi there! If your hamstrings or hips feel tight after leg day, join our Power Yoga & Deep Mobility session.',
          timestamp: now.subtract(const Duration(days: 2)),
        ),
      ];
    } else {
      return [
        ChatMessage(
          id: 'seed_m_1',
          trainerId: trainerId,
          sender: 'trainer',
          text:
              'Hey! We have high-cadence climb intervals scheduled in Spin Cycle. Come ready to sweat!',
          timestamp: now.subtract(const Duration(days: 2)),
        ),
      ];
    }
  }
}
