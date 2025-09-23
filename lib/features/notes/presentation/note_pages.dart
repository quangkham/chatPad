import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/note_repo.dart';
import '../domain/note.dart';

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepository();
});

final notesNotifierProvider = AsyncNotifierProvider<NotesNotifier, List<Note>>(
  NotesNotifier.new,
);

class NotesNotifier extends AsyncNotifier<List<Note>> {
  @override
  FutureOr<List<Note>> build() {
    final repo = ref.watch(noteRepositoryProvider);
    return repo.getNotes();
  }

  Future<void> createNote({
    required String title,
    required String content,
  }) async {
    final repo = ref.read(noteRepositoryProvider);
    try {
      await repo.saveNote(title: title, content: content);
      state = AsyncValue.data(repo.getNotes());
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> editNote(
    Note note, {
    required String title,
    required String content,
  }) async {
    final repo = ref.read(noteRepositoryProvider);
    try {
      await repo.updateNote(note.id, title: title, content: content);
      state = AsyncValue.data(repo.getNotes());
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> removeNote(Note note) async {
    final repo = ref.read(noteRepositoryProvider);
    try {
      await repo.deleteNote(note.id);
      state = AsyncValue.data(repo.getNotes());
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }
}

class NotesPage extends ConsumerWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<List<Note>>>(notesNotifierProvider, (previous, next) {
      next.whenOrNull(
        error: (error, _) {
          final message = error is Exception
              ? error.toString()
              : 'Unexpected error';
          if (!context.mounted) return;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
        },
      );
    });

    final notesAsync = ref.watch(notesNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        actions: [
          IconButton(
            tooltip: 'Open chat room',
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () => context.push('/room/new'),
          ),
        ],
      ),
      body: notesAsync.when(
        data: (notes) {
          if (notes.isEmpty) {
            return const _EmptyState();
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: notes.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final note = notes[index];
              return _NoteListTile(note: note);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorState(
          message: error is Exception
              ? error.toString()
              : 'Failed to load notes',
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openNoteEditor(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New note'),
      ),
    );
  }
}

class _NoteListTile extends ConsumerWidget {
  const _NoteListTile({required this.note});

  final Note note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subtitle = note.content.isEmpty ? 'No content yet' : note.content;
    return ListTile(
      title: Text(note.title.isEmpty ? 'Untitled note' : note.title),
      subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
      onTap: () => _openNoteEditor(context, ref, note: note),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        tooltip: 'Delete note',
        onPressed: () async {
          final notifier = ref.read(notesNotifierProvider.notifier);
          try {
            await notifier.removeNote(note);
            if (!context.mounted) return;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Note deleted')));
          } catch (_) {
            // Error surfaced via ref.listen.
          }
        },
      ),
    );
  }
}

Future<void> _openNoteEditor(
  BuildContext context,
  WidgetRef ref, {
  Note? note,
}) async {
  final formKey = GlobalKey<FormState>();
  var title = note?.title ?? '';
  var content = note?.content ?? '';

  final shouldSubmit = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(note == null ? 'Add note' : 'Edit note'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: title,
                  decoration: const InputDecoration(labelText: 'Title'),
                  textInputAction: TextInputAction.next,
                  onSaved: (value) => title = value?.trim() ?? '',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: content,
                  decoration: const InputDecoration(labelText: 'Content'),
                  keyboardType: TextInputType.multiline,
                  maxLines: 5,
                  onSaved: (value) => content = value?.trim() ?? '',
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Content cannot be empty';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final form = formKey.currentState;
              if (form != null && form.validate()) {
                form.save();
                FocusScope.of(dialogContext).unfocus();
                Navigator.of(dialogContext).pop(true);
              }
            },
            child: Text(note == null ? 'Create' : 'Save'),
          ),
        ],
      );
    },
  );

  if (shouldSubmit != true) {
    return;
  }

  final notifier = ref.read(notesNotifierProvider.notifier);

  try {
    if (note == null) {
      await notifier.createNote(title: title, content: content);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Note created')));
    } else {
      await notifier.editNote(note, title: title, content: content);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Note updated')));
    }
  } catch (_) {
    // Error surfaced via ref.listen.
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.note_add_outlined, size: 48),
          const SizedBox(height: 12),
          Text(
            'You have no notes yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Text('Tap “New note” to create your first entry.'),
        ],
      ),
    );
  }
}

class _ErrorState extends ConsumerWidget {
  const _ErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => ref.invalidate(notesNotifierProvider),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
