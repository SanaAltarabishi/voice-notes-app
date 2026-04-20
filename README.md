# Voice Notes app

## 📑 Table of Contents



---
in `lib\core\utils\app_bottom_sheet.dart`
## Why Use a `builder` Instead of Passing a Widget?
```dart
Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext) builder,
  bool showCloseButton = false,
}) async {}
```

We pass a function (`builder`) instead of a pre-built `Widget`. Here’s why:

#### 1. Lazy Evaluation – Build Only When Needed

If you passed a widget directly like this:

```dart
showAppBottomSheet(
  Text('Count: $counter'),
);
```
The string `Count: $counter` would be evaluated immediately when we call `showAppBottomSheet(..)`, even if the bottom sheet hasn’t opened yet.
But with a builder function:
```dart
showAppBottomSheet(
  builder: (context) => Text('Count: $counter'),
);
```
The value of `$counter` is only read at the moment the bottom sheet is actually built—ensuring it always shows the latest state.

💡 Example:
If counter changes from 0 → 999 between calling the function and opening the sheet, the sheet will correctly show 999.

---
#### 2. Correct BuildContext
The context inside the bottom sheet is different from the one in our main screen.
By using a builder, Flutter passes the right context—so we can safely use:
```dart
Theme.of(context)
MediaQuery.of(context)
Navigator.pop(context)
```
All of these will refer to the bottom sheet’s own subtree, not the parent screen.

---
#### 3. Reusability & Flexibility
Our helper becomes generic: it can display any content without knowing what it is in advance.
```dart
void showAppBottomSheet({
  required Widget Function(BuildContext) builder,
}) {
  showModalBottomSheet(
    context: context,
    builder: builder,
  );
}
```
No need to rewrite the bottom sheet logic each time

---
🧠 Key Takeaway
A builder defers construction until the right time and place.
It ensures our UI is:
- Up-to-date
- Context-aware
- Efficient
This pattern is used everywhere in Flutter (showDialog, Navigator.push, LayoutBuilder, etc.) and for good reason

----
----
## 🎨 Adding a Custom Font (e.g.,Tajawal)
####  Step 1: Download the Font
- Go to Google Fonts – Tajawal
- Click "Download family"
- Extract the ZIP file. You’ll get:
   - Tajawal-Regular.ttf
   - Tajawal-Medium.ttf
   - Tajawal-Bold.ttf
🔤 We can replace "Tajawal" with any other font name if we use a different one.
---
#### Step 2: Add Font Files to Your Project
Create a folder in our Flutter project root:
```
your_project/
└── assets/
    └── fonts/
        ├── Tajawal-Regular.ttf
        ├── Tajawal-Medium.ttf
        └── Tajawal-Bold.ttf
```
---
#### Step 3: Declare the Font in pubspec.yaml
Add this under the flutter: section of our pubspec.yaml:
```yaml
flutter:
  fonts:
    - family: Tajawal
      fonts:
        - asset: assets/fonts/Tajawal-Regular.ttf
        - asset: assets/fonts/Tajawal-Medium.ttf
          weight: 500
        - asset: assets/fonts/Tajawal-Bold.ttf
          weight: 700

```
⚠️ Important:
Indentation matters in YAML — use 2 spaces (no tabs).
The family name (Tajawal) must match what we use in our code.
Then run:
```bash
flutter pub get
```
---
#### Step 4: Use the Font in Your App
Update our text style utility class (e.g., AppTextStyles.dart)

---
## 🖼️ Adding a Custom App Icon with `flutter_launcher_icons`
To replace the default Flutter app icon on Android and iOS with our own `.png` image, we use the `flutter_launcher_icons` package. This tool automatically generates all required icon sizes and updates platform-specific files.

No manual editing of Android/iOS folders needed
####  Step 1: Add to Dev Dependencies
Since `flutter_launcher_icons` is only used during development (not in the final app), it belongs in dev_dependencies.
Run this command in our project root:
```bash
flutter pub add --dev flutter_launcher_icons
```
💡 This is equivalent to manually adding it under dev_dependencies in pubspec.yaml.

---
#### Step 2: Prepare Our Icon
- Create a folder: assets/icons/
- Place our square PNG icon (min. 1024×1024 pixels) inside it, e.g.:
`assets/icons/app_icon.png`

Transparent background is optional but recommended.

---
#### Step 3: Configure pubspec.yaml
Add this configuration at the top level (same indentation as flutter:):
```yaml
flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/icons/app_icon.png"
```

