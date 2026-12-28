import 'package:flutter/foundation.dart';
import '../data/notes_repository.dart';
import '../models/note.dart';

class NotesController extends ChangeNotifier {
  NotesController(this.repository, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;
  final NotesRepository repository;
  final DateTime Function() _clock;
  List<Note> _notes = [];
  bool isLoading = true;
  bool isSaving = false;
  bool isLoaded = false;
  String? loadError;
  String _query = '';
  int _sequence = 0;
  bool _disposed = false;

  List<Note> get notes => List.unmodifiable(_notes);
  String get query => _query;
  List<Note> get visibleNotes {
    final result = _notes
        .where(
          (note) =>
              note.title.toLowerCase().contains(_query) ||
              note.body.toLowerCase().contains(_query),
        )
        .toList();
    result.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      final time = b.updatedAt.compareTo(a.updatedAt);
      return time == 0 ? a.id.compareTo(b.id) : time;
    });
    return result;
  }

  void search(String value) {
    _query = value.trim().toLowerCase();
    _notify();
  }

  Future<void> load() async {
    isLoading = true;
    loadError = null;
    _notify();
    try {
      final saved = await repository.load();
      if (_disposed) return;
      _notes = saved;
      isLoaded = true;
    } catch (_) {
      if (_disposed) return;
      isLoaded = false;
      loadError = 'Could not load notes. Your saved data has not been changed.';
    } finally {
      isLoading = false;
      _notify();
    }
  }

  void _validate(NoteDraft draft) {
    if (draft.title.trim().isEmpty || draft.body.trim().isEmpty) {
      throw ArgumentError('Title and body are required.');
    }
  }

  Future<void> create(NoteDraft draft) async {
    _validate(draft);
    final now = _clock().toUtc();
    String id;
    do {
      id = '${now.microsecondsSinceEpoch}-${_sequence++}';
    } while (_notes.any((note) => note.id == id));
    await _commit([
      ..._notes,
      Note(
        id: id,
        title: draft.title.trim(),
        body: draft.body.trim(),
        createdAt: now,
        updatedAt: now,
        kind: draft.kind,
        completed: draft.completed,
        pinned: draft.pinned,
      ),
    ]);
  }

  Future<void> update(String id, NoteDraft draft) async {
    _validate(draft);
    _find(id);
    await _commit([
      for (final note in _notes)
        if (note.id == id)
          note.copyWith(
            title: draft.title.trim(),
            body: draft.body.trim(),
            kind: draft.kind,
            completed: draft.completed,
            pinned: draft.pinned,
            updatedAt: _clock().toUtc(),
          )
        else
          note,
    ]);
  }

  Note _find(String id) => _notes.firstWhere(
    (note) => note.id == id,
    orElse: () => throw ArgumentError('Unknown note.'),
  );

  Future<void> togglePin(String id) async {
    final note = _find(id);
    await _replace(
      note.copyWith(pinned: !note.pinned, updatedAt: _clock().toUtc()),
    );
  }

  Future<void> toggleCompletion(String id) async {
    final note = _find(id);
    await _replace(
      note.copyWith(completed: !note.completed, updatedAt: _clock().toUtc()),
    );
  }

  Future<void> _replace(Note replacement) => _commit([
    for (final note in _notes) note.id == replacement.id ? replacement : note,
  ]);

  Future<void> delete(String id) async {
    _find(id);
    await _commit(_notes.where((note) => note.id != id).toList());
  }

  Future<void> _commit(List<Note> updated) async {
    if (!isLoaded || isLoading || isSaving) {
      throw StateError('Storage is not ready.');
    }
    isSaving = true;
    _notify();
    try {
      await repository.save(updated);
      if (!_disposed) _notes = updated;
    } finally {
      isSaving = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
