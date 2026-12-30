import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import 'package:provider/provider.dart';
import '../providers/routine_provider.dart';
import '../models/badge.dart';
import 'package:intl/intl.dart';
import '../widgets/background_wrapper.dart';
import 'calendar_screen.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RoutineProvider>(context);
    final isDark = provider.isDarkMode;
    final isThai = provider.language == AppLanguage.thai;
    final streak = provider.getStreak();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(isThai ? 'สถิติการใช้งาน' : 'STATISTICS'),
        backgroundColor: Colors.transparent,
      ),
      body: BackgroundWrapper(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle(isThai ? 'บันทึกรายสัปดาห์ (ตามจริง)' : 'Weekly Record (Real-time)', isDark),
              const SizedBox(height: 15),
              _buildInteractiveChart(provider, isDark),
              const SizedBox(height: 15),
              _buildCalendarButton(context, isThai, isDark),
              const SizedBox(height: 35),
              _buildSectionTitle(isThai ? 'ความสำเร็จ (Badges)' : 'Achievements', isDark),
              const SizedBox(height: 15),
              _buildBadgesGrid(provider, isThai, isDark),
              const SizedBox(height: 35),
              _buildSectionTitle(isThai ? 'การวิเคราะห์ภาพรวม' : 'Historical Analysis', isDark),
              const SizedBox(height: 15),
              _buildMetricGrid(provider, isDark, isThai, streak),
              const SizedBox(height: 30),
              _buildRecentLog(provider, isDark, isThai),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title, 
      style: const TextStyle(
        fontSize: 18, 
        fontWeight: FontWeight.w900, 
        letterSpacing: -0.5, 
        color: Colors.white
      )
    );
  }

  Widget _buildCalendarButton(BuildContext context, bool isThai, bool isDark) {
    return Container(
      width: double.infinity,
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CalendarScreen()),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.calendar_month_rounded, color: AppTheme.primaryBlue),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isThai ? 'ดูปฏิทินย้อนหลัง' : 'View Calendar Heatmap',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isThai ? 'ดูประวัติความสำเร็จแบบรายเดือน' : 'Check monthly completion history',
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInteractiveChart(RoutineProvider provider, bool isDark) {
    return Container(
      height: 280,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20)],
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 1.0,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => AppTheme.primaryBlue,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final date = DateTime.now().subtract(Duration(days: 6 - group.x));
                final dayLabel = DateFormat('EEE').format(date);
                return BarTooltipItem(
                  '$dayLabel\n${(rod.toY * 100).toInt()}%',
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final date = DateTime.now().subtract(Duration(days: 6 - value.toInt()));
                  return Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      DateFormat('E').format(date)[0], 
                      style: TextStyle(color: isDark ? Colors.white54 : Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)
                    ),
                  );
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(7, (i) {
            final date = DateTime.now().subtract(Duration(days: 6 - i));
            final rate = provider.getCompletionRateForDate(date);
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: rate == 0 ? 0.05 : rate, 
                  color: rate >= provider.weeklyGoalPercent ? AppTheme.accentCyan : AppTheme.primaryBlue,
                  width: 16,
                  borderRadius: BorderRadius.circular(4),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true, 
                    toY: 1.0, 
                    color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.withValues(alpha: 0.1)
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildBadgesGrid(RoutineProvider provider, bool isThai, bool isDark) {
    final locale = isThai ? 'th' : 'en';

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.35,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: HabitBadge.allBadges.length,
      itemBuilder: (context, index) {
        final badge = HabitBadge.allBadges[index];
        final isUnlocked = provider.isBadgeUnlocked(badge.id);
        final unlockedDate = provider.getBadgeUnlockedDate(badge.id);

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isUnlocked
                ? (isDark ? AppTheme.surfaceDark : Colors.white)
                : (isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white.withValues(alpha: 0.3)),
            borderRadius: BorderRadius.circular(20),
            border: isUnlocked
                ? Border.all(color: badge.color.withValues(alpha: 0.6), width: 1.5)
                : Border.all(color: Colors.transparent),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                badge.icon,
                color: isUnlocked ? badge.color : Colors.grey,
                size: 30,
              ),
              const SizedBox(height: 8),
              Text(
                badge.title(isThai),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: isUnlocked
                      ? (isDark ? Colors.white : Colors.black87)
                      : Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isUnlocked
                    ? (unlockedDate != null
                        ? DateFormat('dd MMM', locale).format(unlockedDate)
                        : (isThai ? 'ปลดล็อกแล้ว' : 'Unlocked'))
                    : badge.description(isThai),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: isUnlocked
                      ? (isDark ? Colors.white70 : Colors.black54)
                      : (isDark ? Colors.white38 : Colors.grey),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMetricGrid(RoutineProvider provider, bool isDark, bool isThai, int streak) {
    return Column(
      children: [
        _buildMetricRow(
          isThai ? 'ทำต่อเนื่อง' : 'Current Streak', 
          streak > 0 ? (isThai ? '$streak วัน 🔥' : '$streak Days 🔥') : (isThai ? 'เริ่มเลย!' : 'Start Today!'), 
          Icons.local_fire_department_rounded, 
          Colors.orange, 
          isDark
        ),
        const SizedBox(height: 12),
        _buildMetricRow(
          isThai ? 'ความสม่ำเสมอ' : 'Consistency', 
          '${(provider.getCompletionRate(DateTime.now()) * 100).toInt()}%', 
          Icons.auto_graph_rounded, 
          Colors.blue, 
          isDark
        ),
        const SizedBox(height: 12),
        _buildMetricRow(
          isThai ? 'เป้าหมายที่ตั้งไว้' : 'Weekly Goal', 
          '${(provider.weeklyGoalPercent * 100).toInt()}%', 
          Icons.flag_rounded, 
          Colors.green, 
          isDark
        ),
      ],
    );
  }

  Widget _buildMetricRow(String label, String value, IconData icon, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 15),
          Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
          const Spacer(),
          Text(value, style: TextStyle(fontWeight: FontWeight.w900, color: color, fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildRecentLog(RoutineProvider provider, bool isDark, bool isThai) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Text(
            isThai ? 'ประวัติย้อนหลัง' : 'LOG HISTORY', 
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white70, letterSpacing: 1.2)
          ),
        ),
        ...List.generate(3, (index) {
          final date = DateTime.now().subtract(Duration(days: index));
          final rate = provider.getCompletionRateForDate(date);
          final successLabel = isThai ? 'สำเร็จ' : 'Success';
          final reachedGoal = rate >= provider.weeklyGoalPercent;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white.withValues(alpha: 0.8), 
              borderRadius: BorderRadius.circular(15),
              border: reachedGoal ? Border.all(color: Colors.green.withValues(alpha: 0.3)) : null,
            ),
            child: Row(
              children: [
                Text(DateFormat('MMM dd').format(date), style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                const Spacer(),
                if (reachedGoal) const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                const SizedBox(width: 8),
                Text('${(rate * 100).toInt()}% $successLabel', style: TextStyle(color: reachedGoal ? Colors.green : Colors.orange, fontWeight: FontWeight.bold)),
              ],
            ),
          );
        }),
      ],
    );
  }
}
