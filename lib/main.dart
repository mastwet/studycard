import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'state/study_card_controller.dart';
import 'themes/card_themes.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = StudyCardController()..initialize();
  runApp(StudyCardsApp(controller: controller));
}

class StudyCardsApp extends StatelessWidget {
  final StudyCardController controller;

  const StudyCardsApp({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    const cardTheme = CardThemes.defaultTheme;

    return MaterialApp(
      title: '学习卡片',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: cardTheme.isDark ? Brightness.dark : Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: cardTheme.accentColor,
          brightness: cardTheme.isDark ? Brightness.dark : Brightness.light,
        ),
        scaffoldBackgroundColor: cardTheme.scaffoldBackground,
      ),
      home: HomeScreen(controller: controller),
    );
  }
}
