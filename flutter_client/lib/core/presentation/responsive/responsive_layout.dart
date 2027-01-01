import '../theme/app_spacing.dart';

abstract final class ResponsiveLayout {
  static double horizontalInset(double width) =>
      width < 360 ? AppSpacing.gap : AppSpacing.inset;
}
