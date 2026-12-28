# Offline Notes & Task Manager

TAU-CSC 307 App 4 — **KADIRI Darasimi**, **24/10msc051**.

See the [repository README](../README.md#app-4--offline-notes--task-manager)
for the code explanation, real screenshots, storage details and SDK workaround.

```sh
flutter pub get
flutter run -d web-server --web-port=8084
```

Open the displayed URL in the same browser profile each time. Notes persist
through reloads/restarts at the same origin. Native app data persists on-device.

Create notes/tasks with +, tap cards to read/edit, use the pin/completion icons,
and confirm deletion when needed. Search matches title or body in real time.
Both title and body are required. Back cancels edits; Save persists a JSON list
using `shared_preferences`. Corrupt data is preserved for recovery rather than
being overwritten. Failed saves keep the draft for retry.

```sh
dart format lib test tool
flutter analyze
flutter test
```

Capture the real Chrome app:

```sh
flutter build web --no-web-resources-cdn
dart run tool/capture_screenshots.dart
```

Set `CHROME_EXECUTABLE` for another Chrome installation. The capture tool
creates examples through the UI, reloads the page, and opens a saved note.
It uses an isolated temporary browser profile; your own browser notes are
unaffected. No examples are preloaded in the app.
