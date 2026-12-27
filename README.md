# TAU-CSC 307 — Flutter Apps

Student: **KADIRI Darasimi**  
Matric number: **24/10msc051**  
Department: Computer Science · 300 Level  
GitHub: [FATEHRKD](https://github.com/FATEHRKD)

Flutter: **3.41.7 stable**, Dart **3.11.5** (installed SDK).

The Student Digital ID & Profile Card app lives in `app1_profile_card/`.

## App 3 — Personal Expense & Budget Tracker

App 3 lives in `app3_expense_tracker/` and uses Flutter 3.41.7 / Dart 3.11.5.
Apps 1 and 2 are unchanged.

```powershell
cd app3_expense_tracker
flutter pub get
flutter run -d chrome
```

The home screen shows total income, expenses and remaining balance in Naira.
Tap **+** to open the separate Add Transaction screen, enter a title and amount,
select Income/Expense and Food/Transport/Data/Other, and choose a date. Save
returns the transaction to the home screen. The back button cancels the form.

Use either or both filters to narrow the transaction list. The totals always
include all transactions. Entries are displayed newest-added first. Swipe left
to delete an entry and tap **Undo** in the SnackBar to restore it. Undo is
available for the most recent deletion for six seconds, including with filters
active. Entries are kept in memory for this session and reset when the app closes.

Amounts must be positive, numeric and below ₦10,000,000,000, with up to two
decimal places (no commas). Blank titles and invalid amounts show form errors.

The code is split into small parts:

- `lib/models/transaction.dart` defines a transaction, its type and its category.
- `lib/logic/money.dart` validates amounts, stores them as integer kobo to avoid
  rounding errors, and formats Naira with thousands separators.
- `lib/logic/transaction_ledger.dart` owns the list, calculates totals, combines
  filters, and restores deleted entries to their original positions.
- `lib/screens/home_screen.dart` uses `ListView.builder` and `Dismissible` for
  the scrollable list. Deleting updates the ledger and shows the Undo SnackBar.
- `lib/screens/add_transaction_screen.dart` uses controllers and a form for
  input, plus `showDatePicker`. `Navigator.push` opens it and `pop` returns the
  validated transaction. Controllers are disposed when the screen closes.
- `lib/widgets/` contains the reusable balance summary and transaction card.

### App 3 screenshots

These are real Chrome captures of the compiled app. The capture script enters
three example transactions through the actual form controls; no demo data is
preloaded in the app. Home is 430×1300; Add Transaction is 430×900.

| Home | Add Transaction |
| --- | --- |
| [Home screenshot](app3_expense_tracker/screenshots/home.png) | [Add Transaction screenshot](app3_expense_tracker/screenshots/add_transaction.png) |
| ![Income, spending and balance](app3_expense_tracker/screenshots/home.png) | ![Transaction form with Naira amount and date](app3_expense_tracker/screenshots/add_transaction.png) |

From `app3_expense_tracker/`, validate and recapture with:

```powershell
dart format lib test tool
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
dart run tool/capture_screenshots.dart
```

There are 12 unit/widget tests for exact totals, negative balances, combined
filters, delete/undo and ordering, input validation, navigation/date selection,
280px/320px/desktop layouts, and 2× text scaling. Flutter's default `.gitignore`
is retained; generated `build/` and `.dart_tool/` folders are not committed.

Because of the installed SDK's file-lock issue, validation used the same-version
temporary SDK at `$env:TEMP\app3-flutter-sdk\flutter`. If normal Flutter commands
fail on this machine, this PowerShell fallback runs App 3 from its folder:

```powershell
$env:FLUTTER_ROOT = "$env:TEMP\app3-flutter-sdk\flutter"
& "$env:FLUTTER_ROOT\bin\cache\dart-sdk\bin\dart.exe" "$env:FLUTTER_ROOT\bin\cache\flutter_tools.snapshot" --no-version-check run -d chrome
```

## App 2 — Smart Unit & CGPA Calculator

App 2 lives in `app2_unit_converter/` and uses Flutter 3.41.7 / Dart 3.11.5.
The two `TabBar` tabs provide:

- **Unit Converter:** °C ↔ °F, m/ft/cm, kg ↔ lb, including conversion between the
  same units. Temperature can be negative or zero; length and weight must be
  greater than zero. Empty, invalid and nonfinite numbers show validation errors.
- **CGPA:** add a course name/code, positive whole credit units and grade A–F.
  The credit-weighted average updates immediately when adding or deleting a course.
  Use one semester's courses for GPA or all completed semesters for CGPA.
  A=5, B=4, C=3, D=2, E=1, F=0. The result is rounded to two decimal places.

Both tabs retain their state while switching. Entries reset when the app restarts.
Credit units above 1,000,000 are rejected as out of range.

From the repository root:

```powershell
cd app2_unit_converter
flutter pub get
flutter run -d chrome
```

`lib/main.dart` sets up the theme and tabs. Each file in `lib/screens/` is a
`StatefulWidget`: controllers read the input, validators check it, and `setState`
updates the result. The screens dispose their controllers and keep their state
when changing tabs. `lib/logic/unit_converter.dart` converts using standard
factors, while `lib/logic/gpa_calculator.dart` calculates
`sum(credits × grade points) / sum(credits)`. `lib/models/course.dart` defines a
course and the six grades. Scrollable, width-constrained forms adapt to phones
and larger screens.

### App 2 screenshots

These are real captures of the compiled web app running in headless Chrome at
430×1300. The capture tool enters values, clicks Convert, switches tabs, and
adds the example courses using the actual controls.

| Unit Converter | CGPA Calculator |
| --- | --- |
| [Converter screenshot](app2_unit_converter/screenshots/unit_converter.png) | [CGPA screenshot](app2_unit_converter/screenshots/cgpa.png) |
| ![25°C converts to 77°F](app2_unit_converter/screenshots/unit_converter.png) | ![3 credits at A and 2 at C yield 4.20](app2_unit_converter/screenshots/cgpa.png) |

From `app2_unit_converter/`, validate and recapture with:

```powershell
dart format lib test tool
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
dart run tool/capture_screenshots.dart
```

There are 12 tests covering conversion factors and round trips, credit-weighted
averages and failing grades, input validation, adding/removing courses, retained
tab state, 280px/320px/desktop layouts and enlarged text. Flutter's default
`.gitignore` is unchanged; `build/` and `.dart_tool/` are excluded from commits.
App 1's files are unchanged.

The SDK file-lock workaround described below also applies to App 2. Its working
temporary SDK copy is `$env:TEMP\app2-flutter-sdk\flutter`. If needed, from App 2:

```powershell
$env:FLUTTER_ROOT = "$env:TEMP\app2-flutter-sdk\flutter"
& "$env:FLUTTER_ROOT\bin\cache\dart-sdk\bin\dart.exe" "$env:FLUTTER_ROOT\bin\cache\flutter_tools.snapshot" --no-version-check run -d chrome
```

## Run App 1

From this repository:

```powershell
cd app1_profile_card
flutter pub get
flutter run -d chrome
```

For an Android emulator or connected phone, run `flutter devices`, then
`flutter run -d <device-id>`. Tap the moon/sun button to change the theme.
The app starts in light mode; the selection lasts for the current session.

## Student details and code

Edit **`app1_profile_card/lib/data/student_profile.dart`** to update the supplied
biography, email, phone and avatar asset path.
The GitHub contact displays the supplied username and selectable profile URL.

- `lib/main.dart` starts the app and holds the light/dark selection. Tapping the
  theme button calls `setState`, which rebuilds `MaterialApp` with the new mode.
- `lib/theme/app_theme.dart` defines matching light and dark `ThemeData`.
- `lib/screens/profile_screen.dart` lays out the identity, biography and contacts
  inside a `Scaffold`. `SingleChildScrollView` lets smaller screens scroll,
  `ConstrainedBox` limits desktop width, and `Wrap` lets department/level badges
  move onto another line. `CircleAvatar` displays `assets/profile.png`.
- `lib/widgets/contact_tile.dart` reuses a styled `Card` and `ListTile` for contacts.
- `test/widget_test.dart` checks identity, photo and contacts, both toggle directions,
  scrolling at 280×480, 320×568 and 1024×768 in both themes, and 2× text scaling.

## Screenshots

These are real captures of the compiled Flutter web app running in headless
Chrome at 430×1500. The capture tool clicks the actual theme button for dark mode.
They are not mockups or generated images.

| Light | Dark |
| --- | --- |
| [Light screenshot](app1_profile_card/screenshots/light.png) | [Dark screenshot](app1_profile_card/screenshots/dark.png) |
| ![Light profile](app1_profile_card/screenshots/light.png) | ![Dark profile](app1_profile_card/screenshots/dark.png) |

To recapture from `app1_profile_card/`:

```powershell
flutter build web --no-web-resources-cdn
dart run tool/capture_screenshots.dart
```

The tool uses the default Windows Chrome installation. Set `CHROME_EXECUTABLE`
to another Chrome executable when needed. It serves only on loopback and closes
its browser and server after capture.

## Validation

From `app1_profile_card/`:

```powershell
dart format lib test tool
flutter analyze
flutter test
```

Flutter's generated `.gitignore` is retained unchanged. `build/` and `.dart_tool/`
are ignored. The work is committed locally; no GitHub repository was created
and nothing was pushed.

### Local SDK note

The installed SDK had missing executables and a locked `dartaotruntime.exe`.
Missing tools were restored from the existing Flutter 3.41.7 archive. Validation
and browser builds used an isolated SDK copy under
`$env:TEMP\profile-flutter-verified\flutter`, with the same Flutter/Dart versions.
If the original SDK still reports a file-lock error, this PowerShell fallback
runs the copied Flutter tool (from `app1_profile_card/`):

```powershell
$env:FLUTTER_ROOT = "$env:TEMP\profile-flutter-verified\flutter"
& "$env:FLUTTER_ROOT\bin\cache\dart-sdk\bin\dart.exe" "$env:FLUTTER_ROOT\bin\cache\flutter_tools.snapshot" --no-version-check run -d chrome
```

`--no-version-check` avoids the installed SDK's stalled update check. This is a
machine-specific workaround; the app itself uses ordinary Flutter commands.
