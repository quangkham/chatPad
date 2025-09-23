import 'package:hive_ce/hive.dart';

@HiveType(typeId: 1)
class Note extends HiveObject {
  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAtMs,
    required this.updatedAtMs,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String content;

  @HiveField(3)
  final int createdAtMs;

  @HiveField(4)
  final int updatedAtMs;

  Note copyWith({
    String? id,
    String? title,
    String? content,
    int? createdAtMs,
    int? updatedAtMs,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    );
  }
}
