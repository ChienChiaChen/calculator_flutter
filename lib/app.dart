import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'presentation/pages/calculator_page.dart';

/// Main app widget
class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketCalc',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const CalculatorPage(),
    );
  }
}
