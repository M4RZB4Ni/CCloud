import 'package:ccloud_client/app/app.dart';
import 'package:ccloud_client/app/di/injection.dart';
import 'package:ccloud_client/core/presentation/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets(
    'the home screen follows system brightness without replacing the router',
    (tester) async {
      final platform = tester.platformDispatcher;
      addTearDown(platform.clearPlatformBrightnessTestValue);
      platform.platformBrightnessTestValue = Brightness.light;
      await tester.pumpWidget(CCloudApp(dependencies: AppDependencies()));
      await tester.pumpAndSettle();

      final title = find.text('CCloud');
      final router = GoRouter.of(tester.element(title));
      for (final colors in [AppColors.light, AppColors.dark, AppColors.light]) {
        platform.platformBrightnessTestValue = colors.brightness;
        await tester.pumpAndSettle();

        final theme = Theme.of(tester.element(title));
        expect(theme.brightness, colors.brightness);
        expect(theme.scaffoldBackgroundColor, colors.surface);
        expect(tester.widget<Text>(title).style?.color, colors.onSurface);
        expect(
          tester.widget<Icon>(find.byIcon(Icons.cloud_rounded)).color,
          colors.primary,
        );
        expect(GoRouter.of(tester.element(title)), same(router));
      }
    },
  );
}
