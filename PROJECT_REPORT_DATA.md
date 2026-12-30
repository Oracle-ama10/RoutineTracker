# รายงานสกัดข้อมูลโปรเจกต์ RoutineTracker สำหรับทำรายงาน 5 บท

> **โปรเจกต์:** RoutineTracker (Flutter)  
> **พาธโปรเจกต์:** `C:\Users\LENOVO\StudioProjects\RoutineTracker`  
> **วันสกัดข้อมูล:** 18 มีนาคม 2026  
> **กติกา:** สกัดข้อมูลจากการอ่านโค้ดและไฟล์ตั้งค่าจริงในโปรเจกต์ 100% ไม่มีการเดา

---

# บทที่ 1: ข้อมูลภาพรวม เทคโนโลยี และโครงสร้างโฟลเดอร์ (Prompt 1)

## 1. ข้อมูลโปรเจกต์
* **ชื่อโปรเจกต์ใน `pubspec.yaml` (name):** `untitled`
* **คำอธิบาย (description):** `"A new Flutter project."`
* **เวอร์ชันโปรเจกต์ (version):** `1.0.0+1`
* **ชื่อแอปที่แสดงบนมือถือ (`android:label` ใน `AndroidManifest.xml`):** `untitled`
* **Application ID (`applicationId` ใน `android/app/build.gradle.kts`):** `com.example.untitled`
* **Environment SDK Constraint:**
  * Dart / Flutter SDK: `sdk: ^3.12.2` (จาก `pubspec.yaml`)
* **Android SDK Configurations (จาก `android/app/build.gradle.kts`):**
  * `minSdk`: `flutter.minSdkVersion` (SDK 21 / Android 5.0)
  * `targetSdk`: `flutter.targetSdkVersion`
  * `compileSdk`: `flutter.compileSdkVersion`
* **โฟลเดอร์แพลตฟอร์มที่มีในโปรเจกต์:**
  * มีโฟลเดอร์ครบ 6 แพลตฟอร์ม: `android`, `ios`, `web`, `linux`, `macos`, `windows`
  * **แพลตฟอร์มที่ตั้งใจรองรับหลัก:** **Android** (มีการกำหนดสิทธิ์ Permissions, Scheduled Receivers และ ProGuard rules ใน `android/app/` ไว้เฉพาะ)

---

## 2. ตาราง Dependencies และ Dev Dependencies ทั้งหมดจาก `pubspec.yaml`

| แพ็กเกจ | เวอร์ชันที่ประกาศ | หน้าที่ในแอปนี้ | ไฟล์ที่ import ใช้งานจริง |
| :--- | :--- | :--- | :--- |
| **flutter** | `sdk: flutter` | เฟรมเวิร์กหลักสำหรับสร้าง UI และส่วนประกอบแอป | ทุกไฟล์ใน `lib/` (เช่น `package:flutter/material.dart`) |
| **cupertino_icons** | `^1.0.8` | ไอคอนสไตล์ iOS/Cupertino | **ประกาศไว้แต่ไม่ได้ใช้** (ไม่พบการ import หรือเรียกใช้ `CupertinoIcons` ใน `lib/`) |
| **provider** | `^6.1.2` | การจัดการสถานะ (State Management) | `main.dart`, `widgets/background_wrapper.dart`, `screens/add_routine_screen.dart`, `screens/calendar_screen.dart`, `screens/checklist_screen.dart`, `screens/dashboard_screen.dart`, `screens/routines_screen.dart`, `screens/settings/notification_settings_screen.dart`, `screens/settings_screen.dart`, `screens/statistics_screen.dart` |
| **fl_chart** | `^0.70.2` | วาด กราฟแท่ง (BarChart) แสดงสถิติย้อนหลัง 7 วัน | `screens/statistics_screen.dart` |
| **intl** | `^0.20.2` | แปลงและจัดรูปแบบวันที่/เวลา และตั้งค่า Locale | `main.dart`, `providers/routine_provider.dart`, `screens/calendar_screen.dart`, `screens/checklist_screen.dart`, `screens/statistics_screen.dart` |
| **intl_utils** | `^2.8.16` | เครื่องมือช่วยทำ Localization (i18n) | **ประกาศไว้แต่ไม่ได้ใช้** (ไม่พบการ import ใน `lib/`) |
| **flutter_local_notifications** | `^18.0.1` | ระบบแจ้งเตือนท้องถิ่น (Local Notifications) | `services/notification_service.dart` |
| **timezone** | `^0.10.0` | จัดการเขตเวลา (Timezone) สำหรับตั้งเวลาแจ้งเตือน | `services/notification_service.dart` |
| **shared_preferences** | `^2.2.2` | บันทึกข้อมูลลงดิสก์ฝั่ง Local Storage (JSON String) | `providers/routine_provider.dart` |
| **flutter_test** *(dev)* | `sdk: flutter` | ชุดเครื่องมือสำหรับการเขียน Automated Test | ไม่พบไฟล์ทดสอบใน `test/` |
| **flutter_lints** *(dev)* | `^6.0.0` | กฎการตรวจคุณภาพโค้ด Static Analysis | อ้างอิงใน `analysis_options.yaml` (`package:flutter_lints/flutter.yaml`) |

