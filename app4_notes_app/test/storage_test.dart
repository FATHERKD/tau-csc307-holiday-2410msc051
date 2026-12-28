import 'dart:convert';
import 'package:app4_notes_app/controllers/notes_controller.dart';
import 'package:app4_notes_app/data/notes_repository.dart';
import 'package:app4_notes_app/models/note.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FailingRepository extends NotesRepository {
  @override
  Future<void> save(List<Note> notes) async =>
      throw StateError('Storage unavailable');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'JSON round trip preserves content, both timestamps, kind and statuses',
    () {
      final note = Note(
        id: 'one',
        title: 'Study 🚀',
        body: 'Line one\nLine two',
        createdAt: DateTime.utc(2026, 12, 28),
        updatedAt: DateTime.utc(2026, 12, 29),
        kind: NoteKind.task,
        completed: true,
        pinned: true,
      );
      final decoded = Note.fromJson(
        jsonDecode(jsonEncode(note.toJson())) as Map<String, dynamic>,
      );
      expect(decoded.toJson(), note.toJson());
      final malformed = {...note.toJson(), 'pinned': 'yes'};
      expect(() => Note.fromJson(malformed), throwsFormatException);
    },
  );

  test('CRUD and a fresh controller reload the JSON-encoded list', () async {
    final controller = NotesController(NotesRepository());
    addTearDown(controller.dispose);
    await controller.load();
    await controller.create(
      const NoteDraft(
        title: 'Lecture',
        body: 'Revise Flutter',
        kind: NoteKind.task,
      ),
    );
    final id = controller.notes.single.id;
    final created = controller.notes.single.createdAt;
    await controller.update(
      id,
      const NoteDraft(
        title: 'Lecture notes',
        body: 'Revise persistence',
        kind: NoteKind.task,
      ),
    );
    await controller.togglePin(id);
    await controller.toggleCompletion(id);
    final raw = (await SharedPreferences.getInstance()).getString(
      NotesRepository.storageKey,
    )!;
    expect(jsonDecode(raw), isA<List<dynamic>>());
    final reloaded = NotesController(NotesRepository());
    addTearDown(reloaded.dispose);
    await reloaded.load();
    expect(reloaded.notes.single.title, 'Lecture notes');
    expect(reloaded.notes.single.body, 'Revise persistence');
    expect(reloaded.notes.single.createdAt, created);
    expect(reloaded.notes.single.pinned, isTrue);
    expect(reloaded.notes.single.completed, isTrue);
    await reloaded.delete(id);
    expect(await NotesRepository().load(), isEmpty);
  });

  test(
    'search is live, case insensitive and matches titles or bodies; pinned sorts first',
    () async {
      final controller = NotesController(NotesRepository());
      addTearDown(controller.dispose);
      await controller.load();
      await controller.create(
        const NoteDraft(title: 'Groceries', body: 'Buy rice', pinned: true),
      );
      await controller.create(
        const NoteDraft(title: 'Lecture', body: 'Review databases'),
      );
      expect(controller.visibleNotes.first.title, 'Groceries');
      controller.search(' DATABASES ');
      expect(controller.visibleNotes.single.title, 'Lecture');
      controller.search('gRoCe');
      expect(controller.visibleNotes.single.title, 'Groceries');
      controller.search('missing');
      expect(controller.visibleNotes, isEmpty);
      controller.search('');
      expect(controller.visibleNotes.length, 2);
    },
  );

  test(
    'invalid inputs and failed saves leave the committed list unchanged',
    () async {
      final controller = NotesController(FailingRepository());
      addTearDown(controller.dispose);
      await controller.load();
      await expectLater(
        controller.create(const NoteDraft(title: ' ', body: 'body')),
        throwsArgumentError,
      );
      await expectLater(
        controller.create(const NoteDraft(title: 'title', body: ' ')),
        throwsArgumentError,
      );
      await expectLater(
        controller.create(const NoteDraft(title: 'title', body: 'body')),
        throwsStateError,
      );
      expect(controller.notes, isEmpty);
      expect(controller.isSaving, isFalse);
    },
  );

  test(
    'corrupt saved data is preserved and writes are blocked until load succeeds',
    () async {
      SharedPreferences.setMockInitialValues({
        NotesRepository.storageKey: '[broken',
      });
      final controller = NotesController(NotesRepository());
      addTearDown(controller.dispose);
      await controller.load();
      expect(controller.loadError, isNotNull);
      expect(controller.isLoaded, isFalse);
      await expectLater(
        controller.create(const NoteDraft(title: 'New', body: 'Body')),
        throwsStateError,
      );
      expect(
        (await SharedPreferences.getInstance()).getString(
          NotesRepository.storageKey,
        ),
        '[broken',
      );
    },
  );
}
