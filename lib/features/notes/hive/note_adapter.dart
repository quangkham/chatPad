import 'package:hive_ce/hive.dart';

import '../domain/note.dart';

class NoteAdapter extends TypeAdapter<Note> {
  const NoteAdapter();

  static const int adapterId = 1;

  @override
  final int typeId = adapterId;

  @override
  Note read(BinaryReader reader) {
    final fieldsCount = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < fieldsCount; i++) {
      final index = reader.readByte();
      fields[index] = reader.read();
    }
    return Note(
      id: fields[0] as String,
      title: fields[1] as String,
      content: fields[2] as String,
      createdAtMs: fields[3] as int,
      updatedAtMs: fields[4] as int,
    );
  }

  @override
  void write(BinaryWriter writer, Note obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.createdAtMs)
      ..writeByte(4)
      ..write(obj.updatedAtMs);
  }
}
