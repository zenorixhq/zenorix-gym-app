import 'dart:async';

import 'package:fitnessapp/features/ai_coach/presentation/widgets/mascot_stage.dart';
import 'package:fitnessapp/features/ai_coach/services/ai_action_dispatcher.dart';
import 'package:fitnessapp/features/ai_coach/services/ai_coach_service.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:flutter/material.dart';

class AiCoachSheet extends StatefulWidget {
  const AiCoachSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AiCoachSheet(),
    );
  }

  @override
  State<AiCoachSheet> createState() => _AiCoachSheetState();
}

class _ChatMessage {
  final bool isUser;
  final String text;
  final AiActionResult? receipt;

  const _ChatMessage({
    required this.isUser,
    required this.text,
    this.receipt,
  });
}

class _AiCoachSheetState extends State<AiCoachSheet> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<_ChatMessage> _messages = [];

  MascotMood _mood = MascotMood.idle;
  bool _sending = false;
  bool? _isLiveAi;

  Timer? _typingTimer;
  int _streamedChars = 0;

  @override
  void dispose() {
    _typingTimer?.cancel();
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  List<(String title, String subtitle, String prompt)> _buildProactiveCards() {
    final nutrition = NutritionService.todayTotalsNotifier.value;
    final cal = (nutrition['calories'] ?? 0).round();
    final protein = (nutrition['protein'] ?? 0).round();
    final inbody = InbodyService.latestRecordNotifier.value;
    final workoutsDone = WorkoutService.isTodayWorkoutCompleted;

    return [
      if (!workoutsDone)
        (
          'No workout logged today',
          'Build a quick 30-min Push session',
          'build 30 minute push workout',
        ),
      (
        'Daily Nutrition: $cal kcal · ${protein}g P',
        'Log a quick high-protein snack',
        'log 2 boiled eggs',
      ),
      (
        'InBody: ${inbody.weight.toStringAsFixed(1)} kg · ${inbody.bodyFatPercent.toStringAsFixed(1)}% fat',
        'Review my progress & next target',
        'How is my InBody?',
      ),
    ];
  }

  Future<void> _send(String prompt) async {
    final clean = prompt.trim();
    if (clean.isEmpty || _sending) return;
    _typingTimer?.cancel();
    _inputCtrl.clear();

    setState(() {
      _messages.add(_ChatMessage(isUser: true, text: clean));
      _mood = MascotMood.thinking;
      _sending = true;
    });
    _scrollToBottom();

    final res = await AiCoachService.ask(clean);
    if (!mounted) return;

    setState(() {
      _messages.add(
        _ChatMessage(isUser: false, text: res.reply, receipt: res.receipt),
      );
      _isLiveAi = res.isLiveAi;
      _sending = false;
      _streamedChars = 0;
      _mood = MascotMood.speaking;
    });
    _scrollToBottom();

    _streamReply(res.reply, endMood: res.mood);
  }

  void _streamReply(String fullText, {required String endMood}) {
    _typingTimer?.cancel();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion || fullText.isEmpty) {
      setState(() {
        _streamedChars = fullText.length;
        _mood = endMood == 'celebrating'
            ? MascotMood.celebrating
            : MascotMood.idle;
      });
      return;
    }

    _typingTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_streamedChars >= fullText.length) {
        timer.cancel();
        setState(() {
          _mood = endMood == 'celebrating'
              ? MascotMood.celebrating
              : MascotMood.idle;
        });
        return;
      }
      setState(() {
        _streamedChars = (_streamedChars + 2).clamp(0, fullText.length);
      });
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final proactive = _buildProactiveCards();

    return Container(
      height: MediaQuery.of(context).size.height * 0.84,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: Color(0xFFF8F7F9),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFD9D2DA),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text(
                      'Unit 45 Companion',
                      style: TextStyle(
                        fontFamily: 'ClashDisplay',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF171523),
                      ),
                    ),
                    if (_isLiveAi != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _isLiveAi!
                              ? const Color(0xFFECFDF5)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _isLiveAi! ? 'Gemini AI' : 'Offline Mode',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: _isLiveAi!
                                ? const Color(0xFF059669)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          MascotStage(
            mood: _mood,
            onTap: () {
              if (!_sending) {
                setState(() {
                  _mood = _mood == MascotMood.idle
                      ? MascotMood.celebrating
                      : MascotMood.idle;
                });
              }
            },
          ),
          const Divider(height: 1, color: Color(0xFFE5E5EA)),
          Expanded(
            child: _messages.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text(
                        'SUGGESTED FOR YOU NOW',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...proactive.map((card) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => _send(card.$3),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(0xFFE5E5EA),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          card.$1,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF171523),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          card.$2,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: Color(0xFF6221A8),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 14,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  )
                : ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, i) {
                      final msg = _messages[i];
                      final isLastAi = !msg.isUser && i == _messages.length - 1;
                      final visibleText = isLastAi && _mood == MascotMood.speaking
                          ? msg.text.substring(
                              0,
                              _streamedChars.clamp(0, msg.text.length),
                            )
                          : msg.text;
                      final showReceipt = msg.receipt != null &&
                          (!isLastAi || _mood != MascotMood.speaking);

                      return Align(
                        alignment: msg.isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.78,
                          ),
                          decoration: BoxDecoration(
                            color: msg.isUser
                                ? const Color(0xFF6221A8)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: msg.isUser
                                ? null
                                : Border.all(color: const Color(0xFFE5E5EA)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                visibleText,
                                style: TextStyle(
                                  fontFamily: 'Satoshi',
                                  fontSize: 14,
                                  height: 1.4,
                                  color: msg.isUser
                                      ? Colors.white
                                      : const Color(0xFF171523),
                                ),
                              ),
                              if (showReceipt) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1EAFB),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        size: 16,
                                        color: Color(0xFF6221A8),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              msg.receipt!.receiptTitle,
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF171523),
                                              ),
                                            ),
                                            Text(
                                              msg.receipt!.receiptSubtitle,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: Color(0xFF522270),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              if (!msg.isUser) ...[
                                const SizedBox(height: 4),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: GestureDetector(
                                    onTap: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Response flagged for review.',
                                          ),
                                        ),
                                      );
                                    },
                                    child: const Icon(
                                      Icons.flag_outlined,
                                      size: 14,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputCtrl,
                    onSubmitted: _send,
                    decoration: InputDecoration(
                      hintText: 'Ask or tell Unit 45 AI...',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xFFE5E5EA)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 48,
                  width: 48,
                  child: ElevatedButton(
                    onPressed: _sending ? null : () => _send(_inputCtrl.text),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: const Color(0xFF6221A8),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Icon(Icons.send_rounded, size: 18),
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              'Unit 45 AI provides fitness & nutrition guidance, not medical advice.',
              style: TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
            ),
          ),
        ],
      ),
    );
  }
}
