# คู่มือเตรียมตัวนำเสนอและตอบคำถามอาจารย์ (Presentation & Q&A Defense Guide)
**โปรเจกต์:** RoutineTracker (แอปพลิเคชันติดตามกิจวัตรและสร้างวินัย)  
**เฟรมเวิร์ก:** Flutter (Dart) + Provider State Management + SharedPreferences + Local Notifications  

---

## 📌 บทสรุปโครงสร้างโปรเจกต์ (Overall Project Architecture)

โปรเจกต์นี้ใช้สถาปัตยกรรม **Clean Architecture / Provider Pattern** แบ่งแยกหน้าที่ชัดเจน ออกเป็น 6 เลเยอร์หลัก:

```
lib/
├── main.dart                          # จุดเริ่มต้นแอป (Entry Point) & Navigation หลัก
├── models/                            # โครงสร้างข้อมูล (Data Models)
│   ├── routine.dart                   # โมเดล Routine, Task และ Enum Category
│   └── badge.dart                     # โมเดล เหรียญรางวัล (HabitBadge)
├── providers/                         # จัดการสถานะแอป (State Management & Business Logic)
│   └── routine_provider.dart          # RoutineProvider (ศูนย์กลางข้อมูลหลัก)
├── services/                          # การติดต่อบริการภายนอก/ระบบปฏิบัติการ (Services)
│   └── notification_service.dart     # ระบบแจ้งเตือน (Flutter Local Notifications)
├── theme/                             # การกำหนดธีมของแอปพลิเคชัน (Global Theme)
│   └── app_theme.dart                 # ธีมสว่าง/มืด (Material 3 Theme Data)
├── widgets/                           # คอมโพเนนต์ UI ที่ใช้ซ้ำได้ (Reusable Custom Widgets)
│   ├── background_wrapper.dart        # วิดเจ็ตจัดการพื้นหลังแบบ Gradient เคลื่อนไหวตามธีม
│   └── glass_card.dart                # การ์ดตกแต่งสไตล์ Glassmorphism
└── screens/                           # หน้าจอหลักของแอปพลิเคชัน (UI Views)
    ├── dashboard_screen.dart          # หน้าภาพรวม (Overview / Home)
    ├── checklist_screen.dart          # หน้าเช็คลิสต์งานประจำวัน (Tasks)
    ├── routines_screen.dart           # หน้าจัดการกิจวัตร (Habits CRUD)
    ├── add_routine_screen.dart        # หน้าฟอร์มเพิ่ม/แก้ไขกิจวัตร
    ├── statistics_screen.dart         # หน้าสถิติและเหรียญรางวัล (Bar Chart)
    ├── calendar_screen.dart           # หน้าปฏิทินย้อนหลัง (Calendar Heatmap)
    ├── settings_screen.dart           # หน้าตั้งค่าโปรไฟล์และธีม
    └── settings/
        └── notification_settings_screen.dart # หน้าตั้งค่าแจ้งเตือนเชิงลึก
```

---

## 🔍 เจาะลึกโค้ดและการทำงานแต่ละส่วน (Detailed Code Explanation)

### 1. `lib/main.dart` (จุดเริ่มต้นของแอป)
* **หน้าที่:** เป็น Entry Point ของแอปพลิเคชัน
* **โค้ดสำคัญและการอธิบาย:**
  * `WidgetsFlutterBinding.ensureInitialized()`: บังคับให้ Flutter Engine พร้อมทำงานก่อนเรียก async API ต่างๆ (เช่น Notifications หรือ SharedPreferences)
  * `NotificationService().init()` & `requestPermissions()`: ตั้งค่าระบบแจ้งเตือนและขอสิทธิ์ Notification จากระบบ Android/iOS
  * `initializeDateFormatting('th')` / `('en')`: กำหนด Locale ให้ package `intl` เพื่อแปลงวันที่เป็นภาษาไทยและอังกฤษ
  * `ChangeNotifierProvider(create: (_) => RoutineProvider())`: ใช้ package `provider` ครอบทับแอปทั้งใบ เพื่อให้ทุกหน้าจอสามารถเข้าถึงข้อมูล `RoutineProvider` ได้โดยตรง
  * `IndexedStack(index: _selectedIndex, children: _screens)`: ใช้ใน `MainNavigation` เพื่อสลับหน้า Bottom Navigation Bar โดย **ไม่ทำลาย State ของหน้าเดิม** (ทำให้เปิดกลับมาแล้วหน้าไม่ถูก reload ใหม่)
  * `HapticFeedback.lightImpact()`: สร้างแรงสั่นเบาๆ เวลาผู้ใช้กดเปลี่ยนเมนู

