import 'package:flutter/material.dart';

class HabitBadge {
  final String id;
  final String titleTh;
  final String titleEn;
  final String descriptionTh;
  final String descriptionEn;
  final IconData icon;
  final Color color;

  const HabitBadge({
    required this.id,
    required this.titleTh,
    required this.titleEn,
    required this.descriptionTh,
    required this.descriptionEn,
    required this.icon,
    required this.color,
  });

  String title(bool isThai) => isThai ? titleTh : titleEn;
  String description(bool isThai) => isThai ? descriptionTh : descriptionEn;

  static const List<HabitBadge> allBadges = [
    HabitBadge(
      id: 'first_step',
      titleTh: 'ก้าวแรก 🏅',
      titleEn: 'First Step 🏅',
      descriptionTh: 'สร้างกิจกรรมแรกสำเร็จ',
      descriptionEn: 'Create your first habit',
      icon: Icons.emoji_events_rounded,
      color: Colors.amber,
    ),
    HabitBadge(
      id: 'on_fire',
      titleTh: 'ไฟลุก 🔥',
      titleEn: 'On Fire 🔥',
      descriptionTh: 'ทำครบ 100% ต่อเนื่อง 3 วัน',
      descriptionEn: 'Reach 100% completion 3 days in a row',
      icon: Icons.local_fire_department_rounded,
      color: Colors.orangeAccent,
    ),
    HabitBadge(
      id: 'unstoppable',
      titleTh: 'ไม่มีหยุด ⚡',
      titleEn: 'Unstoppable ⚡',
      descriptionTh: 'ทำครบ 100% ต่อเนื่อง 7 วัน',
      descriptionEn: 'Reach 100% completion 7 days in a row',
      icon: Icons.bolt_rounded,
      color: Colors.cyanAccent,
    ),
    HabitBadge(
      id: 'perfect_week',
      titleTh: 'สัปดาห์สมบูรณ์แบบ 🌟',
      titleEn: 'Perfect Week 🌟',
      descriptionTh: 'ทำครบ 100% ครบทั้ง 7 วันของสัปดาห์',
      descriptionEn: 'Achieve 100% completion for a full week',
      icon: Icons.star_rounded,
      color: Colors.purpleAccent,
    ),
  ];
}

class UnlockedBadgeRecord {
  final String badgeId;
  final DateTime unlockedAt;

  UnlockedBadgeRecord({
    required this.badgeId,
    required this.unlockedAt,
  });

  Map<String, dynamic> toJson() => {
        'badgeId': badgeId,
        'unlockedAt': unlockedAt.toIso8601String(),
      };

  factory UnlockedBadgeRecord.fromJson(Map<String, dynamic> json) {
    return UnlockedBadgeRecord(
      badgeId: json['badgeId'] as String,
      unlockedAt: DateTime.parse(json['unlockedAt'] as String),
    );
  }
}