---

## 3. โครงสร้างโฟลเดอร์ `lib/`

### 3.1 ตารางสรุปโฟลเดอร์ใน `lib/`
| โฟลเดอร์ / ไฟล์หลัก | จำนวนไฟล์ | หน้าที่ |
| :--- | :---: | :--- |
| `lib/` (Root) | 1 | `main.dart` จุดเริ่มต้นแอปพลิเคชัน และ Navigation หลัก |
| `lib/models/` | 2 | โครงสร้างข้อมูล (Data Models) ของ Routine, Task และ HabitBadge |
| `lib/providers/` | 1 | คลาสจัดการสถานะหลักและ Business Logic (`RoutineProvider`) |
| `lib/services/` | 1 | บริการติดต่อระบบปฏิบัติการแจ้งเตือน (`NotificationService`) |
| `lib/theme/` | 1 | การกำหนดธีมของแอปพลิเคชัน (Material 3 Theme Data) |
| `lib/widgets/` | 2 | คอมโพเนนต์ UI ที่ใช้ซ้ำได้ (`BackgroundWrapper`, `GlassCard`) |
| `lib/screens/` | 8 | หน้าจอการทำงานหลักและหน้าจอย่อยทั้งหมดของแอป |

### 3.2 รายชื่อไฟล์ `.dart` ทุกไฟล์ใน `lib/` พร้อมหน้าที่
1. `lib/main.dart`: จุดเริ่มต้นแอป (Entry Point), ตั้งค่า Notification, Date Format, Provider และ Bottom Navigation Bar ด้วย `IndexedStack`
2. `lib/models/badge.dart`: โมเดลข้อมูลเหรียญรางวัล (`HabitBadge`) รายการเหรียญรางวัลคงที่ 4 แบบ และสถิติการปลดล็อก (`UnlockedBadgeRecord`)
3. `lib/models/routine.dart`: โมเดลข้อมูลกิจวัตร (`Routine`), รายการงานประจำวัน (`Task`), หมวดหมู่ (`Category`) พร้อม JSON serialization
4. `lib/providers/routine_provider.dart`: คลาสจัดการสถานะหลัก (State Management) สืบทอด `ChangeNotifier` สำหรับประมวลผลข้อมูล CRUD Routine, Task, Streak, Badges, Settings และการบันทึกข้อมูลด้วย `SharedPreferences`
5. `lib/services/notification_service.dart`: คลาสบริการจัดการระบบแจ้งเตือนท้องถิ่น (Local Notification) แบบ Singleton รองรับการขอสิทธิ์, ตั้งเวลา `zonedSchedule`, และทดสอบการแจ้งเตือน
6. `lib/theme/app_theme.dart`: กำหนดธีมหลักของแอปพลิเคชัน ทั้ง Light Mode และ Dark Mode แบบ Material 3 พร้อมสีประจำแอป
7. `lib/widgets/background_wrapper.dart`: Reusable Widget สร้างพื้นหลังแบบ Gradient เคลื่อนไหวตามธีมและโหมดมืด/สว่าง
8. `lib/widgets/glass_card.dart`: Reusable Custom Container ตกแต่งการ์ดดีไซน์โปร่งแสง (Glassmorphism) พร้อมเงาและขอบมน
9. `lib/screens/dashboard_screen.dart`: หน้าภาพรวม (Overview / Home) แสดงคำคมแรงบันดาลใจ กราฟวงกลมความสำเร็จ และ Live Task Checklist ประจำวัน
10. `lib/screens/checklist_screen.dart`: หน้าเช็คลิสต์งานประจำวัน (Tasks) แสดง Focus Level, วันที่ปัจจุบัน และการติ๊กสถานะงาน
11. `lib/screens/routines_screen.dart`: หน้าจัดการกิจวัตร (Habits CRUD) พร้อมระบบ Filter หมวดหมู่ และการปัดลบ (Dismissible Swipe-to-delete) พร้อมปุ่ม UNDO
12. `lib/screens/add_routine_screen.dart`: หน้าฟอร์มเพิ่มและแก้ไขกิจวัตร (Form) พร้อมตัวเลือกเวลา หมวดหมู่ วันในสัปดาห์ และการแจ้งเตือนล่วงหน้า
13. `lib/screens/statistics_screen.dart`: หน้าสถิติและเหรียญรางวัล แสดงกราฟแท่ง (Bar Chart ย้อนหลัง 7 วัน) สถิติรวม และรายการเหรียญรางวัล
14. `lib/screens/calendar_screen.dart`: หน้าปฏิทินย้อนหลัง (Calendar Heatmap) แสดงระดับความสำเร็จเป็นสี และกดดูรายชื่อกิจกรรมใน BottomSheet
15. `lib/screens/settings_screen.dart`: หน้าตั้งค่าทั่วไป (General Settings) เช่น การปรับเป้าหมายรายสัปดาห์ โทนสีธีม โหมดมืด/สว่าง และภาษา
16. `lib/screens/settings/notification_settings_screen.dart`: หน้าตั้งค่าระบบแจ้งเตือนเชิงลึก เช่น การเปิด/ปิดระบบแจ้งเตือนหลัก, สวิตช์แจ้งเตือนย่อย, และปุ่มทดสอบแจ้งเตือน