---

### 2. `lib/models/` (การออกแบบข้อมูล)

#### 2.1 `routine.dart`
* **`enum Category`**: กำหนดหมวดหมู่ของกิจวัตร (`health`, `work`, `personal`, `education`, `fitness`, `other`)
* **`extension CategoryExtension`**: ส่วนขยาย getter ให้ enum คืนค่า `name`, `color` และ `icon` ประจำหมวดหมู่ ช่วยให้โค้ดส่วน UI สะอาด
* **`class Routine`**: เก็บข้อมูลกิจกรรมหลัก
  * `id`: รหัสประจำตัว (Unique ID)
  * `time`: เวลาที่ต้องทำประเภท `TimeOfDay`
  * `daysOfWeek`: รายชื่อวันในสัปดาห์ที่ทำ (`[1, 2, 3, 4, 5, 6, 7]`)
  * `reminderOffsetMinutes`: ตั้งเวลาเตือนล่วงหน้าเฉพาะกิจกรรม (เช่น ล่วงหน้า 5 นาที)
  * `toJson()` & `factory Routine.fromJson()`: แปลง Object เป็น JSON Map เพื่อบันทึกลงดิสก์
* **`class Task`**: Instance ของ Routine ในแต่ละวัน
  * `date`: วันที่ที่ต้องทำ
  * `isCompleted`: สถานะทำเสร็จหรือไม่ (`bool`)

#### 2.2 `badge.dart`
* **`class HabitBadge`**: โมเดลเหรียญรางวัล ความสำเร็จ (Gamification)
  * มีรายการคงที่ 4 เหรียญ: `first_step` (ก้าวแรก), `on_fire` (ไฟลุก 3 วัน), `unstoppable` (ต่อเนื่อง 7 วัน), `perfect_week` (สมบูรณ์แบบครบสัปดาห์)
* **`class UnlockedBadgeRecord`**: บันทึก ID เหรียญที่ปลดล็อกพร้อมเวลา `unlockedAt`

---

### 3. `lib/providers/routine_provider.dart` (หัวใจหลักของ Logic & State)
* **หน้าที่:** เป็น State Manager ที่สืบทอดจาก `ChangeNotifier` ทำหน้าที่ประมวลผล Logic ทั้งหมด คอยแจ้งเตือน UI ด้วย `notifyListeners()` เมื่อข้อมูลเปลี่ยน

