import 'package:flutter/material.dart';

abstract final class AppColors {
  static final light = _scheme(
    Brightness.light,
    primary: const Color.fromRGBO(103, 80, 164, 1),
    surface: const Color.fromRGBO(250, 248, 255, 1),
    onSurface: const Color.fromRGBO(20, 18, 28, 1),
  );

  static final dark = _scheme(
    Brightness.dark,
    primary: const Color.fromRGBO(208, 188, 255, 1),
    surface: const Color.fromRGBO(20, 18, 28, 1),
    onSurface: const Color.fromRGBO(255, 255, 255, 1),
  );

  static ColorScheme _scheme(
    Brightness brightness, {
    required Color primary,
    required Color surface,
    required Color onSurface,
  }) => ColorScheme.fromSeed(
    seedColor: primary,
    brightness: brightness,
    primary: primary,
    surface: surface,
    onSurface: onSurface,
  );
}