### 3.3 สถิติจำนวนไฟล์และบรรทัดโค้ด
* **จำนวนไฟล์ `.dart` ทั้งหมดใน `lib/`:** **16 ไฟล์**
* **จำนวนบรรทัดโค้ดรวมทั้งหมด:** **3,292 บรรทัด**
* **วิธีนับ:** คำสั่ง PowerShell `(Get-ChildItem -Recurse C:\Users\LENOVO\StudioProjects\RoutineTracker\lib\*.dart | Get-Content | Measure-Object -Line).Lines`

### 3.4 10 ไฟล์ที่มีจำนวนบรรทัดมากที่สุด
1. `lib/providers/routine_provider.dart`: **427 บรรทัด**
2. `lib/screens/calendar_screen.dart`: **356 บรรทัด**
3. `lib/screens/statistics_screen.dart`: **352 บรรทัด**
4. `lib/screens/dashboard_screen.dart`: **332 บรรทัด**
5. `lib/screens/add_routine_screen.dart`: **294 บรรทัด**
6. `lib/screens/settings/notification_settings_screen.dart`: **289 บรรทัด**
7. `lib/screens/routines_screen.dart`: **288 บรรทัด**
8. `lib/screens/checklist_screen.dart`: **198 บรรทัด**
9. `lib/screens/settings_screen.dart`: **161 บรรทัด**
10. `lib/services/notification_service.dart`: **161 บรรทัด**

