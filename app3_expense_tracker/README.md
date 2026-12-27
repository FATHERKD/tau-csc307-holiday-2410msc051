# Personal Expense & Budget Tracker

TAU-CSC 307 App 3 — **KADIRI Darasimi**, **24/10msc051**.

See the [repository README](../README.md#app-3--personal-expense--budget-tracker)
for the code explanation, real screenshots and local SDK workaround.

```sh
flutter pub get
flutter run -d chrome
```

Tap + to add income or expenses. Choose a category and date, then save.
The home screen totals all entries and lets you combine category/type filters.
Swipe left to delete; tap Undo in the SnackBar within six seconds to restore
the latest deletion. Entries last for the current session only.

```sh
dart format lib test tool
flutter analyze
flutter test
```

Capture the running app in Chrome:

```sh
flutter build web --no-web-resources-cdn
dart run tool/capture_screenshots.dart
```

Set `CHROME_EXECUTABLE` if Chrome is not in the default Windows installation
path. The script uses the actual form to add example transactions before
capturing the home screen and a separate, unsaved add form.
