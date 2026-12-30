import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/routine_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/background_wrapper.dart';
import '../models/routine.dart';
import 'add_routine_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RoutineProvider>(context);
    final completionRate = provider.getCompletionRate(DateTime.now());
    final isDark = provider.isDarkMode;
    final isThai = provider.language == AppLanguage.thai;
    final hasHabits = provider.routines.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BackgroundWrapper(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildHeader(provider, isThai),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildMotivationCard(provider, isThai),
                  const SizedBox(height: 25),
                  _buildProgressSection(completionRate, isThai, isDark, hasHabits),
                  const SizedBox(height: 25),
                  _buildStatsGrid(provider, isThai, isDark),
                  const SizedBox(height: 30),
                  if (hasHabits) _buildTaskListHeader(isThai),
                  if (hasHabits) _buildLiveChecklist(provider, isDark, context),
                  if (!hasHabits) _buildEmptyStateHome(context, isThai, isDark),
                  const SizedBox(height: 100),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(RoutineProvider provider, bool isThai) {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      pinned: true,
      centerTitle: false,
      title: Text(
        isThai ? 'ภาพรวม' : 'OVERVIEW',
        style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -0.5),
      ),
      actions: [
        IconButton(
          icon: Icon(provider.isDarkMode ? Icons.wb_sunny_rounded : Icons.nightlight_round, color: Colors.white),
          onPressed: () => provider.toggleTheme(),
        ),
        const SizedBox(width: 10),
      ],
    );
  }

  Widget _buildMotivationCard(RoutineProvider provider, bool isThai) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.softPurple, AppTheme.primaryBlue.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 15, offset: const Offset(0, 10))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => provider.generateRandomMotivation(),
          borderRadius: BorderRadius.circular(30),
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              children: [
                const Icon(Icons.auto_awesome, color: Colors.yellowAccent, size: 36),
                const SizedBox(height: 20),
                Text(
                  provider.currentMotivation,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, fontStyle: FontStyle.italic, height: 1.4),
                ),
                const SizedBox(height: 15),
                Text(
                  isThai ? 'แตะเพื่อเปลี่ยนแรงบันดาลใจ' : 'TAP TO REFRESH',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressSection(double rate, bool isThai, bool isDark, bool hasHabits) {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(35),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 5))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isThai ? 'เป้าหมายวันนี้' : 'Today\'s Goal',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              if (hasHabits)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: AppTheme.primaryBlue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                  child: Text('${(rate * 100).toInt()}%', style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w900, fontSize: 16)),
                ),
            ],
          ),
          const SizedBox(height: 35),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 200,
                width: 200,
                child: CircularProgressIndicator(
                  value: hasHabits ? rate : 0.05,
                  strokeWidth: 20,
                  strokeCap: StrokeCap.round,
                  backgroundColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100,
                  valueColor: AlwaysStoppedAnimation<Color>(hasHabits ? AppTheme.primaryBlue : Colors.grey.shade300),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(hasHabits ? (rate == 1.0 ? Icons.emoji_events_rounded : Icons.bolt_rounded) : Icons.hourglass_empty_rounded, 
                       color: hasHabits ? (rate == 1.0 ? Colors.amber : AppTheme.primaryBlue) : Colors.grey, size: 50),
                  const SizedBox(height: 5),
                  Text(
                    hasHabits 
                      ? (rate == 1.0 ? (isThai ? 'สำเร็จ!' : 'DONE!') : (isThai ? 'ลุยต่อ!' : 'FOCUS'))
                      : (isThai ? 'รอคุณเริ่ม' : 'WAITING'),
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(RoutineProvider provider, bool isThai, bool isDark) {
    return Row(
      children: [
        Expanded(child: _buildStatBox(isThai ? 'กิจวัตร' : 'Routines', '${provider.getTotalCount(DateTime.now())}', Icons.layers_rounded, Colors.orange, isDark)),
        const SizedBox(width: 20),
        Expanded(child: _buildStatBox(isThai ? 'สำเร็จ' : 'Finished', '${provider.getCompletedCount(DateTime.now())}', Icons.check_circle_rounded, Colors.green, isDark)),
      ],
    );
  }

  Widget _buildStatBox(String label, String value, IconData icon, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(15)),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 20),
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
          Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1.1)),
        ],
      ),
    );
  }

  Widget _buildTaskListHeader(bool isThai) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 20),
      child: Text(
        isThai ? 'รายการวันนี้' : 'TODAY\'S TASKS',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 2.0),
      ),
    );
  }

  Widget _buildLiveChecklist(RoutineProvider provider, bool isDark, BuildContext context) {
    final tasks = provider.getTasksForDate(DateTime.now());
    return Column(
      children: tasks.map((task) {
        final routine = provider.routines.firstWhere((r) => r.id == task.routineId);
        final categoryColor = routine.category.color;
        
        return AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(25),
            border: task.isCompleted ? Border.all(color: Colors.green.withValues(alpha: 0.3), width: 1.5) : null,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: categoryColor.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: Icon(routine.category.icon, color: categoryColor, size: 22),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      routine.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                        color: task.isCompleted ? Colors.grey : (isDark ? Colors.white : Colors.black87),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(routine.time.format(context), style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  provider.toggleTaskCompletion(task.id);
                  _showProgressSnackBar(context, provider);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: task.isCompleted ? Colors.green : Colors.transparent,
                    border: Border.all(color: task.isCompleted ? Colors.green : Colors.grey.shade300, width: 2.5),
                    shape: BoxShape.circle,
                  ),
                  child: task.isCompleted ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEmptyStateHome(BuildContext context, bool isThai, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        children: [
          const Icon(Icons.auto_fix_high_rounded, color: Colors.white, size: 40),
          const SizedBox(height: 15),
          Text(
            isThai ? 'ยังไม่มีกิจกรรมให้ทำวันนี้' : 'No activities for today',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            isThai ? 'ไปที่หน้า "กิจวัตร" เพื่อเพิ่มเป้าหมายแรกของคุณ' : 'Go to "Habits" to set your first goal',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AddRoutineScreen()),
            ),
            child: Text(
              isThai ? 'เพิ่มตอนนี้เลย' : 'ADD NOW',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, decoration: TextDecoration.underline),
            ),
          ),
        ],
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