---
#### Step 4: Generate the Icons
Run this command once after setup or whenever we change the icon:
```bash
dart run flutter_launcher_icons:main
```
This will:
- Generate all required icon sizes for Android (mipmap-*) and iOS (AppIcon)
- Update AndroidManifest.xml and Xcode project files automatically

---
## 📝 Note: HH vs hh in DateFormat
In Dart’s DateFormat (from the `intl` package):
- HH → 24-hour format (00–23)
Example: 14:30 means 2:30 PM
- hh → 12-hour format (01–12)
Example: 02:30 means 2:30 AM or PM (usually paired with a for AM/PM)

---
## onPressed: null vs onPressed: () {}
Quick reference notes for button behavior & UX implications
#### 🔹 `onPressed: null`

| Aspect | Behavior |
|--------|----------|
| **State** | Button is **disabled** (inactive) |
| **Visual** | Automatically styled as disabled (greyed out, lower opacity) |
| **Interaction** | ❌ Not clickable — taps are ignored, no ripple feedback |
| **Accessibility** | Screen readers announce it as "disabled" |
| **Use Case** | When action is unavailable (empty form, loading, permission denied) |

```dart
ElevatedButton(
  onPressed: null, // Disabled
  child: const Text('Submit'),
)
```
#### 🔹 `onPressed: (){}`
| Aspect | Behavior |
|--------|----------|
| **State** | Button is **enabled** (active) |
| **Visual** | Renders in normal/active style (full color, elevation) |
| **Interaction** | ✅ Clickable — shows ripple feedback, but executes empty logic |
| **Accessibility** | Screen readers announce it as "button", ready to activate |
| **Use Case** | Prototyping, placeholder functionality, deferred logic |
```dart
ElevatedButton(
  onPressed: () {
    // TODO: Add logic later
  }, // Enabled, but does nothing
  child: const Text('Submit'),
)
```
#### When to Use Which?
Is the action available & ready to execute right now?

│
├─ No  → Use `onPressed: null`

│
│
└─ Yes → Use `onPressed: () { /* your code */ }`


---
## Understanding `RelativeRect.fromLTRB` in Flutter's `showMenu`

 why the API requires distances from all four screen edges instead of simple `(x, y)` coordinates.

---

####  What This Code Does

```dart
showMenu(
  context: context,
  position: RelativeRect.fromLTRB(
    offset.dx,                              // distance from left edge
    offset.dy,                              // distance from top edge
    MediaQuery.sizeOf(context).width - offset.dx,   // distance from right edge
    MediaQuery.sizeOf(context).height - offset.dy,  // distance from bottom edge
  ),
  items: [/* ... */],
);
```
This code converts the user's tap coordinates into a format that Flutter's overlay system understands. It defines an anchor point where the popup menu should appear.

---
#### What is RelativeRect?
RelativeRect does not define a rectangle using width and height. Instead, it defines a rectangle by specifying the **distance** **from** **all** **four** **edges** of a reference frame (usually the screen or an overlay container):
| Parameter | Meaning |
|--------|----------|
| **left** |Distance from the left edge |
| **right** |Distance from the right edge|
| **top** |Distance from the top edge|
| **bottom** |Distance from the bottom edge|

---
When all four values point to the exact same location, they create a zero-sized anchor rectangle. This is enough for Flutter to know exactly where to attach the menu.

`العرض = width - dx - (width - dx) = 0`

`الطول = height - dy - (height - dy) = 0`

---
####  Numerical Example
Assume a device screen size: `390 × 844`
User long-presses at: `(x: 100, y: 300)`
| Parameter | Calculation |Result|
|--------|----------|----------|
|left|offset.dx|100|
|top|offset.dy|300|
|right|390-100|290|
|bottom|844-300|544|

---
#### Real-World Analogy
Imagine asking someone to place a cup on a rectangular table:
- If we say: "Place it 10cm from the north edge and 5cm from the west edge" → They know the spot, but won't know if the table edge is close by.
- If you say: "Place it so it's 10cm from north, 5cm from west, 20cm from south, and 15cm from east" → They know the exact position relative to all boundaries, and can decide whether to adjust it so it doesn't fall off.

---
#### cleaner syntax alternative :
```dart
RelativeRect.fromSize(Rect.fromLTWH(offset.dx, offset.dy, 0, 0), MediaQuery.sizeOf(context))
```

