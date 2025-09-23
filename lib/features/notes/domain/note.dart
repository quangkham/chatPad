import 'package:hive_ce/hive.dart';

@HiveType(typeId: 1)
class Note extends HiveObject {
  String id;
  String title;
  String body;
  int updatedAtMs;

  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAtMs,
  });

  Note copyWith({String? id, String? title, String? body, int? updatedAtMs}) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    );
  }
}
