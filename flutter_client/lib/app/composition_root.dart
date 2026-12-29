import 'package:ccloud_client/features/catalog/data/catalog_data_source.dart';
import 'package:ccloud_client/features/catalog/data/catalog_repository_impl.dart';
import 'package:ccloud_client/features/catalog/domain/catalog_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';

/// No live provider is configured yet. Only callers with a source load data.
Widget composeApp({CatalogDataSource? catalogSource}) {
  if (catalogSource == null) return const CCloudApp();

  return RepositoryProvider<CatalogRepository>(
    key: ObjectKey(catalogSource),
    create: (_) => CatalogRepositoryImpl(catalogSource),
    child: const CCloudApp(),
  );
}
