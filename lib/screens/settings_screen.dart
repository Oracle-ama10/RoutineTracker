import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/routine_provider.dart';
import '../widgets/background_wrapper.dart';
import '../theme/app_theme.dart';
import 'settings/notification_settings_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RoutineProvider>(context);
    final isThai = provider.language == AppLanguage.thai;
    final isDark = provider.isDarkMode;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(isThai ? 'การตั้งค่าและโปรไฟล์' : 'Settings & Profile'),
        backgroundColor: Colors.transparent,
      ),
      body: BackgroundWrapper(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 20),
          children: [
            _buildUserHeader(isThai, isDark),
            const SizedBox(height: 30),
            
            _SectionHeader(title: isThai ? 'เป้าหมายรายสัปดาห์' : 'Weekly Goal'),
            _buildWeeklyGoalSetter(provider, isThai, isDark),
            
            _SectionHeader(title: isThai ? 'ธีมและสีพื้นหลัง' : 'Background Theme'),
            _buildColorSelector(provider),
            
            _SectionHeader(title: isThai ? 'การแสดงผล' : 'Display'),
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode),
              title: Text(isThai ? 'โหมดมืด' : 'Dark Mode'),
              value: provider.isDarkMode,
              onChanged: (_) => provider.toggleTheme(),
            ),
            
            _SectionHeader(title: isThai ? 'ภาษา' : 'Language'),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(isThai ? 'เลือกภาษา' : 'Change Language'),
              trailing: Text(isThai ? 'ภาษาไทย' : 'English', style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold)),
              onTap: () {
                provider.setLanguage(isThai ? AppLanguage.english : AppLanguage.thai);
              },
            ),
            
            _SectionHeader(title: isThai ? 'การแจ้งเตือน' : 'Notifications'),
            ListTile(
              leading: const Icon(Icons.notifications_active, color: Colors.white),
              title: Text(isThai ? 'แจ้งเตือนกิจวัตร' : 'Habit Reminders', style: const TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.chevron_right, color: Colors.white70),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserHeader(bool isThai, bool isDark) {
    return Column(
      children: [
        const CircleAvatar(
          radius: 50,
          backgroundColor: Colors.white24,
          child: Icon(Icons.person, size: 50, color: Colors.white),
        ),
        const SizedBox(height: 15),
        const Text('User Name', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        Text(isThai ? 'ผู้ใช้งานเริ่มต้น' : 'Standard User', style: const TextStyle(color: Colors.white70)),
      ],
    );
  }

  Widget _buildWeeklyGoalSetter(RoutineProvider provider, bool isThai, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(isThai ? 'เป้าหมายความสำเร็จ' : 'Completion Target', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Text('${(provider.weeklyGoalPercent * 100).toInt()}%', style: const TextStyle(color: Colors.yellowAccent, fontWeight: FontWeight.w900, fontSize: 18)),
            ],
          ),
          Slider(
            value: provider.weeklyGoalPercent,
            min: 0.5,
            max: 1.0,
            divisions: 5,
            activeColor: Colors.yellowAccent,
            inactiveColor: Colors.white24,
            onChanged: (val) => provider.setWeeklyGoal(val),
          ),
          Text(
            isThai ? 'สถิติจะนับว่าสำเร็จเมื่อทำได้ถึงเกณฑ์นี้' : 'Stats will mark success when reaching this threshold.',
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildColorSelector(RoutineProvider provider) {
    final colors = [
      const Color(0xFF448AFF), // BlueAccent
      const Color(0xFF673AB7), // Purple
      const Color(0xFFE91E63), // Pink
      const Color(0xFF4CAF50), // Green
      const Color(0xFFFF9800), // Orange
      const Color(0xFF607D8B), // BlueGrey
    ];

    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: colors.length,
        itemBuilder: (context, index) {
          final color = colors[index];
          final isSelected = provider.themeColor == color;
          return GestureDetector(
            onTap: () => provider.setThemeColor(color),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: isSelected ? Colors.white : Colors.transparent, width: 3),
                boxShadow: [if (isSelected) BoxShadow(color: color.withOpacity(0.5), blurRadius: 10)],
              ),
              child: isSelected ? const Icon(Icons.check, color: Colors.white) : null,
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 25, 15, 10),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white70, fontSize: 12, letterSpacing: 1.2),
      ),
    );
  }
}
