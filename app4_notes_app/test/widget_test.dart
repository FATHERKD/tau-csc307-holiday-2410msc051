import 'dart:async';
import 'package:app4_notes_app/data/notes_repository.dart';
import 'package:app4_notes_app/main.dart';
import 'package:app4_notes_app/models/note.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DelayedRepository extends NotesRepository {
  final result = Completer<List<Note>>();
  @override
  Future<List<Note>> load() => result.future;
}

class RetryRepository extends NotesRepository {
  bool fail = true;
  @override
  Future<List<Note>> load() async {
    if (fail) throw const FormatException('Bad JSON');
    return [];
  }
}

class FailedSaveRepository extends NotesRepository {
  @override
  Future<void> save(List<Note> notes) async => throw StateError('Write failed');
}

Future<void> tap(WidgetTester tester, Finder target) async {
  await tester.pumpAndSettle();
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> create(WidgetTester tester, String title, String body) async {
  await tap(tester, find.byKey(const Key('new-note')));
  await tester.enterText(find.byKey(const Key('note-title')), title);
  await tester.enterText(find.byKey(const Key('note-body')), body);
  await tap(tester, find.byKey(const Key('save-note')));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('loading, failure, retry and empty states are visible', (
    tester,
  ) async {
    final delayed = DelayedRepository();
    await tester.pumpWidget(OfflineNotesApp(repository: delayed));
    expect(find.byKey(const Key('loading-notes')), findsOneWidget);
    expect(
      tester
          .widget<FloatingActionButton>(find.byKey(const Key('new-note')))
          .onPressed,
      isNull,
    );
    delayed.result.complete([]);
    await tester.pumpAndSettle();
    expect(
      find.text('No notes yet. Tap + to capture a thought or task.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    final retry = RetryRepository();
    await tester.pumpWidget(OfflineNotesApp(repository: retry));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not load notes.'), findsOneWidget);
    retry.fail = false;
    await tap(tester, find.byKey(const Key('retry-load')));
    expect(
      find.text('No notes yet. Tap + to capture a thought or task.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'create, read, edit, pin, complete, live search and delete persist',
    (tester) async {
      await tester.pumpWidget(const OfflineNotesApp());
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const Key('new-note')));
      await tap(tester, find.byKey(const Key('save-note')));
      expect(find.text('Enter a title.'), findsOneWidget);
      expect(find.text('Enter some details.'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('note-title')), 'Study plan');
      await tester.enterText(
        find.byKey(const Key('note-body')),
        'Review local storage',
      );
      await tap(tester, find.byKey(const Key('note-kind')));
      await tester.tap(find.text('Task').last);
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const Key('note-pinned')));
      await tap(tester, find.byKey(const Key('save-note')));
      expect(find.text('Study plan'), findsOneWidget);
      expect(find.text('Pinned'), findsOneWidget);
      await tap(tester, find.byTooltip('Mark Study plan complete'));
      expect(find.text('Completed'), findsOneWidget);
      await tap(tester, find.text('Study plan'));
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('note-body')))
            .controller!
            .text,
        'Review local storage',
      );
      await tester.enterText(
        find.byKey(const Key('note-title')),
        'Review Flutter',
      );
      await tester.enterText(
        find.byKey(const Key('note-body')),
        'Updated database revision',
      );
      await tap(tester, find.byKey(const Key('save-note')));
      await tester.enterText(find.byKey(const Key('search-notes')), 'DATABASE');
      await tester.pumpAndSettle();
      expect(find.text('Review Flutter'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('search-notes')), 'missing');
      await tester.pumpAndSettle();
      expect(
        find.text('No matching notes. Try another search.'),
        findsOneWidget,
      );
      await tap(tester, find.byTooltip('Clear search'));
      // Recreate the entire UI and repository, as happens on an app restart.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(const OfflineNotesApp());
      await tester.pumpAndSettle();
      expect(find.text('Review Flutter'), findsOneWidget);
      expect(find.text('Pinned'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      await tap(tester, find.byTooltip('Delete Review Flutter'));
      await tap(tester, find.text('Cancel'));
      expect(find.text('Review Flutter'), findsOneWidget);
      await tap(tester, find.byTooltip('Delete Review Flutter'));
      await tap(tester, find.byKey(const Key('confirm-delete')));
      expect(
        find.text('No notes yet. Tap + to capture a thought or task.'),
        findsOneWidget,
      );
      expect(await NotesRepository().load(), isEmpty);
    },
  );

  testWidgets('failed save keeps the editor draft for retry', (tester) async {
    await tester.pumpWidget(
      OfflineNotesApp(repository: FailedSaveRepository()),
    );
    await tester.pumpAndSettle();
    await create(tester, 'Keep this draft', 'Do not discard my writing');
    expect(find.textContaining('Could not save.'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('note-body')))
          .controller!
          .text,
      'Do not discard my writing',
    );
    expect(await NotesRepository().load(), isEmpty);
  });

  for (final size in [
    const Size(280, 480),
    const Size(320, 568),
    const Size(1024, 768),
  ]) {
    testWidgets('home and editor fit $size without overflow', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const OfflineNotesApp());
      await tester.pumpAndSettle();
      await create(
        tester,
        'A long title that wraps across the available screen',
        'A long body\n' * 20,
      );
      expect(
        find.byTooltip(
          'Delete A long title that wraps across the available screen',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('enlarged text fits the editor and cards', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const OfflineNotesApp());
    await tester.pumpAndSettle();
    await create(tester, 'Read lecture notes', 'Prepare for the next class');
    await tester.scrollUntilVisible(
      find.text('Read lecture notes'),
      150,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('notes-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Read lecture notes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
