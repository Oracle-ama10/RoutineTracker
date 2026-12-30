import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/routine_provider.dart';
import '../models/routine.dart';
import '../theme/app_theme.dart';
import 'package:intl/intl.dart';
import '../widgets/background_wrapper.dart';

class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RoutineProvider>(context);
    final tasks = provider.getTasksForDate(DateTime.now());
    final routines = provider.routines;
    final completedCount = provider.getCompletedCount(DateTime.now());
    final totalCount = provider.getTotalCount(DateTime.now());
    final isDark = provider.isDarkMode;
    final isThai = provider.language == AppLanguage.thai;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(isThai ? 'รายการที่ต้องทำ' : 'MY CHECKLIST', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      body: BackgroundWrapper(
        child: Column(
          children: [
            _buildDateHeader(isDark, isThai),
            _buildActionSummary(completedCount, totalCount, isDark, isThai),
            Expanded(
              child: tasks.isEmpty 
                ? Center(child: Text(isThai ? 'ไม่มีงานสำหรับวันนี้ พักผ่อนได้!' : 'No habits for today. Relax!', style: const TextStyle(color: Colors.white)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    physics: const BouncingScrollPhysics(),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      try {
                        final routine = routines.firstWhere((r) => r.id == task.routineId);
                        return _buildInteractiveTaskTile(context, task, routine, provider, isDark);
                      } catch (e) {
                        return const SizedBox.shrink();
                      }
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateHeader(bool isDark, bool isThai) {
    final locale = isThai ? 'th' : 'en';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      child: Row(
        children: [
          Text(
            DateFormat('EEEE, ', locale).format(DateTime.now()),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Text(
            DateFormat('MMM dd', locale).format(DateTime.now()),
            style: const TextStyle(fontSize: 24, color: Colors.white70, fontWeight: FontWeight.w300),
          ),
        ],
      ),
    );
  }

  Widget _buildActionSummary(int completed, int total, bool isDark, bool isThai) {
    final double rate = total == 0 ? 0 : completed / total;
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
            child: Text('${(rate * 100).toInt()}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isThai ? 'ระดับความตั้งใจ' : 'Focus Level', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              Text(
                isThai ? 'ทำเสร็จ $completed จาก $total' : '$completed of $total finished', 
                style: const TextStyle(color: Colors.white70, fontSize: 13)
              ),
            ],
          ),
          const Spacer(),
          const Icon(Icons.auto_graph_rounded, color: Colors.white),
        ],
      ),
    );
  }

  Widget _buildInteractiveTaskTile(BuildContext context, Task task, Routine routine, RoutineProvider provider, bool isDark) {
    final categoryColor = routine.category.color;
    final categoryIcon = routine.category.icon;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            provider.toggleTaskCompletion(task.id);
            _showProgressSnackBar(context, provider);
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: categoryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(15)),
                  child: Icon(categoryIcon, color: categoryColor, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        routine.title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                          color: task.isCompleted ? Colors.grey : (isDark ? Colors.white : Colors.black87),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(routine.time.format(context), style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    task.isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    color: task.isCompleted ? AppTheme.primaryBlue : Colors.grey.shade300,
                    size: 28,
                  ),
                  onPressed: () {
                    provider.toggleTaskCompletion(task.id);
                    _showProgressSnackBar(context, provider);
                  },
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showProgressSnackBar(BuildContext context, RoutineProvider provider) {
    final completed = provider.getCompletedCount(DateTime.now());
    final total = provider.getTotalCount(DateTime.now());
    final isThai = provider.language == AppLanguage.thai;
    
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    
    final message = completed == total 
        ? (isThai ? 'ทำครบทุกกิจกรรมวันนี้แล้ว! เก่งมาก 🎉' : 'Done all tasks for today! Great job 🎉')
        : (isThai ? 'เสร็จแล้ว $completed/$total งานวันนี้' : 'Completed $completed/$total tasks today');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(completed == total ? Icons.emoji_events : Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: const TextStyle(fontWeight: FontWeight.bold))),
          ],
        ),
        backgroundColor: completed == total ? Colors.green : AppTheme.primaryBlue,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }
}
