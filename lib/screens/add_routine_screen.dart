import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/routine_provider.dart';
import '../models/routine.dart';
import '../theme/app_theme.dart';

class AddRoutineScreen extends StatefulWidget {
  final Routine? routine;

  const AddRoutineScreen({super.key, this.routine});

  @override
  State<AddRoutineScreen> createState() => _AddRoutineScreenState();
}

class _AddRoutineScreenState extends State<AddRoutineScreen> {
  late TextEditingController _titleController;
  late TimeOfDay _time;
  late Category _category;
  late List<int> _selectedDays;
  late bool _reminderEnabled;
  late int? _reminderOffsetMinutes;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.routine?.title ?? '');
    _time = widget.routine?.time ?? TimeOfDay.now();
    _category = widget.routine?.category ?? Category.other;
    _selectedDays = widget.routine?.daysOfWeek ?? [1, 2, 3, 4, 5, 6, 7];
    _reminderEnabled = widget.routine?.reminderEnabled ?? true;
    _reminderOffsetMinutes = widget.routine?.reminderOffsetMinutes;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _save() {
    final provider = Provider.of<RoutineProvider>(context, listen: false);
    final isThai = provider.language == AppLanguage.thai;

    if (_titleController.text.isNotEmpty) {
      if (widget.routine == null) {
        final newRoutine = Routine(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: _titleController.text,
          time: _time,
          category: _category,
          daysOfWeek: _selectedDays,
          reminderEnabled: _reminderEnabled,
          reminderOffsetMinutes: _reminderOffsetMinutes,
        );
        provider.addRoutine(newRoutine);
      } else {
        final updatedRoutine = Routine(
          id: widget.routine!.id,
          title: _titleController.text,
          time: _time,
          category: _category,
          daysOfWeek: _selectedDays,
          notificationId: widget.routine!.notificationId,
          reminderEnabled: _reminderEnabled,
          reminderOffsetMinutes: _reminderOffsetMinutes,
        );
        provider.updateRoutine(updatedRoutine);
      }
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isThai ? 'กรุณาใส่ชื่อกิจกรรม' : 'Please enter a title')),
      );
    }
  }

  String _formatGlobalDefault(int leadMinutes, bool isThai) {
    if (leadMinutes == 0) {
      return isThai ? 'ตรงเวลา' : 'On Time';
    }
    return isThai ? '$leadMinutes นาที' : '${leadMinutes}m early';
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RoutineProvider>(context);
    final isDark = provider.isDarkMode;
    final isThai = provider.language == AppLanguage.thai;
    final isEdit = widget.routine != null;

    final offsetOptions = [null, 0, 5, 10, 15];
    final offsetLabels = isThai
        ? ['ค่าเริ่มต้น', 'ตรงเวลา', '5 นาที', '10 นาที', '15 นาที']
        : ['Default', 'On Time', '5m early', '10m early', '15m early'];

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit 
            ? (isThai ? 'แก้ไขกิจกรรม' : 'Edit Habit') 
            : (isThai ? 'เพิ่มกิจกรรมใหม่' : 'Add New Habit')), 
        elevation: 0
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isThai ? 'คุณต้องการติดตามอะไร?' : 'What do you want to track?', 
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _titleController,
              autofocus: !isEdit,
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                hintText: isThai ? 'เช่น โยคะตอนเช้า' : 'e.g. Morning Yoga',
                filled: true,
                fillColor: isDark ? AppTheme.surfaceDark : Colors.grey.shade100,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                prefixIcon: const Icon(Icons.edit_note_rounded),
              ),
            ),
            const SizedBox(height: 30),
            Text(
              isThai ? 'ตั้งเวลา' : 'Set Time', 
              style: const TextStyle(fontWeight: FontWeight.bold)
            ),
            const SizedBox(height: 15),
            InkWell(
              onTap: () async {
                final picked = await showTimePicker(context: context, initialTime: _time);
                if (picked != null) setState(() => _time = picked);
              },
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.surfaceDark : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_time.format(context), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const Icon(Icons.access_time_filled_rounded, color: AppTheme.primaryBlue),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            Text(
              isThai ? 'เลือกหมวดหมู่' : 'Choose Category', 
              style: const TextStyle(fontWeight: FontWeight.bold)
            ),
            const SizedBox(height: 15),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1.2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: Category.values.length,
              itemBuilder: (context, index) {
                final cat = Category.values[index];
                final isSelected = _category == cat;
                return InkWell(
                  onTap: () => setState(() => _category = cat),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? cat.color.withValues(alpha: 0.2) : (isDark ? AppTheme.surfaceDark : Colors.grey.shade50),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: isSelected ? cat.color : Colors.transparent, width: 2),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(cat.icon, color: isSelected ? cat.color : Colors.grey),
                        const SizedBox(height: 5),
                        Text(
                          isThai ? cat.nameThai : cat.name, 
                          style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 30),
            Text(
              isThai ? 'การแจ้งเตือน' : 'Notifications', 
              style: const TextStyle(fontWeight: FontWeight.bold)
            ),
            const SizedBox(height: 15),
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppTheme.surfaceDark : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(15),
              ),
              child: SwitchListTile(
                title: Text(
                  isThai ? 'แจ้งเตือนกิจกรรมนี้' : 'Enable Habit Reminder',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                value: _reminderEnabled,
                onChanged: (val) => setState(() => _reminderEnabled = val),
                activeThumbColor: AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 15),
            Opacity(
              opacity: _reminderEnabled ? 1.0 : 0.4,
              child: AbsorbPointer(
                absorbing: !_reminderEnabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 45,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: offsetOptions.length,
                        itemBuilder: (context, index) {
                          final option = offsetOptions[index];
                          final isSelected = _reminderOffsetMinutes == option;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(offsetLabels[index]),
                              selected: isSelected,
                              onSelected: (val) {
                                if (val) {
                                  setState(() => _reminderOffsetMinutes = option);
                                }
                              },
                              selectedColor: AppTheme.primaryBlue,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                              backgroundColor: isDark ? AppTheme.surfaceDark : Colors.grey.shade200,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(
                        isThai
                            ? 'ค่าเริ่มต้น = ใช้ตามการตั้งค่าในหน้าโปรไฟล์ (${_formatGlobalDefault(provider.notificationLeadTime, isThai)})'
                            : 'Default = Uses global setting from Profile (${_formatGlobalDefault(provider.notificationLeadTime, isThai)})',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white54 : Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: Text(
                  isEdit 
                    ? (isThai ? 'บันทึกการเปลี่ยนแปลง' : 'SAVE CHANGES') 
                    : (isThai ? 'เริ่มติดตาม' : 'START TRACKING'), 
                  style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

extension CategoryThaiName on Category {
  String get nameThai {
    switch (this) {
      case Category.health: return 'สุขภาพ';
      case Category.work: return 'งาน';
      case Category.personal: return 'ส่วนตัว';
      case Category.education: return 'การศึกษา';
      case Category.fitness: return 'ออกกำลังกาย';
      case Category.other: return 'อื่นๆ';
    }
  }
}
