import 'dart:convert';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:fitnessapp/features/trainer/data/gym_classes_data.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/booking_bottom_sheet.dart';
import 'package:fitnessapp/features/trainer/services/trainer_chat_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TrainerChatScreen extends StatefulWidget {
  final TrainerProfile trainer;
  final String? clientName;

  const TrainerChatScreen({
    super.key,
    required this.trainer,
    this.clientName,
  });

  @override
  State<TrainerChatScreen> createState() => _TrainerChatScreenState();
}

class _TrainerChatScreenState extends State<TrainerChatScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool get _isCoach => widget.clientName != null || AuthService.isTrainer;

  String get _conversationId {
    if (widget.clientName != null && widget.clientName!.trim().isNotEmpty) {
      final slug = widget.clientName!.trim().toLowerCase().replaceAll(' ', '_');
      if (slug.contains('anagh')) {
        // Shared conversation between Coach and primary client Anagh Sanil
        return widget.trainer.id;
      }
      return '${widget.trainer.id}_$slug';
    }
    final activeName = UserProfileService.currentProfile.fullName.trim().toLowerCase();
    if (activeName.isNotEmpty && !activeName.contains('anagh')) {
      final candidate = '${widget.trainer.id}_${activeName.replaceAll(' ', '_')}';
      if (TrainerChatService.messagesNotifier.value.containsKey(candidate)) {
        return candidate;
      }
    }
    return widget.trainer.id;
  }

  final List<String> _quickPrompts = [
    'Can you review my form?',
    'What should I eat before our session?',
    'My legs feel really sore today.',
    'Ready for our slot! 💪',
    'Can we adjust the workout schedule?',
  ];

  List<String> get _prompts => _isCoach
      ? [
          'Great form on your session today! 🔥',
          'Make sure you hit your protein target.',
          'Take rest tomorrow to let muscles recover.',
          'Ready for our next session! 💪',
          'Check out your updated workout plan in the app.',
        ]
      : _quickPrompts;

  @override
  void initState() {
    super.initState();
    TrainerChatService.initialize();
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleSend([String? textOverride]) async {
    final text = textOverride ?? _msgController.text;
    if (text.trim().isEmpty) return;

    if (textOverride == null) {
      _msgController.clear();
    }

    final profileName = UserProfileService.currentProfile.fullName.trim();
    final myName = _isCoach
        ? (profileName.isNotEmpty
            ? (profileName.toLowerCase().startsWith('coach') ? profileName : 'Coach $profileName')
            : widget.trainer.name)
        : (profileName.isNotEmpty
            ? profileName
            : (AuthService.displayName.contains('Georgia')
                ? 'Anagh Sanil'
                : AuthService.displayName));

    final otherName = _isCoach ? (widget.clientName ?? 'Member') : widget.trainer.name;

    await TrainerChatService.sendMessage(
      trainerId: _conversationId,
      text: text,
      sender: _isCoach ? 'trainer' : 'user',
      senderName: myName,
      otherPartyName: otherName,
    );
    _scrollToBottom();
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $ampm';
  }

  Widget _buildAvatarImage(String url, {double size = 38}) {
    if (url.startsWith('data:image')) {
      try {
        final commaIdx = url.indexOf(',');
        final b64 = commaIdx != -1 ? url.substring(commaIdx + 1) : url;
        return Image.memory(
          base64Decode(b64),
          width: size,
          height: size,
          fit: BoxFit.cover,
        );
      } catch (_) {}
    }
    return Image.network(
      url,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        width: size,
        height: size,
        color: const Color(0xFF7C3AED),
        child: Center(
          child: Text(
            widget.trainer.name[0],
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  bool get _isDefaultClientTarget {
    final target = widget.clientName?.trim().toLowerCase() ?? '';
    if (target.isEmpty) return false;
    final activeClientName = UserProfileService.currentProfile.fullName.trim().toLowerCase();
    return target.contains('anagh') ||
        (activeClientName.isNotEmpty && !UserProfileService.currentProfile.isTrainer && target == activeClientName);
  }

  Widget _buildTrainerAvatar({required double size}) {
    final isPrimaryCoach = widget.trainer.id == 'trainer-georgia' ||
        widget.trainer.name.toLowerCase().contains('georgia');
    if (_isCoach || isPrimaryCoach) {
      return ValueListenableBuilder<String>(
        valueListenable: ProfileImageService.coachAvatarNotifier,
        builder: (context, coachUrl, _) {
          final resolved = coachUrl.isNotEmpty ? coachUrl : widget.trainer.imageUrl;
          return ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.full),
            child: _buildAvatarImage(resolved, size: size),
          );
        },
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.full),
      child: _buildAvatarImage(widget.trainer.imageUrl, size: size),
    );
  }

  Widget _buildClientOrInitialsAvatar({required double size}) {
    if (_isDefaultClientTarget) {
      return ValueListenableBuilder<String>(
        valueListenable: ProfileImageService.avatarNotifier,
        builder: (context, avatarUrl, _) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.full),
            child: _buildAvatarImage(
              avatarUrl.isNotEmpty ? avatarUrl : ProfileImageService.defaultAvatar,
              size: size,
            ),
          );
        },
      );
    }

    final initials = widget.clientName != null && widget.clientName!.isNotEmpty
        ? widget.clientName!.split(' ').map((s) => s.isNotEmpty ? s[0] : '').take(2).join()
        : 'M';

    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(0xFFEDE9FE),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            fontSize: size >= 34 ? 14 : 11,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF7C3AED),
            fontFamily: 'ClashDisplay',
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderAvatar() {
    if (_isCoach) {
      return _buildClientOrInitialsAvatar(size: 38);
    }
    return _buildTrainerAvatar(size: 38);
  }

  Widget _buildIncomingAvatar() {
    if (_isCoach) {
      return _buildClientOrInitialsAvatar(size: 28);
    }
    return _buildTrainerAvatar(size: 28);
  }

  Widget _buildOutgoingAvatar() {
    if (_isCoach) {
      return _buildTrainerAvatar(size: 26);
    }
    return ValueListenableBuilder<String>(
      valueListenable: ProfileImageService.avatarNotifier,
      builder: (context, avatarUrl, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.full),
          child: _buildAvatarImage(
            avatarUrl.isNotEmpty ? avatarUrl : ProfileImageService.defaultAvatar,
            size: 26,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF0F172A),
            size: 20,
          ),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            Stack(
              children: [
                _buildHeaderAvatar(),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          _isCoach
                              ? 'Chat: ${widget.clientName ?? 'Member'}'
                              : widget.trainer.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: Color(0xFF0F172A),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.verified_rounded,
                        size: 14,
                        color: Color(0xFF7C3AED),
                      ),
                    ],
                  ),
                  Text(
                    _isCoach
                        ? '1-on-1 PT Direct Line · Active Member'
                        : 'Online · ${widget.trainer.badgeText}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (!_isCoach)
            IconButton(
              tooltip: 'Book PT Slot',
              onPressed: () {
                final ptClass = availableGymClasses.firstWhere(
                  (c) => c.category.toUpperCase() == 'PT',
                  orElse: () => availableGymClasses.first,
                );
                BookingBottomSheet.show(context: context, classItem: ptClass);
              },
              icon: const Icon(
                Icons.calendar_month_rounded,
                color: Color(0xFF7C3AED),
                size: 22,
              ),
            )
          else
            IconButton(
              tooltip: 'Member Details',
              onPressed: () => context.pop(),
              icon: const Icon(
                Icons.person_outline_rounded,
                color: Color(0xFF7C3AED),
                size: 22,
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Specialty Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: const Color(0xFFEDE9FE),
              child: Row(
                children: [
                  Icon(
                    _isCoach ? Icons.sports_rounded : Icons.fitness_center_rounded,
                    size: 14,
                    color: const Color(0xFF7C3AED),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _isCoach
                          ? 'Coaching channel · Unit 45 Fitness Academy'
                          : '${widget.trainer.role} • ${widget.trainer.experience}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6D28D9),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            // Chat Messages Stream
            Expanded(
              child: ValueListenableBuilder<Map<String, List<ChatMessage>>>(
                valueListenable: TrainerChatService.messagesNotifier,
                builder: (context, allMap, _) {
                  final messages = allMap[_conversationId] ?? [];

                  if (messages.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 40,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _isCoach
                                ? 'Start a conversation with ${widget.clientName ?? 'Member'}'
                                : 'Start a conversation with ${widget.trainer.shortName}',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (_scrollController.hasClients) {
                      _scrollController.jumpTo(
                        _scrollController.position.maxScrollExtent,
                      );
                    }
                  });

                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      final isMe = _isCoach
                          ? (msg.sender == 'trainer')
                          : (msg.sender == 'user');

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          mainAxisAlignment: isMe
                              ? MainAxisAlignment.end
                              : MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (!isMe) ...[
                              _buildIncomingAvatar(),
                              const SizedBox(width: 8),
                            ],
                            Flexible(
                              child: Container(
                                constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.of(context).size.width * 0.75,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isMe
                                      ? const Color(0xFF7C3AED)
                                      : Colors.white,
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(AppRadii.lg),
                                    topRight: const Radius.circular(AppRadii.lg),
                                    bottomLeft: Radius.circular(
                                      isMe ? AppRadii.lg : 2,
                                    ),
                                    bottomRight: Radius.circular(
                                      isMe ? 2 : AppRadii.lg,
                                    ),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.04),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                  border: isMe
                                      ? null
                                      : Border.all(
                                          color: const Color(0xFFE2E8F0),
                                        ),
                                ),
                                child: Column(
                                  crossAxisAlignment: isMe
                                      ? CrossAxisAlignment.end
                                      : CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      msg.text,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w400,
                                        height: 1.35,
                                        color: isMe
                                            ? Colors.white
                                            : const Color(0xFF1E293B),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatTime(msg.timestamp),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                        color: isMe
                                            ? Colors.white.withValues(alpha: 0.7)
                                            : const Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (isMe) ...[
                              const SizedBox(width: 8),
                              _buildOutgoingAvatar(),
                            ],
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // Quick Prompt Chips
            Container(
              height: 40,
              margin: const EdgeInsets.only(bottom: 6),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _prompts.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final prompt = _prompts[index];
                  return ActionChip(
                    label: Text(
                      prompt,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF475569),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.full),
                    ),
                    onPressed: () => _handleSend(prompt),
                  );
                },
              ),
            ),

            // Input Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(AppRadii.full),
                      ),
                      child: TextField(
                        controller: _msgController,
                        onSubmitted: (_) => _handleSend(),
                        textInputAction: TextInputAction.send,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF0F172A),
                        ),
                        decoration: InputDecoration(
                          hintText: _isCoach
                              ? 'Message ${widget.clientName ?? 'Member'}...'
                              : 'Message ${widget.trainer.shortName}...',
                          hintStyle: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF94A3B8),
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _handleSend,
                    borderRadius: BorderRadius.circular(AppRadii.full),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFF7C3AED),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
