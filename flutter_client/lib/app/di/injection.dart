import 'package:ccloud_client/features/catalog/data/datasources/catalog_data_source.dart';
import 'package:ccloud_client/features/catalog/presentation/cubits/catalog_cubit.dart';
import 'package:get_it/get_it.dart';

import 'catalog_module.dart';

/// One container per app. Only the composition boundary can resolve services.
final class AppDependencies {
  AppDependencies({CatalogDataSource? catalogSource}) {
    if (catalogSource != null) {
      registerCatalogModule(_di, catalogSource);
    }
  }

  final _di = GetIt.asNewInstance();

  CatalogCubit Function()? get catalogCubitFactory =>
      _di.isRegistered<CatalogCubit>() ? () => _di<CatalogCubit>() : null;

  Future<void> dispose() => _di.reset();
}
