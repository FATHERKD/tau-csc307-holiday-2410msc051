import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

class NotesRepository {
  static const storageKey = 'app4_notes_v1';

  Future<List<Note>> load() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.reload();
    final raw = preferences.getString(storageKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) throw const FormatException('Expected a JSON list.');
    final notes = decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid note.');
      }
      return Note.fromJson(item);
    }).toList();
    if (notes.map((note) => note.id).toSet().length != notes.length) {
      throw const FormatException('Duplicate note IDs.');
    }
    return notes;
  }

  Future<void> save(List<Note> notes) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      storageKey,
      jsonEncode(notes.map((note) => note.toJson()).toList()),
    );
    if (!saved) throw StateError('Notes could not be saved.');
  }
}
