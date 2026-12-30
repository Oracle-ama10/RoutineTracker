import 'package:flutter/material.dart';
import '../models/routine.dart';
import '../models/badge.dart';
import 'package:intl/intl.dart';
import 'dart:math';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

enum AppLanguage { thai, english }

class RoutineProvider with ChangeNotifier {
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  AppLanguage _language = AppLanguage.thai;
  AppLanguage get language => _language;

  Color _themeColor = const Color(0xFF448AFF); // Default BlueAccent
  Color get themeColor => _themeColor;

  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  int _notificationLeadTime = 0; // minutes early
  int get notificationLeadTime => _notificationLeadTime;

  bool _morningSummaryEnabled = true;
  bool get morningSummaryEnabled => _morningSummaryEnabled;
  TimeOfDay _morningSummaryTime = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay get morningSummaryTime => _morningSummaryTime;

  bool _eveningSummaryEnabled = false;
  bool get eveningSummaryEnabled => _eveningSummaryEnabled;
  TimeOfDay _eveningSummaryTime = const TimeOfDay(hour: 20, minute: 0);
  TimeOfDay get eveningSummaryTime => _eveningSummaryTime;

  bool _streakNotificationsEnabled = true;
  bool get streakNotificationsEnabled => _streakNotificationsEnabled;

  bool _alertSoundEnabled = true;
  bool get alertSoundEnabled => _alertSoundEnabled;

  bool _vibrationEnabled = true;
  bool get vibrationEnabled => _vibrationEnabled;

  double _weeklyGoalPercent = 1.0; // Default 100%
  double get weeklyGoalPercent => _weeklyGoalPercent;

  final List<String> _motivationsEn = [
    "Stay focused, stay consistent!",
    "Every small step counts.",
    "You are doing great today!",
    "Success is a habit, keep it up.",
    "Don't stop until you're proud.",
  ];

  final List<String> _motivationsTh = [
    "จดจ่อเข้าไว้ และทำอย่างสม่ำเสมอนะ!",
    "ทุกก้าวเล็กๆ ล้วนมีความหมาย",
    "วันนี้คุณทำได้ดีมากแล้ว!",
    "ความสำเร็จคือวินัย ทำต่อไปนะ",
    "อย่าหยุดจนกว่าคุณจะภูมิใจในตัวเอง",
  ];
  
  String _currentMotivation = "ยินดีต้อนรับสู่เครื่องมือติดตามของคุณ!";
  String get currentMotivation => _currentMotivation;

  List<Routine> _routines = [
    Routine(id: '1', title: 'นั่งสมาธิตอนเช้า', time: const TimeOfDay(hour: 7, minute: 0), category: Category.health, daysOfWeek: [1, 2, 3, 4, 5, 6, 7]),
    Routine(id: '2', title: 'ออกกำลังกายประจำวัน', time: const TimeOfDay(hour: 8, minute: 30), category: Category.fitness, daysOfWeek: [1, 2, 3, 4, 5, 6, 7]),
    Routine(id: '3', title: 'ช่วงเวลาทำงานจริงจัง', time: const TimeOfDay(hour: 10, minute: 0), category: Category.work, daysOfWeek: [1, 2, 3, 4, 5]),
    Routine(id: '4', title: 'อ่านหนังสือ 20 หน้า', time: const TimeOfDay(hour: 21, minute: 0), category: Category.education, daysOfWeek: [1, 2, 3, 4, 5, 6, 7]),
  ];

  final List<Task> _tasks = [];
  final Map<String, double> _weeklyHistory = {};
  final Map<String, DateTime> _unlockedBadges = {};

  List<Routine> get routines => [..._routines];
  Map<String, DateTime> get unlockedBadges => Map.unmodifiable(_unlockedBadges);