---
in `lib/home/widgets/audio_recorder_view.dart`
## what is `RepositoryProvider<T>`?
```dart
class AudioRecorderView extends StatelessWidget {
  const AudioRecorderView({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<AudioRecorderController>(
      //todo : check this
      create: (context) => AudioRecorderController(
        audioRecorderFileHelper: AudioRecorderFileHelper(),
      ),
      child: _AudioRecorderViewBody(),
    );
  }
}
```
#### Core Concept: DI ≠ State Management :

| concept | what is solvees | Examples |
|-------|-------|-------|
|Dependency Injection (DI)|"Where do I get this service/repository"|RepositoryProvider, get_it, injectable|
|State Management|"How does the UI react when data changes?"|BLoC, ChangeNotifierProvider, Riverpod, StateProvider|
> DI delivers tools. State Management tracks changes. They are complementary, not interchangeable.
---
#### `RepositoryProvider<T>` (Scoped DI):
- Purpose :
Inject business logic, repositories, or services into a specific part of the widget tree.
- Key Characteristics:

| Feature | Detail |
|-----|-----|
|Scope|Widget subtree (from injection point downward)|
|Rebuilds UI?|❌ No|
|Access|context.read<T>() or RepositoryProvider.of<T>(context)|
|Lifecycle|`create` → runs once , `dispose` → auto-called when removed|
|Package|provider (semantically identical to Provider<T>, but clearer intent)|
- Usage Example:
```dart
RepositoryProvider<AudioRepository>(
  create: (_) => AudioRepositoryImpl(fileHelper: LocalFileHelper()),
  dispose: (_, repo) => repo.dispose(),
  child: AudioRecorderScreen(),
)

// In child widget:
final repo = context.read<AudioRepository>();
await repo.startRecording();
```
- Best For:
API clients, DB helpers, hardware controllers .
Use cases, mappers, formatters .
Screen-scoped services (e.g., per-project or per-user repos).
---
#### `get_it` (Global Service Locator):
- Purpose :
App-wide Dependency Injection without BuildContext.
- Key Characteristics:

| Feature | Detail |
|-----|-----|
|Scope|🌍 Global (singleton by default)|
|Rebuilds UI?|❌ No|
|Access|getIt<AudioRepository>() (no context needed)|
|Lifecycle|Manual (registerSingleton, reset(), unregister())|
|Best For|Centralized setup, decoupled architecture, large apps|
-  Example:
```dart
// setup.dart
final getIt = GetIt.instance;
getIt.registerSingleton<AudioRepository>(AudioRepositoryImpl());

// Anywhere in app:
final repo = getIt<AudioRepository>();
await repo.startRecording();
```
----
#### How They Work Together (Real Architectures):
##### Pattern 1: our Stack (get_it + BLoC):
```dart
// Global DI
getIt.registerSingleton<AudioRepository>(AudioRepositoryImpl());

// State Management
BlocProvider(
  create: (_) => AudioBloc(getIt<AudioRepository>())..add(LoadRecordings()),
  child: AudioScreen(),
)
```
- Pros: Context-free access, centralized setup, highly testable
- Note: Global scope means same instance everywhere (usually desired)
##### Pattern 2: Scoped Alternative (RepositoryProvider + BLoC):
```dart
RepositoryProvider<AudioRepository>(
  create: (_) => AudioRepositoryImpl(),
  child: BlocProvider(
    create: (context) => AudioBloc(context.read<AudioRepository>())..add(LoadRecordings()),
    child: AudioScreen(),
  ),
)
```
- Pros: Auto-dispose, tree-scoped, Flutter-native
- Note: Requires BuildContext, scoped to widget subtree
##### Pattern 3: Simple Apps (ChangeNotifierProvider):
```dart
ChangeNotifierProvider<ThemeNotifier>(
  create: (_) => ThemeNotifier(),
  child: MyApp(),
)
```
#### Decision Guide: What to Use When?
- Need to inject a service/repository?
  - Global / app-wide? →  get_it
  - Screen / subtree scoped? → 📦 RepositoryProvider

- Need to manage UI state?
  - Simple flags, themes, local data? → 🔄 ChangeNotifierProvider
  - Complex flows, events, testing, scaling? → 🏗️ BLoC / Cubit

- Already using BLoC + get_it?
  - ✅ Keep it. It's production-grade, widely adopted, and perfectly valid.