---

## 4. Assets, Fonts และการตั้งค่าธีม
* **Assets & Fonts ใน `pubspec.yaml`:** ไม่มีประกาศเพิ่มเติม (ใช้ System Font มาตรฐาน)
* **การตั้งค่าธีม (`lib/theme/app_theme.dart`):**
  * เปิดใช้ **Material 3 (`useMaterial3: true`)**
  * รองรับทั้ง **Light Theme** และ **Dark Theme**
  * สีหลัก: `primaryBlue (0xFF2E5BFF)`, `accentCyan (0xFF00D1FF)`, `softPurple (0xFF8E54E9)`, `backgroundDark (0xFF0D1117)`, `surfaceDark (0xFF161B22)`

---

## 5. เครื่องมือตรวจคุณภาพ และ Automated Tests
* **Static Analysis:** มี `flutter_lints: ^6.0.0` และไฟล์ `analysis_options.yaml`
* **Automated Tests:** มีโฟลเดอร์ `test/` แต่เป็นโฟลเดอร์ว่างเปล่า (ไม่มีไฟล์ทดสอบ)

---

## 6. การตั้งค่า Build ฝั่ง Android
* **Signing Config:** ใน `android/app/build.gradle.kts` ตั้งค่า `signingConfig = signingConfigs.getByName("debug")`
* **ProGuard Rules:** มีไฟล์ `android/app/proguard-rules.pro` กำหนด Keep rules สำหรับ `flutter_local_notifications`, `gson`, `threeten`, และ `io.flutter`
* **Permissions ใน `AndroidManifest.xml`:**
  1. `RECEIVE_BOOT_COMPLETED` (รีเซ็ตแจ้งเตือนหลังเปิดเครื่อง)
  2. `VIBRATE` (สั่นเมื่อแจ้งเตือน)
  3. `USE_EXACT_ALARM` / `SCHEDULE_EXACT_ALARM` (แจ้งเตือนตรงเวลา)
  4. `POST_NOTIFICATIONS` (ขอสิทธิ์แสดงแจ้งเตือน Android 13+)

* **สิ่งที่ตรวจไม่ได้หรือไม่แน่ใจ:**
  1. ไฟล์ Keystore จริงสำหรับการ Release บน Google Play Store
  2. การตั้งค่าพิเศษบน iOS/macOS เนื่องจากเน้นพัฒนาบน Android

---

# บทที่ 2: สถาปัตยกรรม ข้อมูล และการจัดการ State (Prompt 2)

## 1. ชั้นสถาปัตยกรรมที่มีอยู่จริง (Architecture Layers)
โค้ดแบ่งออกเป็น **4 ชั้นหลัก**:
1. **Presentation Layer:** ทุกไฟล์ใน `lib/screens/` และ `lib/widgets/`
2. **State / Domain Layer:** `lib/providers/routine_provider.dart` (`RoutineProvider`)
3. **Data Layer:** `lib/models/routine.dart`, `lib/models/badge.dart` และ `shared_preferences`
4. **Service / System Layer:** `lib/services/notification_service.dart` (`NotificationService`)

### จุดที่ UI เรียก Service ตรงๆ โดยไม่ผ่าน Provider:
* ใน `lib/screens/settings/notification_settings_screen.dart`:
  * บรรทัดที่ 75: `await NotificationService().requestPermissions();`
  * บรรทัดที่ 91: `await NotificationService().showImmediateNotification(...)`
  * บรรทัดที่ 111: `await NotificationService().scheduleTestInOneMinute();`
  * บรรทัดที่ 140: `final count = await NotificationService().getPendingNotificationCount();`

---

## 2. การจัดการ State (`RoutineProvider`)

