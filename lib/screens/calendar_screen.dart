import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/routine_provider.dart';
import '../widgets/background_wrapper.dart';
import '../theme/app_theme.dart';
import '../models/routine.dart';
import 'package:intl/intl.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month, 1);
  }

  void _previousMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RoutineProvider>(context);
    final isDark = provider.isDarkMode;
    final isThai = provider.language == AppLanguage.thai;
    final locale = isThai ? 'th' : 'en';

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(isThai ? 'ปฏิทินย้อนหลัง' : 'Calendar Heatmap'),
        backgroundColor: Colors.transparent,
      ),
      body: BackgroundWrapper(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _buildMonthHeader(locale, isDark),
              const SizedBox(height: 20),
              _buildCalendarGrid(provider, isDark, isThai),
              const SizedBox(height: 25),
              _buildLegendRow(provider, isThai, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonthHeader(String locale, bool isDark) {
    final monthYearStr = DateFormat('MMMM yyyy', locale).format(_selectedMonth);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded, size: 28),
            onPressed: _previousMonth,
          ),
          Text(
            monthYearStr,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right_rounded, size: 28),
            onPressed: _nextMonth,
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid(RoutineProvider provider, bool isDark, bool isThai) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final daysInMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0).day;
    final firstWeekday = DateTime(_selectedMonth.year, _selectedMonth.month, 1).weekday; // 1 = Mon, 7 = Sun

    final weekDaysTh = ['จ', 'อ', 'พ', 'พฤ', 'ศ', 'ส', 'อา'];
    final weekDaysEn = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final days = isThai ? weekDaysTh : weekDaysEn;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
          ),
        ],
      ),
      child: Column(
        children: [
          // Row of day names
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: days
                .map((day) => SizedBox(
                      width: 32,
                      child: Text(
                        day,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white54 : Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 12),
          // Grid of dates
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: (firstWeekday - 1) + daysInMonth,
            itemBuilder: (context, index) {
              if (index < firstWeekday - 1) {
                return const SizedBox.shrink(); // Empty space before start of month
              }

              final dayNumber = index - (firstWeekday - 1) + 1;
              final currentDate = DateTime(_selectedMonth.year, _selectedMonth.month, dayNumber);
              final isToday = currentDate.isAtSameMomentAs(today);
              final isFuture = currentDate.isAfter(today);

              final completionRate = provider.getCompletionRateForDate(currentDate);

              return GestureDetector(
                onTap: isFuture
                    ? null
                    : () => _showDayDetailBottomSheet(context, currentDate, provider, isThai, isDark),
                child: Container(
                  decoration: BoxDecoration(
                    color: _getCellColor(completionRate, isFuture, provider.themeColor, isDark),
                    borderRadius: BorderRadius.circular(12),
                    border: isToday
                        ? Border.all(color: Colors.amber, width: 2.5)
                        : Border.all(color: Colors.transparent),
                  ),
                  child: Center(
                    child: Text(
                      '$dayNumber',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isFuture
                            ? (isDark ? Colors.white24 : Colors.grey.shade400)
                            : (completionRate >= 0.5 ? Colors.white : (isDark ? Colors.white : Colors.black87)),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Color _getCellColor(double rate, bool isFuture, Color baseColor, bool isDark) {
    if (isFuture) {
      return isDark ? Colors.white.withValues(alpha: 0.03) : Colors.grey.shade100;
    }
    if (rate == 0.0) {
      return isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200;
    } else if (rate < 0.5) {
      return baseColor.withValues(alpha: 0.35);
    } else if (rate < 1.0) {
      return baseColor.withValues(alpha: 0.7);
    } else {
      return baseColor;
    }
  }

  Widget _buildLegendRow(RoutineProvider provider, bool isThai, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildLegendItem('0%', _getCellColor(0.0, false, provider.themeColor, isDark), isDark),
          _buildLegendItem('<50%', _getCellColor(0.3, false, provider.themeColor, isDark), isDark),
          _buildLegendItem('≥50%', _getCellColor(0.7, false, provider.themeColor, isDark), isDark),
          _buildLegendItem('100%', _getCellColor(1.0, false, provider.themeColor, isDark), isDark),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, bool isDark) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white70 : Colors.black87,
          ),
        ),
      ],
    );
  }

  void _showDayDetailBottomSheet(
    BuildContext context,
    DateTime date,
    RoutineProvider provider,
    bool isThai,
    bool isDark,
  ) {
    final locale = isThai ? 'th' : 'en';
    final dateStr = DateFormat('EEEE, dd MMMM yyyy', locale).format(date);
    final tasks = provider.getTasksForDate(date);
    final rate = provider.getCompletionRateForDate(date);

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppTheme.surfaceDark : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      dateStr,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      '${(rate * 100).toInt()}%',
                      style: const TextStyle(
                        color: AppTheme.primaryBlue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),              if (tasks.isEmpty)
                if (tasks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        isThai ? 'ไม่มีบันทึกในวันนี้' : 'No records for this day',
                        style: TextStyle(color: isDark ? Colors.white54 : Colors.grey),
                      ),
                    ),
                  )
                else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      Routine? routine;
                      try {
                        routine = provider.routines.firstWhere((r) => r.id == task.routineId);
                      } catch (_) {
                        routine = null;
                      }

                      if (routine == null) return const SizedBox.shrink();

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              task.isCompleted
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: task.isCompleted ? Colors.green : Colors.grey,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                routine.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                                  color: task.isCompleted
                                      ? Colors.grey
                                      : (isDark ? Colors.white : Colors.black87),
                                ),
                              ),
                            ),
                            Text(
                              routine.time.format(context),
                              style: const TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