----
### When Does `context` Become Available?
`context` is available in `initState()` because by the time `initState` runs, our `State` object is already attached to the widget tree.
The `State` class has a `context` getter that becomes valid as soon as the widget is inserted into the tree , which happens before initState is called.
#### Visual Lifecycle: When Does context Become Available?
```
Widget created
   │
   ▼
State object created
   │
   ▼
Widget inserted into tree → ✅ context is now valid
   │
   ▼
initState() called → ✅ we can use context.read<T>() here
   │
   ▼
build() called → ✅ we can use context.watch<T>() here too
```
#### But What we CAN vs CANNOT Do?
|Method|Works in `initState`?|Why?|
|----|----|----|
|`context.read<T>()`|✅ Yes|Just reads the value, no subscription|
|`RepositoryProvider.of<T>(context)`|✅ Yes|Same as above|
|`context.watch<T>()`|❌ No|Tries to subscribe to rebuilds → widget not ready yet|
|`context.select<T, R>()`|❌ No|Same reason as watch|
|`BuildContext-dependent widgets (e.g., Theme.of, MediaQuery)`|✅ Yes|These are safe|

#### Example That Will Crash:
```dart
@override
void initState() {
  super.initState();

  // 🚫 This will throw an error
  final theme = context.watch<ThemeNotifier>();
}
```
####
```dart
@override
void initState() {
  super.initState();

  // ✅ This is safe!
  final controller = context.read<AudioRecorderController>();
  controller.startRecording();
}
```
#### Why Does `context.read<T>()` Work in `initState`?
- Because `read` is passive:
  - It just fetches the value from the provider tree
  - It does **NOT** register our widget as a listener
  - Therefore, no rebuild subscription → safe to call early
- Whereas `watch` is active:
  - It fetches the value **AND** subscribes to changes
  - If the value changes, your widget rebuilds
  - But in `initState`, the widget isn't fully mounted yet → Flutter throws an error to prevent bugs

---
```
Do WE need the widget to rebuild when this value changes?
│
├─ NO → Use context.read<T>()
│   ├─ Safe in initState(), dispose(), callbacks
│   ├─ Use for: one-time setup, event handlers, non-reactive data
│
└─ YES → Use context.watch<T>()
    ├─ Only safe in build() (or methods called from build)
    ├─ Use for: UI that must update when data changes
```
|Feature|`context.read<T>()`|`context.watch<T>()`|
|----|----|----|
|Type|Passive (fetch only)|Active (fetch + subscribe)|
|Rebuilds on change?|❌ No|✅ Yes|
|Safe in `initState`?|✅ Yes|❌ No|
|Safe in `build`?|✅ Yes|✅ Yes|
|Safe in callbacks?|✅ Yes|❌ No (use read instead)|
|Use for|Setup, event handlers, one-time reads|UI that reacts to data changes|

----
##### 💡 Tip: The "Read in Callbacks" Rule :
Even in `build()`, if WE're inside a callback (like onPressed),WE use read, not watch:
``` dart
// ✅ Correct:
ElevatedButton(
  onPressed: () {
    // Use read in callbacks
    context.read<AudioRecorderController>().stop();
  },
  child: Text('Stop'),
)

// ❌ Wrong (and unnecessary):
ElevatedButton(
  onPressed: () {
    // Don't watch in callbacks - you're not building UI here!
    context.watch<AudioRecorderController>().stop();
  },
  child: Text('Stop'),
)
```
Why? Callbacks execute after build, and we don't need to subscribe to rebuilds inside an event handler.

- read = "Give me the value now" (safe anywhere)
- watch = "Give me the value AND notify me of changes" (only in build)
----
#### About `dispose()` and Why we Can't Use `context.read` There ?
we commented this out:
```dart
// @override
// void deactivate() {
//   context.read<AudioRecorderController>().dispose();
//   super.deactivate();
// }
```
and we're using:
```dart
@override
void dispose() {
  _audioRecorderController.dispose(); // ✅ Correct!
  super.dispose();
}
```
Why is this the right approach?
|Method|Can use `context`?|Why?|
|----|----|----|
|`dispose()`|❌ No (not recommended)|Widget is being removed; `context` may be invalid|
|`deactivate()`|⚠️ Risky|Called **during** removal; context might still work but it's fragile|

Best Practice:
to Store the reference in initState, then use that reference in dispose:
```dart
late final AudioRecorderController _audioRecorderController;

@override
void initState() {
  super.initState();
  _audioRecorderController = context.read<AudioRecorderController>();
}

@override
void dispose() {
  _audioRecorderController.dispose(); // ✅ Use stored reference
  super.dispose();
}
```
This avoids relying on `context` during teardown, which is safer and more predictable.

----
### when we use `Stream` ?
Use Stream when the data is **constantly** **changing** and we need an interface that refreshes **automatically**.

