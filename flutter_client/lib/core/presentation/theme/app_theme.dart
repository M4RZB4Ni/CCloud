import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static final light = _build(AppColors.light);
  static final dark = _build(AppColors.dark);

  static ThemeData _build(ColorScheme colors) => ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surface,
    textTheme: AppTypography.textTheme.apply(
      displayColor: colors.onSurface,
      bodyColor: colors.onSurface,
    ),
  );
}