  RoutineProvider() {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isDarkMode = prefs.getBool('isDarkMode') ?? false;
      _notificationsEnabled = prefs.getBool('notificationsEnabled') ?? true;
      _notificationLeadTime = prefs.getInt('notificationLeadTime') ?? 0;
      _weeklyGoalPercent = prefs.getDouble('weeklyGoalPercent') ?? 1.0;
      
      final langIndex = prefs.getInt('language') ?? 0;
      _language = AppLanguage.values[langIndex.clamp(0, AppLanguage.values.length - 1)];

      final colorVal = prefs.getInt('themeColor');
      if (colorVal != null) {
        _themeColor = Color(colorVal);
      }

      final routinesStr = prefs.getString('routines');
      if (routinesStr != null) {
        final List<dynamic> decoded = jsonDecode(routinesStr);
        _routines = decoded.map((item) => Routine.fromJson(item as Map<String, dynamic>)).toList();
      }

      final tasksStr = prefs.getString('tasks');
      if (tasksStr != null) {
        final List<dynamic> decoded = jsonDecode(tasksStr);
        _tasks.clear();
        _tasks.addAll(decoded.map((item) => Task.fromJson(item as Map<String, dynamic>)));
      }

      final historyStr = prefs.getString('weeklyHistory');
      if (historyStr != null) {
        final Map<String, dynamic> decoded = jsonDecode(historyStr);
        _weeklyHistory.clear();
        decoded.forEach((key, value) {
          _weeklyHistory[key] = (value as num).toDouble();
        });
      }

      final badgesStr = prefs.getString('unlockedBadges');
      if (badgesStr != null) {
        final Map<String, dynamic> decoded = jsonDecode(badgesStr);
        _unlockedBadges.clear();
        decoded.forEach((key, value) {
          _unlockedBadges[key] = DateTime.parse(value as String);
        });
      }

      checkAndUnlockBadges();
      _rescheduleAll();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading from prefs: $e');
    }
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isDarkMode', _isDarkMode);
      await prefs.setBool('notificationsEnabled', _notificationsEnabled);
      await prefs.setInt('notificationLeadTime', _notificationLeadTime);
      await prefs.setDouble('weeklyGoalPercent', _weeklyGoalPercent);
      await prefs.setInt('language', _language.index);
      await prefs.setInt('themeColor', _themeColor.toARGB32());

      final routinesJson = jsonEncode(_routines.map((r) => r.toJson()).toList());
      await prefs.setString('routines', routinesJson);

      final tasksJson = jsonEncode(_tasks.map((t) => t.toJson()).toList());
      await prefs.setString('tasks', tasksJson);

      final historyJson = jsonEncode(_weeklyHistory);
      await prefs.setString('weeklyHistory', historyJson);