---
#### in this code :
```dart
class _TimerText extends StatelessWidget {
  const _TimerText();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsGeometry.all(16),
      child: StreamBuilder(
        initialData: 0,
        stream: context.read<AudioRecorderController>().recordDurationStream,
        builder: (context, snapshot) {
          final durationInSec = snapshot.data ?? 0;
          final int minutes = durationInSec ~/ 60;
          final int seconds = durationInSec % 60;
          return Text(
            '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
            style: AppTextStyles.medium(color: AppColors.background),
          );
        },
      ),
    );
  }
}
```
we relied on  `initialData: 0` and `?? 0` to avoid dealing with all cases(`snapshot.hasData`, `snapshot.connectionState == ConnectionState.waiting`, `snapshot.hasError`,`!snapshot.hasData`), and this is excellent for **simple** applications.

---
### What actually happens when we call `sort`? How does the code decide who comes first?
```dart
voiceNotes.sort((a, b) => b.createAt.compareTo(a.createAt));
```
##### How `sort` Works Internally (The Algorithm)?
```
1️⃣ Dart takes the list: [📝10:00, 📝15:00, 📝12:00]

2️⃣ Picks an efficient sorting algorithm (typically: TimSort - hybrid of Merge Sort + Insertion Sort)

3️⃣ Starts comparing elements pairwise using our comparator function:

   ┌─ First comparison: (10:00, 15:00)
   │  ├─ Calls: 15:00.compareTo(10:00)
   │  ├─ Returns: -1 (because 15:00 > 10:00, and b is first)
   │  └─ Decision: 15:00 should come before 10:00 ✅>(15:00,10:00,12:00)
   │
   ├─ Second comparison: (10:00, 12:00)
   │  ├─ Calls: 12:00.compareTo(10:00)
   │  ├─ Returns: -1
   │  └─ Decision: 12:00 should come before 10:00 ✅>(15:00,12:00,10:00)
   │
   └─ Third comparison: (15:00, 12:00)
      ├─ Calls: 15:00.compareTo(12:00)
      ├─ Returns: -1
      └─ Decision: 15:00 stays at front ✅

4️⃣ Rearranges pointers in memory (In-place sort - no new list created)

5️⃣ Final result: [📝15:00, 📝12:00, 📝10:00]
```
##### what happens in memory (simplified):
```
Before sorting:
[0] → 📝10:00
[1] → 📝15:00
[2] → 📝12:00

During sorting (swapping pointers):
[0] ↔ [1]  // 15:00 moves to front
[1] ↔ [2]  // 12:00 moves to second position

After sorting:
[0] → 📝15:00  ← Newest first
[1] → 📝12:00
[2] → 📝10:00  ← Oldest last
```
##### How `compartTo` actually works :
```
// Mathematical signature:
// this.compareTo(other) → returns int

// Rules:
if (this < other)   → return -1  // "I'm smaller, take me first for ascending"
if (this == other)  → return  0  // "Equal, no order change"
if (this > other)   → return +1  // "I'm larger, take other first for ascending"
```
##### Applied to DateTime:
```
DateTime a = DateTime(2024, 4, 17, 10, 0);  // 10:00 AM
DateTime b = DateTime(2024, 4, 17, 15, 0);  // 3:00 PM

// Case A: Want oldest first (Ascending)
a.compareTo(b)
// Question: "Am I (10:00) **smaller** than (15:00)?"
// Answer: Yes → Return -1
// Interpretation for sort: "a should come before b" ✅

// Case B: Want newest first (Descending)
b.compareTo(a)
// Question: "Am I (15:00) **smaller** than (10:00)?"
// Answer: No, I'm larger → Return +1... wait!
// Actually: 15:00 > 10:00, so 15:00.compareTo(10:00) = +1?
// ❌ Common mistake! Let me clarify:

// Correct:
// 15:00.compareTo(10:00) = +1  (because 15:00 is greater)
// But in sort: if result is positive (+1) → "the second argument (a) should come first"
// So: +1 means "put a (10:00) after b (15:00)" → b stays at front ✅
```
>in sort: if result is positive (+1) → "the second argument should come first"
💡 Golden Rule:
sort always prefers the element that represents the **smaller** value according to compareTo, and places it first in ascending order.
So when we write b.compareTo(a), you invert the logic: we make sort behave as if "larger is smaller", producing descending order!
####
```
// Default comparison
a.compareTo(b)
```

3 Cases:

