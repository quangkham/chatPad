import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'features/notes/hive/register_adapters.dart';

import 'shared/theme.dart';
import 'core/navigation/app_router.dart';
import 'features/notes/domain/note.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Hive and register type adapters
  await Hive.initFlutter();
  registerNoteAdapters();
  await Hive.openBox<Note>('notes');
  runApp(const ProviderScope(child: ChatPadApp()));
}

final themeModeProvider = StateProvider<ThemeMode>((_) => ThemeMode.system);

class ChatPadApp extends ConsumerWidget {
  const ChatPadApp({super.key});
  @override
  Widget build(ctx, ref) {
    final mode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: 'ChatPad',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      routerConfig: router,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('my')],
    );
  }
}