### 2.1 State Fields ใน `RoutineProvider`
| Field | Type | หน้าที่ |
| :--- | :--- | :--- |
| `_isDarkMode` | `bool` | สถานะโหมดมืด (True/False) |
| `_language` | `AppLanguage` | ภาษาของแอป (`thai` / `english`) |
| `_themeColor` | `Color` | โทนสีธีมหลักที่เลือก |
| `_notificationsEnabled` | `bool` | สวิตช์เปิด/ปิดการแจ้งเตือนหลัก |
| `_notificationLeadTime` | `int` | เวลาเตือนล่วงหน้าเริ่มต้น (นาที) |
| `_weeklyGoalPercent` | `double` | เป้าหมายความสำเร็จรายสัปดาห์ (0.0 - 1.0) |
| `_currentMotivation` | `String` | ข้อความคำคมแรงบันดาลใจปัจจุบัน |
| `_routines` | `List<Routine>` | รายการกิจกรรมทั้งหมด |
| `_tasks` | `List<Task>` | รายการงานประจำวัน |
| `_weeklyHistory` | `Map<String, double>` | ประวัติความสำเร็จรายวัน (`yyyy-MM-dd` -> rate) |
| `_unlockedBadges` | `Map<String, DateTime>` | ประวัติเหรียญรางวัลที่ปลดล็อกแล้ว |

---

### 2.2 Public Methods ใน `RoutineProvider`
* `toggleTheme()`: สลับโหมดมืด/สว่าง (`notifyListeners`, `_saveToPrefs`)
* `toggleNotifications(val)`: เปิด/ปิดการแจ้งเตือนหลัก (`notifyListeners`, `_saveToPrefs`, `_rescheduleAll`)
* `setNotificationLeadTime(min)`: ตั้งเวลาเตือนล่วงหน้า (`notifyListeners`, `_saveToPrefs`, `_rescheduleAll`)
* `toggleTaskCompletion(taskId, [context])`: ติ๊กสลับสถานะงาน คำนวณประวัติและตรวจเหรียญรางวัล (`notifyListeners`, `_saveToPrefs`)
* `addRoutine(routine, [context])`: เพิ่มกิจกรรมใหม่ ตั้งเวลาแจ้งเตือน (`notifyListeners`, `_saveToPrefs`, `_scheduleRoutineNotification`)
* `updateRoutine(updatedRoutine)`: แก้ไขกิจกรรม ยกเลิกและตั้งเวลาแจ้งเตือนใหม่ (`notifyListeners`, `_saveToPrefs`)
* `deleteRoutine(id)`: ลบกิจกรรมและยกเลิกแจ้งเตือน (`notifyListeners`, `_saveToPrefs`)

---

### 2.3 วิธีรับข้อมูลในหน้าจอ (Consumer / Provider.of)
* ส่วนใหญ่ใช้ `Provider.of<RoutineProvider>(context)` ในเมธอด `build()`
* ใน event callbacks ใช้ `Provider.of<RoutineProvider>(context, listen: false)`

---

### 2.4 ลำดับการทำงานของเหตุการณ์: "ผู้ใช้ติ๊กงานว่าเสร็จ"
1. ผู้ใช้กดปุ่มเช็คบ็อกซ์ใน `DashboardScreen` หรือ `ChecklistScreen`
2. เรียก `provider.toggleTaskCompletion(task.id, context)`
3. ใน `RoutineProvider`: สลับ `isCompleted`, อัปเดต `_weeklyHistory['yyyy-MM-dd']`, ตรวจสอบเงื่อนไขเหรียญรางวัล (`checkAndUnlockBadges`), บันทึกลง `SharedPreferences` (`_saveToPrefs`), แล้วเรียก `notifyListeners()`
4. UI Rebuild: กราฟวงกลมเปลี่ยนเปอร์เซ็นต์, ไอคอนเปลี่ยนเป็นสีเขียวพร้อมขีดฆ่าตัวอักษร, และแสดง `SnackBar` แจ้งสถิติ

---