If a > b
→ result: (> 0)
→ a comes after b → (b then a) ((we will need to swap it ))

If a == b
→ result: 0
→ no change

If a < b
→ result: (< 0)
→ a comes before b → (a then b)

---
Important:
compareTo ❌ does NOT swap
sort ✅ performs the swap based on the result

----
### ملخص مفهوم الـ Pagination (ترقيم الصفحات)
الـ Pagination = تقنية تقسيم البيانات الكبيرة إلى صفحات صغيرة (10، 20، 50 عنصر) بدلاً من تحميلها كلها دفعة واحدة.
#### المعادلات الأساسية:
```dart
// عدد العناصر المتخطاة
skip = (page - 1) * limit

// عدد العناصر المطلوب جلبها
take = limit  // ← ثابت دائماً
```
|المتغير|المعنى|
|-----|-----|
|page|رقم الصفحة الحالية (يبدأ من 1)|
|limit|عدد العناصر في كل صفحة (مثلاً 10)|
|skip|كم عنصر نتخطاه قبل الصفحة الحالية|
|take|كم عنصر نجيبه في الصفحة الحالية|
#### نوعان من الـ Pagination:
1. بيانات محلية (Local Files / List) :
   - الشغل كله على الـ Frontend
   - نستخدم: .skip() و .take() في Dart
   - مثال: ملفات الموبايل، قائمة محلية
2. بيانات من سيرفر (API / Backend):
   - الشغل شراكة بين Frontend + Backend
   - الـ Frontend يرسل: ?page=2&limit=10
   - الـ Backend يرجع: 10 عناصر فقط + بيانات وصفية (meta)
   - مثال: جلب تسجيلات من سحابة، منتجات من متجر إلكتروني
----
### HomaPage Lifecycle :
![HomePage Lifecycle Diagram](assets/homepage_lifecycle.png)

---
### Local Authentication :
```dart
// MainActivity.kt
import io.flutter.embedding.android.FlutterActivity  // ← النشاط الكلاسيكي

class MainActivity: FlutterActivity() {
    // ...
}
```

```dart
// MainActivity.kt
import io.flutter.embedding.android.FlutterFragmentActivity  // ← النشاط الحديث

class MainActivity: FlutterFragmentActivity() {  // ← ورثنا من الكلاس الجديد
    // ...
}
```

#### ليه الـ local_auth يطلب FlutterFragmentActivity بدلاً من FlutterActivity؟
شو الفرق بين Activity و FragmentActivity؟
في عالم الأندرويد، الـ Activity هي "شاشة" أو "نافذة" في التطبيق. لكن مع تطور النظام، ظهرت الحاجة لشيء أكثر مرونة.

|النوع|الوصف|الميزة الرئيسية|
|-----|----|----|
|Activity|النافذة الكلاسيكية|بسيطة، لكن محدودة المرونة في إدارة الأجزاء الداخلية|
|FragmentActivity|Activity تدعم الـ Fragments|تسمح بتركيب "قطع" (Fragments) ديناميكية داخل الشاشة، وتدعم مكتبات حديثة مثل Jetpack|

----
> الـ Fragment = "جزء من شاشة" يمكن إضافة/إزالة/استبدال ديناميكياً دون إعادة بناء الشاشة كاملة.
----
ليه local_auth يحتاج FragmentActivity بالتحديد؟
مكتبة local_auth مسؤولة عن إظهار نافذة البصمة/وجه/البين (Biometric Prompt) للتحقق من هوية المستخدم.

🤔 المشكلة التقنية:
نافذة الـ Biometric Prompt في الأندرويد الحديث تُعرض كـ DialogFragment (نوع خاص من الـ Fragments).

الخلاصة: بدون FragmentActivity، مكتبة local_auth ما تقدر تعرض نافذة البصمة لأن النظام ما بيسمح لها تستخدم الـ DialogFragment المطلوب

---
>⚠️ نحن لاننشئ نظام تحقق خاص بنا
النظام (Android / iOS) هو الذي يقوم بالتحقق

---
#### الفكرة الأساسية :

التطبيق > يطلب التحقق

النظام > يتحقق من المستخدم

التطبيق > يستلم النتيجة (نجاح / فشل)

---
#### الحالات المدعومة:
|الحالة|النتيجة|
|---------|-----|
|الجهاز فيه بصمة|يستخدم البصمة|
|لا يوجد بصمة|يستخدم PIN أو كلمة مرور الجهاز|
|الجهاز لا يدعم|لا يمكن التحقق|