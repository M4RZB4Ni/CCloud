import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'app_paths.dart';

GoRouter createAppRouter({required Widget home}) {
  return GoRouter(
    routes: [GoRoute(path: AppPaths.home, builder: (_, _) => home)],
    onException: (_, _, router) => router.go(AppPaths.home),
  );
}