## 3. Data Models
1. **`Routine` (`lib/models/routine.dart`):** `id`, `title`, `description`, `time`, `category`, `daysOfWeek`, `notificationId`, `reminderEnabled`, `reminderOffsetMinutes` พร้อม `copyWith()`, `toJson()`, `fromJson()`
2. **`Task` (`lib/models/routine.dart`):** `id`, `routineId`, `date`, `isCompleted`
3. **`HabitBadge` (`lib/models/badge.dart`):** `id`, `titleTh`, `titleEn`, `descriptionTh`, `descriptionEn`, `icon`, `color` (เหรียญประจำแอป: `first_step`, `on_fire`, `unstoppable`, `perfect_week`)

---

## 4. การเก็บข้อมูล (Data Persistence)
* **ที่เก็บข้อมูลหลัก:** **`SharedPreferences`** (Local Key-Value Storage)
* **ข้อมูลที่อยู่รอดหลังปิดแอป:** โหมดมืด, ภาษา, สีธีม, เป้าหมายรายสัปดาห์, รายการกิจกรรม, สถานะงาน, ประวัติรายวัน, เหรียญรางวัลที่ปลดล็อก
* **ข้อมูลตัวอย่างเริ่มต้น (Initial Seed Data):** มี 4 กิจกรรม (นั่งสมาธิตอนเช้า 07:00, ออกกำลังกาย 08:30, ช่วงเวลาทำงาน 10:00, อ่านหนังสือ 21:00)
* **การเก็บประวัติรายวัน:** บันทึกใส่ Map `yyyy-MM-dd` -> rate **ไม่มีโค้ดตัดข้อมูลทิ้ง (ไม่มี Pruning)**

---

## 5. ลำดับการทำงานตอนเปิดแอป (App Initialization Flow)
`main()` -> `WidgetsFlutterBinding.ensureInitialized()` -> `NotificationService().init()` -> `requestPermissions()` -> `initializeDateFormatting('th'/'en')` -> `runApp()` -> `RoutineProvider()` Constructor -> `_loadFromPrefs()` -> โหลด SharedPreferences -> `checkAndUnlockBadges()` -> `_rescheduleAll()` -> `notifyListeners()`

---

## 6. การนำทาง (Navigation)
* ใช้ `IndexedStack` + `BottomNavigationBar` ใน `MainNavigation` (`lib/main.dart`)
* แท็บล่าง 5 แท็บ: HOME (`DashboardScreen`), TASKS (`ChecklistScreen`), HABITS (`RoutinesScreen`), STATS (`StatisticsScreen`), PROFILE (`SettingsScreen`)
* หน้าอื่นๆ ใช้ `Navigator.of(context).push(MaterialPageRoute(...))`

---

## 7. ธีมและการแสดงผล
* **`GlassCard` (`lib/widgets/glass_card.dart`):** **ไม่ได้ใช้ `BackdropFilter`** (ใช้ `Container` + `BoxShadow` ขอบมน เพื่อหลีกเลี่ยงปัญหา Impeller rendering)
* **Haptic Feedback:** เรียก `HapticFeedback.lightImpact()` เมื่อเปลี่ยนแท็บ

---

## 8. ระบบสองภาษา (Localization)
* ใช้ Enum `AppLanguage { thai, english }` ร่วมกับเงื่อนไข `isThai ? 'ข้อความไทย' : 'English Text'`

---

# บทที่ 3: ฟีเจอร์รายหน้าจอ ระบบแจ้งเตือน และปัญหาที่พบ (Prompt 3)

