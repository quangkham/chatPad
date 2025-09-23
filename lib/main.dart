import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'shared/theme.dart';
import 'core/navigation/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: ChatPadApp()));
}

final themeModeProvider = StateProvider<ThemeMode>((_) => ThemeMode.system);

class ChatPadApp extends ConsumerWidget {
  const ChatPadApp({super.key});f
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