* **ฟังก์ชันสำคัญ:**
  1. **`_loadFromPrefs()` & `_saveToPrefs()`**:
     - บันทึก/อ่านค่าถาวรลงในอุปกรณ์ด้วย `SharedPreferences`
     - แปลง List ของ Objects เป็น JSON string ผ่าน `jsonEncode()` และอ่านกลับด้วย `jsonDecode()`
  2. **`getTasksForDate(DateTime date)`**:
     - ดึงรายการงานของวันที่กำหนด หากยังไม่มีการสร้าง Task สำหรับ Routine ของวันนั้น ระบบจะ **สร้าง Task ใหม่ให้อัตโนมัติ (Auto-generate)** และจัดเรียงตามเวลา (`time`)
  3. **`toggleTaskCompletion(String taskId, [context])`**:
     - สลับสถานะสำเร็จ/ไม่สำเร็จ
     - คำนวณเปอร์เซ็นต์ความสำเร็จของวันนั้นใหม่ แล้วอัปเดตลง `_weeklyHistory`
     - เรียก `checkAndUnlockBadges(context)` เพื่อตรวจสอบว่าเข้าเงื่อนไขปลดล็อกเหรียญรางวัลหรือไม่
     - บันทึกลง SharedPreferences และเรียก `notifyListeners()`
  4. **`getStreak()`**:
     - คำนวณจำนวนวันทำสำเร็จติดต่อกัน (Streak) โดยวนลูปเช็คย้อนหลังจากวันนี้ลงไป ถ้าวันไหนมี `getCompletionRateForDate >= 1.0` ก็นับเพิ่มเรื่อยๆ
  5. **`checkAndUnlockBadges()`**:
     - ตรวจสอบเงื่อนไขเหรียญรางวัล หากปลดล็อกเหรียญใหม่ จะเพิ่มลง `_unlockedBadges` และแสดง `SnackBar` แจ้งเตือนสไตล์ลอย (Floating) บนหน้าจอ
  6. **`_scheduleRoutineNotification(Routine routine)`**:
     - คำนวณเวลาล่วงหน้า (`_calculateLeadTime`) และสั่งงาน `NotificationService` ให้ตั้งเตือน

---

### 4. `lib/services/notification_service.dart` (การจัดการแจ้งเตือน)
* **หน้าที่:** บริการแจ้งเตือนในระบบ (System Notifications)
* **รูปแบบ:** ใช้ **Singleton Pattern** (`NotificationService._internal()`) เพื่อให้มีเพียง 1 instance ตลอดอายุการใช้งานแอป
* **เทคนิคสำคัญ:**
  * กำหนด TimeZone เป็น `Asia/Bangkok` เพื่อความแม่นยำของเวลาในประเทศไทย
  * ใช้ `zonedSchedule()` ของ `flutter_local_notifications` พร้อมตั้งค่า `matchDateTimeComponents: DateTimeComponents.time` เพื่อให้ระบบ **ตั้งเตือนซ้ำทุกวันตามเวลาเดิม**
  * มีระบบเช็ค `canScheduleExactNotifications()` บน Android เพื่อเลือกระหว่าง `exactAllowWhileIdle` (เตือนตรงเป๊ะ) หรือ `inexactAllowWhileIdle` (เพื่อประหยัดแบตเตอรี่)
  * มีฟังก์ชันทดสอบสำหรับระบบ: `showImmediateNotification()` (เตือนทันที) และ `scheduleTestInOneMinute()` (เตือนในอีก 1 นาที)

---

### 5. `lib/theme/` และ `lib/widgets/` (การออกแบบ Visual Design & Reusable Custom Widgets)

#### 5.1 `lib/theme/app_theme.dart` (การตั้งค่าธีมหลักแบบ Material 3)
* **หน้าที่:** เป็นศูนย์กลางควบคุมโทนสีและสไตล์ visual ทั้งหมดของแอปพลิเคชัน
* **โค้ดสำคัญ:**
  * กำหนดค่าคงที่ของสีประจำแอป เช่น `primaryBlue` (`0xFF2E5BFF`), `accentCyan` (`0xFF00D1FF`), `softPurple` (`0xFF8E54E9`), `backgroundDark` (`0xFF0D1117`), และ `surfaceDark` (`0xFF161B22`)
  * `static ThemeData get lightTheme` และ `static ThemeData get darkTheme`: คืนค่า `ThemeData` ที่เปิดใช้งาน **Material 3 (`useMaterial3: true`)**
  * กำหนดสไตล์ส่วนกลาง เช่น `CardTheme` (ขอบมน 25px), `AppBarTheme` (พื้นหลังโปร่งใส ชิดกลาง), และ `BottomNavigationBarTheme` เพื่อให้ทุกลูกเล่นในแอปมีดีไซน์ที่สอดคล้องกันโดยไม่ต้องเขียนสไตล์ซ้ำในแต่ละหน้า