## 1. รายงานฟีเจอร์รายหน้าจอ (8 หน้า)
1. **`DashboardScreen`:** หน้าภาพรวม คำคมแรงบันดาลใจ กราฟวงกลมเป้าหมาย และ Live Checklist
2. **`ChecklistScreen`:** หน้าเช็คลิสต์งานประจำวันพร้อมตัวเลือกเปลี่ยนวันที่
3. **`RoutinesScreen`:** หน้าจัดการกิจกรรม CRUD พร้อม Filter Chip หมวดหมู่ และการปัดลบ (`Dismissible`) + ปุ่ม UNDO
4. **`AddRoutineScreen`:** หน้าฟอร์มเพิ่ม/แก้ไขกิจกรรม ตัวเลือกเวลา หมวดหมู่ สวิตช์แจ้งเตือน และเลือกระยะเวลาเตือนล่วงหน้า (0, 5, 10, 15 นาที)
5. **`StatisticsScreen`:** หน้าสรุปสถิติ กราฟแท่ง 7 วัน (`fl_chart`), เหรียญรางวัล และทางไปหน้าปฏิทิน
6. **`CalendarScreen`:** หน้าปฏิทินความสำเร็จย้อนหลัง (Heatmap) กดวันที่เพื่อเปิด `showModalBottomSheet`
7. **`SettingsScreen`:** หน้าตั้งค่าโปรไฟล์ โทนสีธีม เป้าหมายรายสัปดาห์ และสลับภาษา
8. **`NotificationSettingsScreen`:** หน้าตั้งค่าแจ้งเตือนเชิงลึก Master Switch, ปุ่มขอสิทธิ์, ปุ่มทดสอบยิงแจ้งเตือนทันที/เตือน 1 นาที

---

## 2. เจาะลึกระบบแจ้งเตือน (Notification System)
* **`NotificationService` (`lib/services/notification_service.dart`):**
  * ใช้ `flutter_local_notifications` + `timezone` (`Asia/Bangkok`)
  * ตั้งเวลาด้วย `zonedSchedule` ซ้ำรายวัน (`matchDateTimeComponents: DateTimeComponents.time`)
  * ตรวจสอบสิทธิ์สวิตช์ exact alarm หากได้สิทธิ์ใช้ `AndroidScheduleMode.exactAllowWhileIdle` หากไม่ได้ใช้ `inexactAllowWhileIdle`
* **จุดเสี่ยงใน Release APK:** Battery optimization ของมือถือแบรนด์จีนอาจฆ่า Background process และสิทธิ์ Exact Alarm บน Android 13+ หากถูกปฏิเสธจะกลายเป็น Inexact Alarm เด้งช้ากว่าเวลาจริง 5-15 นาที

---

## 3. สถิติและแรงจูงใจ
* **Streak:** นำวันปัจจุบันย้อนหลังไปทีละวัน ถ้าระดับความสำเร็จ >= 100% นับเพิ่ม หากต่ำกว่า 100% หยุดนับ
* **Heatmap Calendar:** แบ่งสีตามระดับความสำเร็จ (0%, 1-49%, 50-99%, 100%)

---

## 4. ปัญหาและการแก้ไขที่พบระหว่างพัฒนา (Evidence-Based Issues)
1. **R8 / ProGuard Missing Play Core Classes:** แก้โดยเพิ่ม `-dontwarn com.google.android.play.core.**` ใน `proguard-rules.pro`
2. **Impeller Renderer Bug จาก Glassmorphism:** แก้โดยเปลี่ยน `GlassCard` ไม่ใช้ `BackdropFilter` แต่ใช้ `Container` + `BoxShadow` แทน
3. **แจ้งเตือนหลุดเวลาเมื่อข้ามวัน:** แก้โดยใช้ `timezone` package กำหนด `Asia/Bangkok` คู่กับ `TZDateTime`
4. **Deprecated Warnings จาก Flutter SDK ใหม่:** ปรับเปลี่ยนใช้ `.withValues(alpha: ...)` และ `activeThumbColor`

---

## 5. ผลการตรวจคุณภาพ (Analysis & Test Results)
* **`flutter analyze`:** **0 Errors, 0 Warnings, 5 Info Issues**
* **`flutter test`:** โฟลเดอร์ `test/` ว่างเปล่า

---

## 6. ข้อจำกัดของระบบตามที่เป็นจริง
1. **การเก็บข้อมูลยังเป็นระดับ Local Shared Preferences** (ไม่มี Cloud Sync)
2. **หน้าโปรไฟล์ยังคงเป็น UI แบบ Static**
3. **เน้นการทดสอบและปรับแต่งหลักบนระบบปฏิบัติการ Android**
