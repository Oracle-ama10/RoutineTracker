import 'package:flutter/material.dart';

enum Category {
  health,
  work,
  personal,
  education,
  fitness,
  other,
}

extension CategoryExtension on Category {
  String get name {
    switch (this) {
      case Category.health: return 'Health';
      case Category.work: return 'Work';
      case Category.personal: return 'Personal';
      case Category.education: return 'Education';
      case Category.fitness: return 'Fitness';
      case Category.other: return 'Other';
    }
  }

  Color get color {
    switch (this) {
      case Category.health: return Colors.blue;
      case Category.work: return Colors.orange;
      case Category.personal: return Colors.purple;
      case Category.education: return Colors.green;
      case Category.fitness: return Colors.redAccent;
      case Category.other: return Colors.grey;
    }
  }

  IconData get icon {
    switch (this) {
      case Category.health: return Icons.favorite;
      case Category.work: return Icons.work;
      case Category.personal: return Icons.person;
      case Category.education: return Icons.book;
      case Category.fitness: return Icons.fitness_center;
      case Category.other: return Icons.category;
    }
  }
}

class Routine {
  final String id;
  final String title;
  final String description;
  final TimeOfDay time;
  final Category category;
  final List<int> daysOfWeek;
  final int? notificationId;
  final bool reminderEnabled;
  final int? reminderOffsetMinutes; // null = use global default from Profile, 0 = on time, 5/10/15 = lead time

  Routine({
    required this.id,
    required this.title,
    this.description = '',
    required this.time,
    required this.category,
    required this.daysOfWeek,
    this.notificationId,
    this.reminderEnabled = true,
    this.reminderOffsetMinutes,
  });

  Routine copyWith({
    String? id,
    String? title,
    String? description,
    TimeOfDay? time,
    Category? category,
    List<int>? daysOfWeek,
    int? notificationId,
    bool? reminderEnabled,
    int? reminderOffsetMinutes,
    bool nullifyOffset = false,
  }) {
    return Routine(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      time: time ?? this.time,
      category: category ?? this.category,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      notificationId: notificationId ?? this.notificationId,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderOffsetMinutes: nullifyOffset ? null : (reminderOffsetMinutes ?? this.reminderOffsetMinutes),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'hour': time.hour,
      'minute': time.minute,
      'category': category.index,
      'daysOfWeek': daysOfWeek,
      'notificationId': notificationId,
      'reminderEnabled': reminderEnabled,
      'reminderOffsetMinutes': reminderOffsetMinutes,
    };
  }

  factory Routine.fromJson(Map<String, dynamic> json) {
    return Routine(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      time: TimeOfDay(
        hour: json['hour'] as int? ?? 0,
        minute: json['minute'] as int? ?? 0,
      ),
      category: Category.values[json['category'] as int? ?? 0],
      daysOfWeek: List<int>.from(json['daysOfWeek'] as List? ?? [1, 2, 3, 4, 5, 6, 7]),
      notificationId: json['notificationId'] as int?,
      reminderEnabled: json['reminderEnabled'] as bool? ?? true,
      reminderOffsetMinutes: json['reminderOffsetMinutes'] as int?,
    );
  }
}

class Task {
  final String id;
  final String routineId;
  final DateTime date;
  bool isCompleted;

  Task({
    required this.id,
    required this.routineId,
    required this.date,
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'routineId': routineId,
      'date': date.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      routineId: json['routineId'] as String,
      date: DateTime.parse(json['date'] as String),
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}
