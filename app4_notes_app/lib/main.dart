import 'package:flutter/material.dart';
import 'data/notes_repository.dart';
import 'screens/notes_screen.dart';

void main() => runApp(const OfflineNotesApp());

class OfflineNotesApp extends StatelessWidget {
  const OfflineNotesApp({super.key, this.repository});
  final NotesRepository? repository;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Offline Notes & Task Manager',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8A4E18)),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    ),
    home: NotesScreen(repository: repository ?? NotesRepository()),
  );
}