#### 5.2 `lib/widgets/background_wrapper.dart` (วิดเจ็ตพื้นหลัง Gradient เคลื่อนไหวตามธีม)
* **หน้าที่:** เป็น Reusable Wrapper Widget สำหรับห่อหุ้ม Body ของทุกหน้าจอ เพื่อสร้างพื้นหลังแบบ **LinearGradient** ที่ปรับเปลี่ยนตามสภาวะโหมดมืด/สว่าง และสีธีมที่ผู้ใช้เลือก
* **การทำงาน:**
  * อ่านค่าจาก `RoutineProvider` ผ่าน `Provider.of<RoutineProvider>(context)`
  * ถ้าเปิดโหมดมืด (`isDarkMode == true`): จะสร้าง Gradient โทนดำเข้ม/น้ำเงินเข้ม (`0xFF0D1117` ถึง `AppTheme.backgroundDark`)
  * ถ้าเปิดโหมดสว่าง (`isDarkMode == false`): จะสร้าง Gradient จากสีธีมที่ผู้ใช้เลือก (`provider.themeColor`) ไล่ไปยังสีฟ้าอ่อนสว่าง (`0xFFF0F4FF`)
  * การใช้วิดเจ็ตนี้ช่วยลดการเขียนโค้ด Gradient ซ้ำซ้อนในแต่ละ Screen และทำให้การเปลี่ยนสีธีมมีผลทั้งแอปทันที

#### 5.3 `lib/widgets/glass_card.dart` (วิดเจ็ตการ์ดโปร่งใสสไตล์ Glassmorphism)
* **หน้าที่:** เป็น Custom Container สำหรับสร้างการ์ดที่มีลักษณะมนสวยงาม พร้อมเงาฟุ้ง (Soft BoxShadow) และการปรับแต่ง Padding/BorderRadius ได้ยืดหยุ่น
* **จุดเด่น:** ถูกออกแบบมาให้ประมวลผลได้อย่างรวดเร็วที่ 60fps โดยไม่ทำให้เฟรมเรตร่วง (Optimized for performance)

---

### 6. `lib/screens/` (หน้าจอใช้งาน UI)

#### 6.1 `dashboard_screen.dart` (หน้าภาพรวม)
* ใช้ `CustomScrollView` + `SliverAppBar` ให้ความรู้สึกนุ่มนวล
* **Card คำคมแรงบันดาลใจ**: กดแล้วสุ่มคำคมใหม่ (`generateRandomMotivation()`)
* **CircularProgressIndicator**: แสดงกราฟวงกลมเปอร์เซ็นต์ความสำเร็จประจำวันแบบ Real-time
* **Live Task Checklist**: ดึงรายการงานวันนี้มาแสดง สามารถกดเช็คเพื่อทำเครื่องหมายสำเร็จได้ทันที

#### 6.2 `checklist_screen.dart` (หน้าเช็คลิสต์งาน)
* แสดงวันที่ปัจจุบันอย่างงดงามด้วย `DateFormat` ทั้งภาษาไทยและอังกฤษ
* แสดง **Focus Level Card** บอกสถิติว่าทำเสร็จไปกี่งานจากทั้งหมด
* รายการงานสามารถกดเพื่อสลับสถานะสำเร็จพร้อมมี SnackBar แจ้งเตือนผลลัพธ์

#### 6.3 `routines_screen.dart` (หน้าจัดการกิจวัตร)
* มี Filter Chips สำหรับคัดกรองหมวดหมู่ (`All`, `Health`, `Work`, ฯลฯ)
* รองรับ **Dismissible (Swipe to delete)**: ลากรายการไปทางซ้ายเพื่อลบ พร้อมมีปุ่ม **UNDO (ยกเลิกการลบ)** ย้อนกลับข้อมูลได้
* แสดง Badge สัญลักษณ์การตั้งเวลาเตือน (เช่น `-5m`) ข้างเวลา

