import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/prefs.dart';
import 'pages/notes_page.dart';
import 'providers/notes_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PrefsRepository().markOpenedNow();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final darkModeAsyncValue = ref.watch(darkModeProvider);
    final isDarkMode = darkModeAsyncValue.value ?? false;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Offline Notes - Lilis Wijayanti',
      theme: ThemeData.light(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const NotesPage(),
    );
  }
}
