import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/routine_provider.dart';
import '../models/routine.dart';
import 'add_routine_screen.dart';
import '../widgets/background_wrapper.dart';
import '../theme/app_theme.dart';

class RoutinesScreen extends StatefulWidget {
  const RoutinesScreen({super.key});

  @override
  State<RoutinesScreen> createState() => _RoutinesScreenState();
}

class _RoutinesScreenState extends State<RoutinesScreen> {
  Category? _selectedCategory; // null means "All"

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RoutineProvider>(context);
    final isDark = provider.isDarkMode;
    final isThai = provider.language == AppLanguage.thai;
    
    final routines = _selectedCategory == null 
        ? provider.routines 
        : provider.routines.where((r) => r.category == _selectedCategory).toList();

    final activeCategories = provider.routines.map((r) => r.category).toSet().toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(isThai ? 'กิจวัตรของฉัน' : 'HABITS'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: Colors.white),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AddRoutineScreen()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BackgroundWrapper(
        child: Column(
          children: [
            if (provider.routines.isNotEmpty) _buildFilterRow(activeCategories, isThai, isDark),
            Expanded(
              child: routines.isEmpty
                  ? _buildEmptyState(context, isThai, isDark)
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: routines.length,
                      itemBuilder: (context, index) {
                        final routine = routines[index];
                        return GestureDetector(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => AddRoutineScreen(routine: routine)),
                          ),
                          child: Dismissible(
                            key: Key(routine.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.redAccent.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                            ),
                            onDismissed: (_) {
                              provider.deleteRoutine(routine.id);
                              _showUndoSnackBar(context, provider, routine, isThai);
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: routine.category.color.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Icon(routine.category.icon, color: routine.category.color),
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
                                            color: isDark ? Colors.white : Colors.black87
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                isThai 
                                                  ? '${routine.time.format(context)} • ${routine.daysOfWeek.length} วัน/สัปดาห์'
                                                  : '${routine.time.format(context)} • ${routine.daysOfWeek.length} days/week',
                                                style: const TextStyle(color: Colors.grey, fontSize: 13),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            _buildNotificationBadge(routine, isThai),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterRow(List<Category> categories, bool isThai, bool isDark) {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ChoiceChip(
              label: Text(isThai ? 'ทั้งหมด' : 'All'),
              selected: _selectedCategory == null,
              onSelected: (val) => setState(() => _selectedCategory = null),
              selectedColor: Colors.white24,
              labelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              backgroundColor: Colors.white12,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
          ...categories.map((cat) => Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ChoiceChip(
              label: Text(isThai ? _getThaiName(cat) : cat.name),
              selected: _selectedCategory == cat,
              onSelected: (val) => setState(() => _selectedCategory = val ? cat : null),
              selectedColor: cat.color.withValues(alpha: 0.4),
              labelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              backgroundColor: Colors.white12,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildNotificationBadge(Routine routine, bool isThai) {
    if (!routine.reminderEnabled) {
      return const Icon(
        Icons.notifications_off_rounded,
        size: 16,
        color: Colors.grey,
      );
    }
    
    if (routine.reminderOffsetMinutes != null && routine.reminderOffsetMinutes! > 0) {
      final offsetStr = isThai
          ? '-${routine.reminderOffsetMinutes} นาที'
          : '-${routine.reminderOffsetMinutes}m';
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.notifications_active_rounded, size: 16, color: AppTheme.primaryBlue),
          const SizedBox(width: 2),
          Text(
            offsetStr,
            style: const TextStyle(color: AppTheme.primaryBlue, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      );
    }

    return const Icon(
      Icons.notifications_rounded,
      size: 16,
      color: Colors.grey,
    );
  }

  String _getThaiName(Category cat) {
    switch (cat) {
      case Category.health: return 'สุขภาพ';
      case Category.work: return 'งาน';
      case Category.personal: return 'ส่วนตัว';
      case Category.education: return 'การศึกษา';
      case Category.fitness: return 'ออกกำลังกาย';
      case Category.other: return 'อื่นๆ';
    }
  }

  Widget _buildEmptyState(BuildContext context, bool isThai, bool isDark) {
    final isFiltered = _selectedCategory != null;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(isFiltered ? Icons.search_off_rounded : Icons.calendar_today_rounded, size: 80, color: Colors.white),
          ),
          const SizedBox(height: 30),
          Text(
            isFiltered 
              ? (isThai ? 'ไม่พบกิจกรรมในหมวดนี้' : 'No habits in this category')
              : (isThai ? 'ยังไม่มีกิจวัตรที่นี่' : 'No routines here'),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              isThai ? 'เริ่มเพิ่มกิจวัตรแรกของคุณกันเลย เพื่อสร้างวินัยที่ดี!' : 'Start adding your first routine to build great habits!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.white70),
            ),
          ),
          if (!isFiltered) const SizedBox(height: 40),
          if (!isFiltered) ElevatedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AddRoutineScreen()),
            ),
            icon: const Icon(Icons.add_rounded),
            label: Text(isThai ? 'เพิ่มกิจวัตรแรก' : 'ADD FIRST ROUTINE'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.primaryBlue,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
          ),
          if (isFiltered) TextButton(
            onPressed: () => setState(() => _selectedCategory = null),
            child: Text(isThai ? 'ดูทั้งหมด' : 'Show All', style: const TextStyle(color: Colors.white, decoration: TextDecoration.underline)),
          )
        ],
      ),
    );
  }

  void _showUndoSnackBar(BuildContext context, RoutineProvider provider, Routine deletedRoutine, bool isThai) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isThai ? 'ลบ ${deletedRoutine.title} แล้ว' : 'Deleted ${deletedRoutine.title}'),
        action: SnackBarAction(
          label: isThai ? 'ยกเลิก' : 'UNDO',
          textColor: Colors.yellowAccent,
          onPressed: () {
            provider.addRoutine(deletedRoutine);
          },
        ),
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }
}
