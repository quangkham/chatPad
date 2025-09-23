import 'package:chatpad/features/notes/domain/note.dart';
import 'package:hive_ce/hive.dart';

@GenerateAdapters([AdapterSpec<Note>()])
part 'hive_adapters.g.dart';