      final badgesMap = _unlockedBadges.map((k, v) => MapEntry(k, v.toIso8601String()));
      await prefs.setString('unlockedBadges', jsonEncode(badgesMap));
    } catch (e) {
      debugPrint('Error saving to prefs: $e');
    }
  }

  bool isBadgeUnlocked(String badgeId) => _unlockedBadges.containsKey(badgeId);
  DateTime? getBadgeUnlockedDate(String badgeId) => _unlockedBadges[badgeId];

  void checkAndUnlockBadges([BuildContext? context]) {
    List<HabitBadge> newlyUnlocked = [];

    // 1. First Step: Has at least 1 routine
    if (_routines.isNotEmpty && !_unlockedBadges.containsKey('first_step')) {
      _unlockedBadges['first_step'] = DateTime.now();
      newlyUnlocked.add(HabitBadge.allBadges.firstWhere((b) => b.id == 'first_step'));
    }

    // Streak calculation
    int streak = getStreak();

    // 2. On Fire: streak >= 3
    if (streak >= 3 && !_unlockedBadges.containsKey('on_fire')) {
      _unlockedBadges['on_fire'] = DateTime.now();
      newlyUnlocked.add(HabitBadge.allBadges.firstWhere((b) => b.id == 'on_fire'));
    }

    // 3. Unstoppable: streak >= 7
    if (streak >= 7 && !_unlockedBadges.containsKey('unstoppable')) {
      _unlockedBadges['unstoppable'] = DateTime.now();
      newlyUnlocked.add(HabitBadge.allBadges.firstWhere((b) => b.id == 'unstoppable'));
    }

    // 4. Perfect Week: check if all 7 days of current week (Mon-Sun) have completionRate >= 1.0
    if (!_unlockedBadges.containsKey('perfect_week')) {
      final now = DateTime.now();
      final monday = now.subtract(Duration(days: now.weekday - 1));
      bool perfect = true;
      for (int i = 0; i < 7; i++) {
        final day = monday.add(Duration(days: i));
        if (day.isAfter(now)) {
          perfect = false;
          break;
        }
        if (getCompletionRateForDate(day) < 1.0) {
          perfect = false;
          break;
        }
      }
      if (perfect) {
        _unlockedBadges['perfect_week'] = DateTime.now();
        newlyUnlocked.add(HabitBadge.allBadges.firstWhere((b) => b.id == 'perfect_week'));
      }
    }

    if (newlyUnlocked.isNotEmpty) {
      _saveToPrefs();
      if (context != null && context.mounted) {
        final isThai = _language == AppLanguage.thai;
        for (var badge in newlyUnlocked) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(badge.icon, color: Colors.amber),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      isThai 
                        ? 'ปลดล็อกเหรียญรางวัล: ${badge.titleTh} 🎉' 
                        : 'Unlocked Badge: ${badge.titleEn} 🎉',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              backgroundColor: Colors.purple.shade700,
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              margin: const EdgeInsets.all(20),
            ),
          );
        }
      }
    }
  }

  void generateRandomMotivation() {
    final list = _language == AppLanguage.thai ? _motivationsTh : _motivationsEn;
    _currentMotivation = list[Random().nextInt(list.length)];
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _saveToPrefs();
    notifyListeners();
  }

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    if (!_notificationsEnabled) {
      NotificationService().cancelAllNotifications();
    } else {
      _rescheduleAll();
    }
    _saveToPrefs();
    notifyListeners();
  }

  void setNotificationLeadTime(int minutes) {
    _notificationLeadTime = minutes;
    _rescheduleAll();
    _saveToPrefs();
    notifyListeners();
  }

  void toggleMorningSummary(bool val) {
    _morningSummaryEnabled = val;
    _rescheduleAll();
    _saveToPrefs();
    notifyListeners();
  }

  void toggleEveningSummary(bool val) {
    _eveningSummaryEnabled = val;
    _rescheduleAll();
    _saveToPrefs();
    notifyListeners();
  }

  void toggleStreakNotifications(bool val) {
    _streakNotificationsEnabled = val;
    _saveToPrefs();
    notifyListeners();
  }

  void toggleAlertSound(bool val) {
    _alertSoundEnabled = val;
    _rescheduleAll();
    _saveToPrefs();
    notifyListeners();
  }

  void toggleVibration(bool val) {
    _vibrationEnabled = val;
    _rescheduleAll();
    _saveToPrefs();
    notifyListeners();
  }

  void _rescheduleAll() {
    NotificationService().cancelAllNotifications();
    if (!_notificationsEnabled) return;
    
    for (var routine in _routines) {
      _scheduleRoutineNotification(routine);
    }
  }

  int? resolveReminderOffset(Routine routine) {
    if (!_notificationsEnabled) return null;
    if (!routine.reminderEnabled) return null;
    return routine.reminderOffsetMinutes ?? _notificationLeadTime;
  }

  void _scheduleRoutineNotification(Routine routine) {
    final notificationId = routine.notificationId ?? routine.id.hashCode;
    final offset = resolveReminderOffset(routine);
    
    if (offset == null) {
      NotificationService().cancelNotification(notificationId);
      return;
    }
    
    final scheduledTime = _calculateLeadTime(routine.time, offset);
    
    NotificationService().scheduleNotification(
      id: notificationId,
      title: _language == AppLanguage.thai ? 'ถึงเวลาแล้ว!' : 'Time is up!',
      body: _language == AppLanguage.thai 
          ? 'ได้เวลาทำกิจกรรม "${routine.title}" แล้วนะ' 
          : 'It\'s time for your habit: "${routine.title}"',
      time: scheduledTime,
    );
  }

  TimeOfDay _calculateLeadTime(TimeOfDay original, int leadMinutes) {
    if (leadMinutes == 0) return original;
    int totalMinutes = original.hour * 60 + original.minute - leadMinutes;
    if (totalMinutes < 0) totalMinutes += 24 * 60;
    return TimeOfDay(hour: (totalMinutes ~/ 60) % 24, minute: totalMinutes % 60);
  }

  void setThemeColor(Color color) {
    _themeColor = color;
    _saveToPrefs();
    notifyListeners();
  }

  void setLanguage(AppLanguage lang) {
    _language = lang;
    _currentMotivation = lang == AppLanguage.thai ? "ยินดีต้อนรับ!" : "Welcome!";
    _saveToPrefs();
    notifyListeners();
  }

  void setWeeklyGoal(double value) {
    _weeklyGoalPercent = value;
    _saveToPrefs();
    notifyListeners();
  }

  int getStreak() {
    int streak = 0;
    DateTime date = DateTime.now();
    if (getCompletionRateForDate(date) >= 1.0) streak++;
    date = date.subtract(const Duration(days: 1));
    while (getCompletionRateForDate(date) >= 1.0) {
      streak++;
      date = date.subtract(const Duration(days: 1));
      if (streak > 365) break;
    }
    return streak;
  }

  List<Task> getTasksForDate(DateTime date) {
    final dateStr = DateFormat('yyyy-MM-dd').format(date);
    final routinesForDay = _routines.where((r) => r.daysOfWeek.contains(date.weekday)).toList();
    
    List<Task> tasksForDate = [];
    for (var routine in routinesForDay) {
      final existingTask = _tasks.firstWhere(
        (t) => t.routineId == routine.id && DateFormat('yyyy-MM-dd').format(t.date) == dateStr,
        orElse: () {
          final newTask = Task(
            id: DateTime.now().millisecondsSinceEpoch.toString() + routine.id + Random().nextInt(100).toString(),
            routineId: routine.id,
            date: date,
          );
          _tasks.add(newTask);
          return newTask;
        },
      );
      tasksForDate.add(existingTask);
    }

    tasksForDate.sort((a, b) {
      final rA = _routines.firstWhere((r) => r.id == a.routineId);
      final rB = _routines.firstWhere((r) => r.id == b.routineId);
      final timeA = rA.time.hour * 60 + rA.time.minute;
      final timeB = rB.time.hour * 60 + rB.time.minute;
      return timeA.compareTo(timeB);
    });

    _updateHistory(date);
    return tasksForDate;
  }

  void toggleTaskCompletion(String taskId, [BuildContext? context]) {
    final taskIndex = _tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex != -1) {
      _tasks[taskIndex].isCompleted = !_tasks[taskIndex].isCompleted;
      _updateHistory(_tasks[taskIndex].date);
      checkAndUnlockBadges(context);
      _saveToPrefs();
      notifyListeners();
    }
  }

  void _updateHistory(DateTime date) {
    final dateStr = DateFormat('yyyy-MM-dd').format(date);
    final tasks = _tasks.where((t) => DateFormat('yyyy-MM-dd').format(t.date) == dateStr).toList();
    if (tasks.isNotEmpty) {
      final completed = tasks.where((t) => t.isCompleted).length;
      _weeklyHistory[dateStr] = completed / tasks.length;
    }
  }

  double getCompletionRateForDate(DateTime date) {
    final dateStr = DateFormat('yyyy-MM-dd').format(date);
    return _weeklyHistory[dateStr] ?? 0.0;
  }

  void addRoutine(Routine routine, [BuildContext? context]) {
    _routines.add(routine);
    _scheduleRoutineNotification(routine);
    checkAndUnlockBadges(context);
    _saveToPrefs();
    notifyListeners();
  }

  void updateRoutine(Routine updatedRoutine) {
    final index = _routines.indexWhere((r) => r.id == updatedRoutine.id);
    if (index != -1) {
      NotificationService().cancelNotification(
        _routines[index].notificationId ?? _routines[index].id.hashCode
      );
      _routines[index] = updatedRoutine;
      _scheduleRoutineNotification(updatedRoutine);
      _saveToPrefs();
      notifyListeners();
    }
  }

  void deleteRoutine(String id) {
    final routine = _routines.firstWhere((r) => r.id == id);
    NotificationService().cancelNotification(
      routine.notificationId ?? routine.id.hashCode
    );
    _routines.removeWhere((r) => r.id == id);
    _tasks.removeWhere((t) => t.routineId == id);
    _saveToPrefs();
    notifyListeners();
  }
  
  double getCompletionRate(DateTime date) {
    final tasks = getTasksForDate(date);
    if (tasks.isEmpty) return 0.0;
    final completedCount = tasks.where((t) => t.isCompleted).length;
    return completedCount / tasks.length;
  }

  int getCompletedCount(DateTime date) {
    return getTasksForDate(date).where((t) => t.isCompleted).length;
  }

  int getTotalCount(DateTime date) {
    return getTasksForDate(date).length;
  }
}
