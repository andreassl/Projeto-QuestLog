import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'state/questlog_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await questLogStore.init();
  runApp(const QuestLogApp());
}

class QuestLogApp extends StatelessWidget {
  const QuestLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuestLog',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      home: questLogStore.isLoggedIn ? const MainShell() : const LoginScreen(),
    );
  }
}