#### 6.4 `add_routine_screen.dart` (หน้าเพิ่ม/แก้ไขกิจวัตร)
* เป็นฟอร์มกรอกข้อมูลแบบครบถ้วน:
  * ชื่อกิจกรรม (`TextField`)
  * ตัวเลือกเวลา (`showTimePicker`)
  * ตัวเลือกหมวดหมู่ (`GridView` ของ Category พร้อมสีและไอคอน)
  * ตัวเลือกเวลาแจ้งเตือนเตือนล่วงหน้าแบบกำหนดเอง (ค่าเริ่มต้น, ตรงเวลา, 5/10/15 นาที)

#### 6.5 `statistics_screen.dart` (หน้าสถิติและผลงาน)
* ใช้แพ็กเกจ `fl_chart` สร้าง **BarChart (กราฟแท่ง)** แสดงผลงานย้อนหลัง 7 วัน
* แท่งกราฟเปลี่ยนสีสว่างเมื่อทำผลงานถึงเป้าหมายรายสัปดาห์ (`weeklyGoalPercent`)
* มีส่วนแสดง **Badges (เหรียญรางวัล)** 4 แบบ หากปลดล็อกแล้วจะแสดงสีพร้อมวันที่ปลดล็อก

#### 6.6 `calendar_screen.dart` (หน้าปฏิทินย้อนหลัง Heatmap)
* คำนวณการแสดงผลปฏิทินตามเดือนที่เลือก (ย้อนหลัง/ถัดไปได้)
* แสดงเฉดสีของแต่ละวันตามระดับความสำเร็จ (0%, <50%, >=50%, 100%) คล้าย GitHub Contribution Heatmap
* เมื่อกะเทาะกดที่วันที่ใดๆ จะเปิด **BottomSheet Detail** แสดงรายชื่อกิจกรรมและสถานะของวันนั้นๆ

#### 6.7 `settings_screen.dart` & `notification_settings_screen.dart`
* ปรับแต่งได้หลากหลาย:
  * ปรับเป้าหมายความสำเร็จรายสัปดาห์ (Weekly Goal Slider)
  * เปลี่ยนโทนสี Theme Gradient (มี 6 สีให้เลือก)
  * สลับโหมด Dark Mode / Light Mode
  * สลับภาษา ไทย / อังกฤษ
  * หน้าตั้งค่าการแจ้งเตือนละเอียด: ทดสอบเตือนทันที, ทดสอบใน 1 นาที, เช็คจำนวนค้างในระบบ (Pending requests)

---

## ❓ ตัวอย่างคำถามอาจารย์ที่มักจะโดนถาม & แนวทางการตอบ (Expected Q&A Defense)

### 💬 คำถามที่ 1: "แอปนี้ใช้สถาปัตยกรรมอะไรในการจัดการ State (State Management) แล้วทำไมถึงเลือกวิธีนี้?"
* **แนวตอบ:**  
  "แอปนี้ใช้ **Provider Pattern (`ChangeNotifier`)** ครับ โดยมีคลาส `RoutineProvider` เป็นศูนย์กลางในการเก็บ State และ Business Logic ทั้งหมด เหตุผลที่เลือกใช้วิธีนี้เพราะ:
  1. โครงสร้างไม่ซับซ้อนเกินไป เหมาะกับแอปพลิเคชันขนาดเล็กลูกเล่นครบถ้วน
  2. ช่วยแยก Business Logic ออกจาก UI เลเยอร์อย่างชัดเจน (Clean Code)
  3. เมื่อข้อมูลใน Provider เปลี่ยนแปลง เราเพียงเรียก `notifyListeners()` ตัว Flutter UI ที่เรียกใช้ `Consumer` หรือ `Provider.of(context)` ก็จะทำการ Rebuild เฉพาะส่วนที่จำเป็นครับ"

---

