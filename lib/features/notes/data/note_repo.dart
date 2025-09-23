import 'dart:math';

import 'package:hive_ce/hive.dart';

import '../domain/note.dart';

class NoteRepository {
  NoteRepository({Box<Note>? noteBox})
      : _noteBox = noteBox ?? _resolveOpenBox();

  static const String _boxName = 'notes';

  final Box<Note> _noteBox;

  static Future<NoteRepository> init() async {
    final box = Hive.isBoxOpen(_boxName)
        ? Hive.box<Note>(_boxName)
        : await Hive.openBox<Note>(_boxName);
    return NoteRepository(noteBox: box);
  }

  List<Note> getNotes({bool newestFirst = true}) {
    final notes = _noteBox.values.toList(growable: false);
    if (newestFirst) {
      notes.sort((a, b) => b.updatedAtMs.compareTo(a.updatedAtMs));
    }
    return notes;
  }

  Future<Note> saveNote({required String title, required String content}) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final note = Note(
      id: _generateId(timestamp),
      title: title,
      content: content,
      createdAtMs: timestamp,
      updatedAtMs: timestamp,
    );
    await _noteBox.put(note.id, note);
    return note;
  }

  Future<Note> updateNote(
    String id, {
    String? title,
    String? content,
  }) async {
    final existing = _noteBox.get(id);
    if (existing == null) {
      throw StateError('Unable to update note: $id not found');
    }

    final updated = existing.copyWith(
      title: title,
      content: content,
      updatedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _noteBox.put(id, updated);
    return updated;
  }

  Future<void> deleteNote(String id) async {
    await _noteBox.delete(id);
  }

  static String _generateId(int seed) {
    final random = Random();
    final randomSuffix = random.nextInt(1 << 20);
    return '$seed-$randomSuffix';
  }

  static Box<Note> _resolveOpenBox() {
    if (!Hive.isBoxOpen(_boxName)) {
      throw HiveError(
        'Hive box "$_boxName" is not open. Call NoteRepository.init() first or provide a Box instance.',
      );
    }
    return Hive.box<Note>(_boxName);
  }
}
