import 'package:ccloud_client/core/presentation/app_theme.dart';
import 'package:flutter/material.dart';

import 'routing/app_router.dart';

class CCloudApp extends StatefulWidget {
  const CCloudApp({super.key});

  @override
  State<CCloudApp> createState() => _CCloudAppState();
}

class _CCloudAppState extends State<CCloudApp> {
  late final _router = createAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'CCloud',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      routerConfig: _router,
    );
  }
}
