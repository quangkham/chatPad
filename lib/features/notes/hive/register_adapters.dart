import 'package:hive_ce/hive.dart';

import 'note_adapter.dart';

void registerNoteAdapters() {
  if (!Hive.isAdapterRegistered(NoteAdapter.adapterId)) {
    Hive.registerAdapter(NoteAdapter());
  }
}
