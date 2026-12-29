import 'package:flutter/material.dart';

abstract final class AppTokens {
  static const background = Color(0xFF14121C);
  static const accent = Color(0xFFD0BCFF);
  static const gap = 12.0;
  static const inset = 24.0;
  static const markSize = 52.0;
  static const wordmark = TextStyle(
    color: Colors.white,
    fontSize: 40,
    fontWeight: FontWeight.bold,
  );

  static double horizontalInset(double width) => width < 360 ? gap : inset;
}

final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppTokens.accent,
    brightness: Brightness.dark,
    primary: AppTokens.accent,
  ),
  scaffoldBackgroundColor: AppTokens.background,
);
