import 'package:flutter/material.dart';
import '../controllers/notes_controller.dart';
import '../data/notes_repository.dart';
import '../models/note.dart';
import '../widgets/note_card.dart';
import 'editor_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({required this.repository, super.key});
  final NotesRepository repository;
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  late final NotesController _controller;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = NotesController(widget.repository);
    _controller.load();
  }

  @override
  void dispose() {
    _search.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _edit([Note? note]) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => EditorScreen(
          note: note,
          onSave: (draft) => note == null
              ? _controller.create(draft)
              : _controller.update(note.id, draft),
        ),
      ),
    );
  }

  Future<void> _change(Future<void> Function() operation) async {
    try {
      await operation();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save this change. Please try again.'),
          ),
        );
      }
    }
  }

  Future<void> _delete(Note note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Delete this item?'),
        content: Text('“${note.title}” will be removed from this device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirm-delete'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _change(() => _controller.delete(note.id));
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) {
      final busy =
          _controller.isSaving ||
          !_controller.isLoaded ||
          _controller.isLoading;
      final notes = _controller.visibleNotes;
      return Scaffold(
        appBar: AppBar(title: const Text('Offline Notes')),
        floatingActionButton: FloatingActionButton(
          key: const Key('new-note'),
          tooltip: 'New note or task',
          onPressed: busy ? null : () => _edit(),
          child: const Icon(Icons.add),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: _controller.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        key: Key('loading-notes'),
                      ),
                    )
                  : _controller.loadError != null
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_controller.loadError!),
                          const SizedBox(height: 20),
                          FilledButton(
                            key: const Key('retry-load'),
                            onPressed: () => _controller.load(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Your thoughts, in order.',
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 8),
                              const Text('Pinned first · Saved on this device'),
                              const SizedBox(height: 20),
                              TextField(
                                key: const Key('search-notes'),
                                controller: _search,
                                decoration: InputDecoration(
                                  labelText: 'Search title or body',
                                  prefixIcon: const Icon(Icons.search),
                                  suffixIcon: _search.text.isEmpty
                                      ? null
                                      : IconButton(
                                          tooltip: 'Clear search',
                                          onPressed: () {
                                            _search.clear();
                                            _controller.search('');
                                          },
                                          icon: const Icon(Icons.close),
                                        ),
                                ),
                                onChanged: _controller.search,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '${notes.length} shown · ${_controller.notes.length} saved',
                              ),
                            ],
                          ),
                        ),
                        if (_controller.isSaving)
                          const LinearProgressIndicator(),
                        Expanded(
                          child: notes.isEmpty
                              ? Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Text(
                                      _controller.query.isEmpty
                                          ? 'No notes yet. Tap + to capture a thought or task.'
                                          : 'No matching notes. Try another search.',
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  key: const Key('notes-list'),
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    0,
                                    20,
                                    100,
                                  ),
                                  itemCount: notes.length,
                                  itemBuilder: (context, index) {
                                    final note = notes[index];
                                    return NoteCard(
                                      key: ValueKey('note-${note.id}'),
                                      note: note,
                                      onOpen: busy ? null : () => _edit(note),
                                      onPin: busy
                                          ? null
                                          : () => _change(
                                              () => _controller.togglePin(
                                                note.id,
                                              ),
                                            ),
                                      onComplete: busy
                                          ? null
                                          : () => _change(
                                              () => _controller
                                                  .toggleCompletion(note.id),
                                            ),
                                      onDelete: busy
                                          ? null
                                          : () => _delete(note),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      );
    },
  );
}