### 💬 คำถามที่ 2: "ข้อมูลในแอปถูกเก็บไว้ที่ไหน พอปิดแอปแล้วเปิดใหม่ ข้อมูลจะหายไหม?"
* **แนวตอบ:**  
  "ข้อมูลไม่หายครับ เพราะเราใช้แพ็กเกจ **`shared_preferences`** ในการบันทึกข้อมูลลงใน Local Storage ของอุปกรณ์ โดยวิธีการคือ:
  - เมื่อมีข้อมูลเปลี่ยน เช่น เพิ่มกิจวัตร หรือกดเช็คลิสต์สำเร็จ คลาส `RoutineProvider` จะแปลง Object ต่างๆ ให้กลายเป็น **JSON String** ด้วย `jsonEncode()` แล้วเซฟลงใน Keys เช่น `'routines'`, `'tasks'`, `'unlockedBadges'`
  - เมื่อเปิดแอปขึ้นมาใหม่ ฟังก์ชัน `_loadFromPrefs()` ใน Constructor ของ Provider จะอ่าน JSON String ออกมาและทำการดึงกลับเป็น Object ด้วย `jsonDecode()` อัตโนมัติครับ"

---

### 💬 คำถามที่ 3: "ทำไมถึงแยกโฟลเดอร์ `theme/` และ `widgets/` ออกจากโฟลเดอร์ `screens/`?"
* **แนวตอบ:**  
  "การแยก `theme/` และ `widgets/` ออกมา เป็นหลักการ **Reusability และ Separation of Concerns** ของการเขียนโปรแกรมที่ดีครับ:
  - **`theme/app_theme.dart`**: ใช้เป็นศูนย์กลางควบคุมสไตล์ สี และฟอนต์ของแอปทั้งใบ เมื่อต้องการปรับแต่งสีหรือขอบมุมของ UI ไม่ต้องไล่แก้ทีละหน้า แต่แก้ที่ `app_theme.dart` จุดเดียวจะมีผลทั่วทั้งแอป
  - **`widgets/`**: เก็บ Reusable Custom Widgets เช่น `BackgroundWrapper` และ `GlassCard` ซึ่งเป็นคอมโพเนนต์ที่ต้องถูกเรียกใช้ซ้ำๆ ในหลายๆ หน้าจอ (Dashboard, Checklist, Settings ฯลฯ) การแยกเขียนเป็น Custom Widget ช่วยลดการ duplicate โค้ด ทำให้ไฟล์ในโฟลเดอร์ `screens/` อ่านง่ายและดูแลรักษาง่ายครับ"

---

### 💬 คำถามที่ 4: "ระบบการแจ้งเตือน (Notifications) ทำงานอย่างไร มีขั้นตอนอย่างไรในการตั้งเวลาเตือน?"
* **แนวตอบ:**  
  "เราใช้แพ็กเกจ **`flutter_local_notifications`** ร่วมกับ **`timezone`** ครับ โดยมีขั้นตอนดังนี้:
  1. ใน `main.dart` เราจะทำการเรียก `NotificationService().init()` ตั้งค่า TimeZone เป็น `'Asia/Bangkok'` และขอสิทธิ์อนุญาตแจ้งเตือนจากผู้ใช้
  2. เมื่อสร้างหรือแก้ไข Routine เราจะนำเวลา (`TimeOfDay`) มาคำนวณหักลบเวลาเตือนล่วงหน้า (Lead Time)
  3. จากนั้นส่งเวลาเข้าไปที่ฟังก์ชัน `zonedSchedule()` พร้อมระบุ `matchDateTimeComponents: DateTimeComponents.time` ซึ่งเป็นการบอก Android/iOS ให้ตั้งเตือนซ้ำทุกๆ วันตามเวลาเดิมครับ"

---

### 💬 คำถามที่ 5: "เวลาเปลี่ยนสลับหน้าใน Bottom Navigation Bar ทำไมแอปถึงไม่โหลดหน้าใหม่หรือเสีย State เดิม?"
* **แนวตอบ:**  
  "เพราะใน `main.dart` โครงสร้าง UI หลักเราเลือกใช้ **`IndexedStack`** ครอบส่วนของ Body ไว้ครับ โดย `IndexedStack` จะทำการ Render ทุก Screen ทิ้งไว้ใน Memory และทำการสลับแค่ดัชนีภาพการมองเห็น (Index) เท่านั้น ทำให้ State ของแต่ละหน้าจอ (เช่น ตำแหน่งการ Scroll หรือการเลือกหมวดหมู่) ยังคงถูกรักษาไว้อย่างสมบูรณ์ครับ"

