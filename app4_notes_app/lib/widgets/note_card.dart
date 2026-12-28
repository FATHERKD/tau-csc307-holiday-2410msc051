import 'package:flutter/material.dart';
import '../models/note.dart';

String noteTimestamp(DateTime timestamp) {
  final date = timestamp.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(date.day)}/${two(date.month)}/${date.year} · ${two(date.hour)}:${two(date.minute)}';
}

class NoteCard extends StatelessWidget {
  const NoteCard({
    required this.note,
    required this.onOpen,
    required this.onPin,
    required this.onComplete,
    required this.onDelete,
    super.key,
  });
  final Note note;
  final VoidCallback? onOpen;
  final VoidCallback? onPin;
  final VoidCallback? onComplete;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: note.pinned
          ? theme.colorScheme.secondaryContainer
          : theme.colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  Text(
                    note.kind == NoteKind.task ? 'TASK' : 'NOTE',
                    style: theme.textTheme.labelLarge,
                  ),
                  if (note.pinned) const Text('Pinned'),
                  if (note.completed) const Text('Completed'),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                note.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  decoration: note.completed
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
              const SizedBox(height: 8),
              Text(note.body, maxLines: 3, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 12),
              Text(
                'Edited ${noteTimestamp(note.updatedAt)}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: '${note.pinned ? 'Unpin' : 'Pin'} ${note.title}',
                    onPressed: onPin,
                    icon: Icon(
                      note.pinned ? Icons.push_pin : Icons.push_pin_outlined,
                    ),
                  ),
                  IconButton(
                    tooltip:
                        'Mark ${note.title} ${note.completed ? 'incomplete' : 'complete'}',
                    onPressed: onComplete,
                    icon: Icon(
                      note.completed
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete ${note.title}',
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
