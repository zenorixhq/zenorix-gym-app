import 'package:flutter/material.dart';

class BadgeItem {
  final String id;
  final String title;
  final String category;
  final String description;
  final String requirement;
  final int xp;
  final bool isUnlocked;
  final double progress; // 0.0 to 1.0
  final String progressLabel;
  final DateTime? unlockedAt;
  final IconData icon;
  final Color accentColor;

  const BadgeItem({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.requirement,
    required this.xp,
    required this.isUnlocked,
    required this.progress,
    required this.progressLabel,
    this.unlockedAt,
    required this.icon,
    required this.accentColor,
  });

  BadgeItem copyWith({
    String? id,
    String? title,
    String? category,
    String? description,
    String? requirement,
    int? xp,
    bool? isUnlocked,
    double? progress,
    String? progressLabel,
    DateTime? unlockedAt,
    IconData? icon,
    Color? accentColor,
  }) {
    return BadgeItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      requirement: requirement ?? this.requirement,
      xp: xp ?? this.xp,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      progress: progress ?? this.progress,
      progressLabel: progressLabel ?? this.progressLabel,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      icon: icon ?? this.icon,
      accentColor: accentColor ?? this.accentColor,
    );
  }
}
