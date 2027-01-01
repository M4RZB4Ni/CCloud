import 'package:ccloud_client/features/catalog/data/datasources/catalog_data_source.dart';
import 'package:ccloud_client/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:ccloud_client/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:ccloud_client/features/catalog/presentation/cubits/catalog_cubit.dart';
import 'package:get_it/get_it.dart';

void registerCatalogModule(GetIt di, CatalogDataSource source) {
  di.registerSingleton<CatalogDataSource>(source);
  di.registerLazySingleton<CatalogRepository>(
    () => CatalogRepositoryImpl(di<CatalogDataSource>()),
  );
  di.registerFactory<CatalogCubit>(() => CatalogCubit(di<CatalogRepository>()));
}
