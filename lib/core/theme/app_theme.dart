import 'package:flutter/material.dart';

/// Application theme configuration
class AppTheme {
  // Light theme colors
  static const _lightBackground = Color(0xFFF5F5F5);
  static const _lightDisplayBg = Colors.white;
  static const _lightDisplayText = Color(0xFF000000);
  static const _lightHintText = Color(0xFF666666);
  static const _lightNumberButton = Color(0xFFE0E0E0);
  static const _lightFunctionButton = Color(0xFFD0D0D0);
  static const _lightOperatorButton = Color(0xFFFF9500);
  static const _lightButtonText = Color(0xFF000000);
  static const _lightOperatorText = Colors.white;

  // Dark theme colors
  static const _darkBackground = Color(0xFF000000);
  static const _darkDisplayBg = Color(0xFF1C1C1C);
  static const _darkDisplayText = Color(0xFFFFFFFF);
  static const _darkHintText = Color(0xFF999999);
  static const _darkNumberButton = Color(0xFF333333);
  static const _darkFunctionButton = Color(0xFF505050);
  static const _darkOperatorButton = Color(0xFFFF9500);
  static const _darkButtonText = Color(0xFFFFFFFF);
  static const _darkOperatorText = Colors.white;

  /// Light theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: _lightBackground,
      colorScheme: const ColorScheme.light(
        primary: _lightOperatorButton,
        surface: _lightBackground,
      ),
      extensions: const [
        CalcThemeExtension(
          displayBackground: _lightDisplayBg,
          displayText: _lightDisplayText,
          hintText: _lightHintText,
          numberButton: _lightNumberButton,
          functionButton: _lightFunctionButton,
          operatorButton: _lightOperatorButton,
          buttonText: _lightButtonText,
          operatorText: _lightOperatorText,
        ),
      ],
    );
  }

  /// Dark theme
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: _darkOperatorButton,
        surface: _darkBackground,
      ),
      extensions: const [
        CalcThemeExtension(
          displayBackground: _darkDisplayBg,
          displayText: _darkDisplayText,
          hintText: _darkHintText,
          numberButton: _darkNumberButton,
          functionButton: _darkFunctionButton,
          operatorButton: _darkOperatorButton,
          buttonText: _darkButtonText,
          operatorText: _darkOperatorText,
        ),
      ],
    );
  }
}

/// Custom theme extension for calculator-specific colors
class CalcThemeExtension extends ThemeExtension<CalcThemeExtension> {
  final Color displayBackground;
  final Color displayText;
  final Color hintText;
  final Color numberButton;
  final Color functionButton;
  final Color operatorButton;
  final Color buttonText;
  final Color operatorText;

  const CalcThemeExtension({
    required this.displayBackground,
    required this.displayText,
    required this.hintText,
    required this.numberButton,
    required this.functionButton,
    required this.operatorButton,
    required this.buttonText,
    required this.operatorText,
  });

  @override
  ThemeExtension<CalcThemeExtension> copyWith({
    Color? displayBackground,
    Color? displayText,
    Color? hintText,
    Color? numberButton,
    Color? functionButton,
    Color? operatorButton,
    Color? buttonText,
    Color? operatorText,
  }) {
    return CalcThemeExtension(
      displayBackground: displayBackground ?? this.displayBackground,
      displayText: displayText ?? this.displayText,
      hintText: hintText ?? this.hintText,
      numberButton: numberButton ?? this.numberButton,
      functionButton: functionButton ?? this.functionButton,
      operatorButton: operatorButton ?? this.operatorButton,
      buttonText: buttonText ?? this.buttonText,
      operatorText: operatorText ?? this.operatorText,
    );
  }

  @override
  ThemeExtension<CalcThemeExtension> lerp(
    ThemeExtension<CalcThemeExtension>? other,
    double t,
  ) {
    if (other is! CalcThemeExtension) {
      return this;
    }
    return CalcThemeExtension(
      displayBackground: Color.lerp(displayBackground, other.displayBackground, t)!,
      displayText: Color.lerp(displayText, other.displayText, t)!,
      hintText: Color.lerp(hintText, other.hintText, t)!,
      numberButton: Color.lerp(numberButton, other.numberButton, t)!,
      functionButton: Color.lerp(functionButton, other.functionButton, t)!,
      operatorButton: Color.lerp(operatorButton, other.operatorButton, t)!,
      buttonText: Color.lerp(buttonText, other.buttonText, t)!,
      operatorText: Color.lerp(operatorText, other.operatorText, t)!,
    );
  }
}
