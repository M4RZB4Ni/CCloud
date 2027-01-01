import 'dart:async';

import 'package:ccloud_client/core/presentation/theme/app_theme.dart';
import 'package:flutter/material.dart';

import 'di/injection.dart';
import 'pages/home_page.dart';
import 'routing/app_router.dart';

class CCloudApp extends StatefulWidget {
  /// The app owns this container. Replacing it starts a fresh navigation tree.
  CCloudApp({required this.dependencies}) : super(key: ObjectKey(dependencies));

  final AppDependencies dependencies;

  @override
  State<CCloudApp> createState() => _CCloudAppState();
}

class _CCloudAppState extends State<CCloudApp> {
  late final _router = createAppRouter(
    home: HomePage(createCatalogCubit: widget.dependencies.catalogCubitFactory),
  );

  @override
  void dispose() {
    _router.dispose();
    unawaited(widget.dependencies.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'CCloud',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: _router,
    );
  }
}