---

### 💬 คำถามที่ 6: "ระบบคำนวณ Streak (การทำต่อเนื่อง) และเหรียญรางวัล (Badges) มีอัลกอริทึมทำงานอย่างไร?"
* **แนวตอบ:**  
  "
  - **การคำนวณ Streak (`getStreak()`):** ระบบจะเริ่มต้นตรวจตั้งแต่วันปัจจุบัน ย้อนกลับไปทีละ 1 วัน โดยเช็คว่าอัตราความสำเร็จของวันนั้น (`getCompletionRateForDate`) เท่ากับ 100% (1.0) หรือไม่ ถ้าใช่จะบวกค่า Streak เพิ่มขึ้น 1 และลูปไปเรื่อยๆ จนกว่าจะเจอวันที่ทำไม่ครบ จึงจะหยุดนับครับ
  - **ระบบ Badges (`checkAndUnlockBadges()`):** จะทำงานทุกครั้งที่มีการกดเช็คลิสต์งาน โดยจะนำค่า Streak, จำนวน Routine ทั้งหมด, หรือประวัติผลงานในสัปดาห์นั้นมาตรวจสอบกับเงื่อนไขของเหรียญ หากเข้าเงื่อนไขและยังไม่เคยปลดล็อก ระบบจะบันทึกวันที่ปลดล็อกลง SharedPreferences และเด้ง SnackBar แจ้งเตือนความยินดีบนหน้าจอทันทีครับ
  "

---

### 💬 คำถามที่ 7: "กราฟสถิติในหน้า Statistics สร้างขึ้นมาอย่างไร?"
* **แนวตอบ:**  
  "เราใช้แพ็กเกจ **`fl_chart`** ในการวาด `BarChart` ครับ โดยสร้าง `BarChartGroupData` ย้อนหลัง 7 วัน (ตั้งแต่วันปัจจุบันย้อนไปถึง 6 วันก่อน) ดึงค่าเปอร์เซ็นต์ความสำเร็จของแต่ละวันจาก `getCompletionRateForDate()` มาเป็นความสูงของแท่งกราฟ (`toY`) และถ้าเปอร์เซ็นต์สูงเกินกว่าเป้าหมายรายสัปดาห์ แท่งกราฟจะเปลี่ยนเป็นสีสว่าง (`accentCyan`) เพื่อแสดงความสำเร็จครับ"

---

## 💡 ทริคสำหรับการนำเสนอให้ได้คะแนนเต็ม 🌟
1. **พูดถึงจุดเด่น User Experience (UX):** เน้นย้ำเรื่องความลื่นไหล การใช้ Haptic Feedback ตอนกดปุ่ม, การรองรับ Dark Mode/Light Mode และการสลับภาษา ไทย/อังกฤษ ได้ทันที
2. **เน้นความแม่นยำด้าน Architecture:** ย้ำว่าโค้ดมีการแบ่ง Folder เป็นส่วนๆ (Models, Providers, Services, Theme, Widgets, Screens) ไม่เขียนโค้ดสปาเก็ตตี้รวมกันในไฟล์เดียว
3. **สาธิตฟีเจอร์เด็ดให้อาจารย์ดู:**
   - ทดสอบกดปุ่ม **"ทดสอบแจ้งเตือนทันที"** หรือ **"ทดสอบตั้งเตือนอีก 1 นาที"** ในหน้าตั้งค่า
   - ทดสอบสไลด์ลบรายการแล้วกด **UNDO**
   - สาธิตการกดเปลี่ยนคำคมแรงบันดาลใจ
   - เปิดหน้าปฏิทินย้อนหลัง Heatmap และกดดูรายละเอียดแต่ละวัน
