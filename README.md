# TAU-CSC 307 — App 1

Student: **KADIRI Darasimi**  
Matric number: **24/10msc051**  
Department: Computer Science · 300 Level  
GitHub: [FATEHRKD](https://github.com/FATEHRKD)

Flutter: **3.41.7 stable**, Dart **3.11.5** (installed SDK).

The Student Digital ID & Profile Card app lives in `app1_profile_card/`.

## Run the app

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
