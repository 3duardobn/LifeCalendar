// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';

class AppTheme {
  static const Color backgroundLight = Color(0xFFFFFFFF);
  static const Color backgroundDark = Color(0xFF000000);
  static const Color dotFilledLight = Color(0xFF111111);
  static const Color dotFilledDark = Color(0xFFFFFFFF);
  static const Color dotFutureLight = Color(0xFFBDBDBD);
  static const Color dotFutureDark = Color(0xFF4A4A4A);
  static const Color accent = Color(0xFFFFB300);

  static ThemeData get lightTheme => _theme(
        brightness: Brightness.light,
        background: backgroundLight,
        foreground: Colors.black,
      );

  static ThemeData get darkTheme => _theme(
        brightness: Brightness.dark,
        background: backgroundDark,
        foreground: Colors.white,
      );

  static ThemeData _theme({
    required Brightness brightness,
    required Color background,
    required Color foreground,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
    ).copyWith(surface: background);
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: background,
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: foreground,
        elevation: 0,
      ),
    );
  }
}