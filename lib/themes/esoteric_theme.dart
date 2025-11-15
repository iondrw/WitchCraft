import 'package:flutter/material.dart';

final ColorScheme esotericScheme = const ColorScheme.dark().copyWith(
  primary: const Color(0xFF7300A8),
  onPrimary: Colors.white,
  secondary: const Color(0xFF6662C5),
  onSecondary: Colors.white,
  tertiary: const Color(0xFFE3C100),
  error: const Color(0xFFC75666),
  onError: Colors.white,
  surface: const Color(0xFF1A0E2A),
  onSurface: Colors.white70,
);

final ThemeData esotericTheme = ThemeData(
  colorScheme: esotericScheme,
  useMaterial3: true,
  scaffoldBackgroundColor: const Color(0xFF0D041A),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF1A0E2A),
    foregroundColor: Colors.white,
    centerTitle: true,
  ),
);
