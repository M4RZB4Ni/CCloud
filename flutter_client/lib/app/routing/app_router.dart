import 'package:ccloud_client/core/presentation/brand_placeholder.dart';
import 'package:ccloud_client/features/catalog/application/catalog_cubit.dart';
import 'package:ccloud_client/features/catalog/domain/catalog_repository.dart';
import 'package:ccloud_client/features/catalog/presentation/catalog_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

const homePath = '/';

GoRouter createAppRouter() {
  return GoRouter(
    routes: [
      GoRoute(
        path: homePath,
        builder: (context, state) {
          final repository = context.watch<CatalogRepository?>();
          if (repository == null) return const BrandPlaceholder();

          return BlocProvider(
            create: (_) => CatalogCubit(repository)..load(),
            child: const CatalogPage(),
          );
        },
      ),
    ],
    onException: (context, state, router) => router.go(homePath),
  );
}
