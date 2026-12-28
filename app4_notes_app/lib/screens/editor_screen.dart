import 'package:flutter/material.dart';
import '../models/note.dart';
import '../widgets/note_card.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({required this.onSave, this.note, super.key});
  final Note? note;
  final Future<void> Function(NoteDraft) onSave;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _body;
  late NoteKind _kind;
  late bool _completed;
  late bool _pinned;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.note?.title ?? '');
    _body = TextEditingController(text: widget.note?.body ?? '');
    _kind = widget.note?.kind ?? NoteKind.note;
    _completed = widget.note?.completed ?? false;
    _pinned = widget.note?.pinned ?? false;
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(
        NoteDraft(
          title: _title.text,
          body: _body.text,
          kind: _kind,
          completed: _completed,
          pinned: _pinned,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error =
              'Could not save. Your draft is still here; please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          widget.note == null ? 'New note or task' : 'Edit note or task',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Make room for an idea.',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text('Write it down. Keep it close. Find it later.'),
                    const SizedBox(height: 24),
                    DropdownButtonFormField<NoteKind>(
                      key: const Key('note-kind'),
                      initialValue: _kind,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Kind'),
                      items: const [
                        DropdownMenuItem(
                          value: NoteKind.note,
                          child: Text('Note'),
                        ),
                        DropdownMenuItem(
                          value: NoteKind.task,
                          child: Text('Task'),
                        ),
                      ],
                      onChanged: _saving
                          ? null
                          : (value) {
                              if (value != null) setState(() => _kind = value);
                            },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      key: const Key('note-title'),
                      controller: _title,
                      enabled: !_saving,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        hintText: 'Give it a name',
                        errorMaxLines: 3,
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter a title.'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      key: const Key('note-body'),
                      controller: _body,
                      enabled: !_saving,
                      minLines: 5,
                      maxLines: 12,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Body',
                        alignLabelWithHint: true,
                        hintText: 'Your note or task details…',
                        errorMaxLines: 3,
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter some details.'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile.adaptive(
                      key: const Key('note-pinned'),
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Pin to top'),
                      value: _pinned,
                      onChanged: _saving
                          ? null
                          : (value) => setState(() => _pinned = value),
                    ),
                    SwitchListTile.adaptive(
                      key: const Key('note-completed'),
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Completed'),
                      value: _completed,
                      onChanged: _saving
                          ? null
                          : (value) => setState(() => _completed = value),
                    ),
                    if (widget.note != null) ...[
                      const SizedBox(height: 12),
                      Text('Created ${noteTimestamp(widget.note!.createdAt)}'),
                      Text('Edited ${noteTimestamp(widget.note!.updatedAt)}'),
                    ],
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          _error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      key: const Key('save-note'),
                      onPressed: _saving ? null : _save,
                      icon: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: Text(_saving ? 'Saving…' : 'Save on this device'),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Saved offline on this device. Back cancels unsaved edits.',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
