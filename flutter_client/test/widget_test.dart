import 'dart:async';

import 'package:ccloud_client/app/app.dart';
import 'package:ccloud_client/app/di/injection.dart';
import 'package:ccloud_client/features/catalog/presentation/cubits/catalog_cubit.dart';
import 'package:ccloud_client/features/catalog/presentation/pages/catalog_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'fixtures/catalog_source.dart';

void main() {
  testWidgets('the unconfigured app keeps the brand centered through resize', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(CCloudApp(dependencies: AppDependencies()));
    for (final size in const [
      Size(320, 640),
      Size(375, 812),
      Size(768, 1024),
      Size(1024, 768),
      Size(1440, 900),
    ]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpAndSettle();
      final title = find.text('CCloud');
      final icon = find.byIcon(Icons.cloud_rounded);
      expect(title, findsOneWidget);
      expect(icon, findsOneWidget);
      final bounds = tester
          .getRect(icon)
          .expandToInclude(tester.getRect(title));
      final viewport = Offset.zero & size;
      expect(viewport.intersect(bounds), bounds);
      expect((bounds.center - viewport.center).distance, lessThan(1));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('unknown routes recover to the home URL', (tester) async {
    await tester.pumpWidget(CCloudApp(dependencies: AppDependencies()));
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.text('CCloud')));
    router.go('/not-a-route');
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '/');
    expect(find.text('CCloud'), findsOneWidget);
  });

  testWidgets(
    'injected source loads once, survives resize and closes on removal',
    (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final pending = Completer<List<Object?>>();
      final source = FixtureCatalogSource(() => pending.future);
      await tester.pumpWidget(
        CCloudApp(dependencies: AppDependencies(catalogSource: source)),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final cubit = tester
          .element(find.byType(CatalogPage))
          .read<CatalogCubit>();
      pending.complete([syntheticMovie]);
      await tester.pumpAndSettle();
      expect(find.text('Paper Moons'), findsOneWidget);
      await tester.binding.setSurfaceSize(const Size(375, 812));
      await tester.pumpAndSettle();
      expect(find.text('Paper Moons'), findsOneWidget);
      expect(source.calls, 1);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(cubit.isClosed, isTrue);
    },
  );

  testWidgets('failure stays sanitized and retry can produce empty results', (
    tester,
  ) async {
    var fail = true;
    final source = FixtureCatalogSource(() async {
      if (fail) throw Exception('private provider details');
      return [];
    });
    await tester.pumpWidget(
      CCloudApp(dependencies: AppDependencies(catalogSource: source)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('private'), findsNothing);
    expect(find.text('The service is unavailable.'), findsOneWidget);
    fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(source.calls, 2);
    expect(find.text('No titles available.'), findsOneWidget);
  });
}
