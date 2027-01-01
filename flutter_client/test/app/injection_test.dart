import 'package:ccloud_client/app/di/catalog_module.dart';
import 'package:ccloud_client/app/di/injection.dart';
import 'package:ccloud_client/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:ccloud_client/features/catalog/presentation/cubits/catalog_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../fixtures/catalog_source.dart';

void main() {
  test(
    'each app has isolated registrations and can start without a source',
    () async {
      final configured = AppDependencies(
        catalogSource: FixtureCatalogSource(() async => []),
      );
      final standalone = AppDependencies();
      addTearDown(standalone.dispose);
      addTearDown(configured.dispose);

      expect(standalone.catalogCubitFactory, isNull);
      expect(configured.catalogCubitFactory, isNotNull);
      expect(GetIt.instance.isRegistered<CatalogCubit>(), isFalse);
    },
  );

  test(
    'catalog routes share a repository but own independent Cubits',
    () async {
      final di = GetIt.asNewInstance();
      addTearDown(di.reset);
      final source = FixtureCatalogSource(() async => []);
      registerCatalogModule(di, source);

      expect(di<CatalogRepository>(), same(di<CatalogRepository>()));
      final first = di<CatalogCubit>();
      final second = di<CatalogCubit>();
      addTearDown(second.close);
      addTearDown(first.close);
      expect(second, isNot(same(first)));
      expect(source.calls, 0);
      await second.load();
      expect(source.calls, 1);
    },
  );
}
