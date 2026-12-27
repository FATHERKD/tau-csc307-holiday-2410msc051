# Smart Unit & CGPA Calculator

TAU-CSC 307 App 2 — **KADIRI Darasimi**, **24/10msc051**.

See the [repository README](../README.md#app-2--smart-unit--cgpa-calculator)
for the code explanation, real screenshots, validation and SDK workaround.

```sh
flutter pub get
flutter run -d chrome
```

Convert temperature, length or weight in the first tab. In the second tab,
enter courses with positive whole credit units and grades A–F. Add/remove
courses to update the average. Enter one semester for GPA or all semesters
for CGPA. Data lasts for the current session, including while switching tabs.

```sh
dart format lib test tool
flutter analyze
flutter test
```

To capture real Chrome screenshots:

```sh
flutter build web --no-web-resources-cdn
dart run tool/capture_screenshots.dart
```

Set `CHROME_EXECUTABLE` if Chrome is not in the default Windows installation
path. The capture uses the actual form controls to calculate a conversion and
add two demonstration courses. Example data is not preloaded in the app.
