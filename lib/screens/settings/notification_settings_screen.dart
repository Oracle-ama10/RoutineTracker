import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/routine_provider.dart';
import '../../widgets/background_wrapper.dart';
import '../../theme/app_theme.dart';
import '../../services/notification_service.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RoutineProvider>(context);
    final isThai = provider.language == AppLanguage.thai;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(isThai ? 'การตั้งค่าแจ้งเตือน' : 'Notification Settings'),
        backgroundColor: Colors.transparent,
      ),
      body: BackgroundWrapper(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildMasterSwitch(provider, isThai),
            const SizedBox(height: 10),
            _buildPermissionButton(isThai),
            const SizedBox(height: 10),
            _buildTestButton(isThai),
            const SizedBox(height: 10),
            _buildTestInOneMinuteButton(context, isThai),
            const SizedBox(height: 10),
            _buildShowPendingButton(context, isThai),
            const SizedBox(height: 10),
            
            _buildSectionHeader(isThai ? 'เวลาแจ้งเตือนเริ่มต้น' : 'Default Reminder Timing'),
            _buildLeadTimeSelector(provider, isThai),
            
            _buildSectionHeader(isThai ? 'สรุปประจำวัน' : 'Daily Summary'),
            _buildDailySummaryToggles(context, provider, isThai),
            
            _buildSectionHeader(isThai ? 'ความสำเร็จ' : 'Achievements'),
            _buildStreakToggle(provider, isThai),
            
            _buildSectionHeader(isThai ? 'เสียงและการสั่น' : 'Sound & Vibration'),
            _buildSoundVibrationToggles(provider, isThai),
          ],
        ),
      ),
    );
  }

  Widget _buildMasterSwitch(RoutineProvider provider, bool isThai) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(20),
      ),
      child: SwitchListTile(
        title: Text(
          isThai ? 'เปิดการแจ้งเตือนทั้งหมด' : 'Enable All Notifications',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        value: provider.notificationsEnabled,
        onChanged: (val) => provider.toggleNotifications(val),
        activeThumbColor: Colors.yellowAccent,
      ),
    );
  }

  Widget _buildPermissionButton(bool isThai) {
    return ElevatedButton.icon(
      onPressed: () async {
        await NotificationService().requestPermissions();
      },
      icon: const Icon(Icons.security_rounded),
      label: Text(isThai ? 'กดเพื่ออนุญาตสิทธิ์การแจ้งเตือน' : 'Click to Grant Permission'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white24,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  Widget _buildTestButton(bool isThai) {
    return ElevatedButton.icon(
      onPressed: () async {
        await NotificationService().showImmediateNotification(
          id: 999,
          title: isThai ? 'ทดสอบการทำงาน 🔔' : 'Test Notification 🔔',
          body: isThai ? 'ถ้าคุณเห็นข้อความนี้ แสดงว่าระบบพร้อมใช้งานแล้วครับ!' : 'If you see this, the system is working perfectly!',
        );
      },
      icon: const Icon(Icons.notifications_active_rounded),
      label: Text(isThai ? 'ทดสอบแจ้งเตือนทันที' : 'Test Immediate Alert'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.5),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  Widget _buildTestInOneMinuteButton(BuildContext context, bool isThai) {
    return ElevatedButton.icon(
      onPressed: () async {
        await NotificationService().scheduleTestInOneMinute();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isThai
                    ? 'ตั้งเตือนทดสอบอีก 1 นาทีเรียบร้อยแล้ว ⏰'
                    : 'Scheduled test alert in 1 minute ⏰',
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppTheme.primaryBlue,
            ),
          );
        }
      },
      icon: const Icon(Icons.timer_rounded),
      label: Text(isThai ? 'ทดสอบตั้งเตือนอีก 1 นาที (Test 1 min)' : 'Test in 1 minute'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.orange.withValues(alpha: 0.5),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  Widget _buildShowPendingButton(BuildContext context, bool isThai) {
    return ElevatedButton.icon(
      onPressed: () async {
        final count = await NotificationService().getPendingNotificationCount();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isThai
                    ? 'มีรายการแจ้งเตือนค้างอยู่ทั้งหมด: $count รายการ 📌'
                    : 'Pending notification requests: $count 📌',
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.purple.shade700,
            ),
          );
        }
      },
      icon: const Icon(Icons.pending_actions_rounded),
      label: Text(isThai ? 'แสดงรายการที่ค้างอยู่ (Show pending)' : 'Show pending'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.purple.withValues(alpha: 0.5),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 25, 10, 10),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildLeadTimeSelector(RoutineProvider provider, bool isThai) {
    final options = [0, 5, 10, 15];
    final labels = isThai 
        ? ['ตรงเวลา', '5 นาที', '10 นาที', '15 นาที'] 
        : ['On Time', '5m early', '10m early', '15m early'];

    return Opacity(
      opacity: provider.notificationsEnabled ? 1.0 : 0.4,
      child: AbsorbPointer(
        absorbing: !provider.notificationsEnabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final isSelected = provider.notificationLeadTime == options[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ChoiceChip(
                      label: Text(labels[index]),
                      selected: isSelected,
                      onSelected: (val) {
                        if (val) provider.setNotificationLeadTime(options[index]);
                      },
                      selectedColor: AppTheme.primaryBlue,
                      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.white70),
                      backgroundColor: Colors.white10,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                isThai
                    ? 'ใช้กับกิจกรรมที่ไม่ได้ตั้งค่าแจ้งเตือนแยก สามารถตั้งแยกรายกิจกรรมได้ในหน้าแก้ไขกิจกรรม'
                    : 'Applies to habits that do not have custom reminder settings. Can be customized per habit in the edit screen.',
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailySummaryToggles(BuildContext context, RoutineProvider provider, bool isThai) {
    return Opacity(
      opacity: provider.notificationsEnabled ? 1.0 : 0.4,
      child: AbsorbPointer(
        absorbing: !provider.notificationsEnabled,
        child: Column(
          children: [
            _buildSettingRow(
              isThai ? 'สรุปช่วงเช้า' : 'Morning Summary',
              Icons.wb_twilight_rounded,
              provider.morningSummaryEnabled,
              (val) => provider.toggleMorningSummary(val),
              trailing: Text(provider.morningSummaryTime.format(context), style: const TextStyle(color: Colors.white70)),
            ),
            const SizedBox(height: 10),
            _buildSettingRow(
              isThai ? 'สรุปช่วงเย็น' : 'Evening Summary',
              Icons.nightlight_round,
              provider.eveningSummaryEnabled,
              (val) => provider.toggleEveningSummary(val),
              trailing: Text(provider.eveningSummaryTime.format(context), style: const TextStyle(color: Colors.white70)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakToggle(RoutineProvider provider, bool isThai) {
    return Opacity(
      opacity: provider.notificationsEnabled ? 1.0 : 0.4,
      child: AbsorbPointer(
        absorbing: !provider.notificationsEnabled,
        child: _buildSettingRow(
          isThai ? 'แจ้งเตือน Streak 🔥' : 'Streak Notifications',
          Icons.local_fire_department_rounded,
          provider.streakNotificationsEnabled,
          (val) => provider.toggleStreakNotifications(val),
        ),
      ),
    );
  }

  Widget _buildSoundVibrationToggles(RoutineProvider provider, bool isThai) {
    return Opacity(
      opacity: provider.notificationsEnabled ? 1.0 : 0.4,
      child: AbsorbPointer(
        absorbing: !provider.notificationsEnabled,
        child: Column(
          children: [
            _buildSettingRow(isThai ? 'เสียงแจ้งเตือน' : 'Alert Sound', Icons.volume_up_rounded, provider.alertSoundEnabled, (val) => provider.toggleAlertSound(val)),
            const SizedBox(height: 10),
            _buildSettingRow(isThai ? 'สั่น' : 'Vibration', Icons.vibration_rounded, provider.vibrationEnabled, (val) => provider.toggleVibration(val)),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingRow(String title, IconData icon, bool value, Function(bool) onChanged, {Widget? trailing}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.white70),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)),
        trailing: trailing ?? Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppTheme.accentCyan,
        ),
      ),
    );
  }
}
