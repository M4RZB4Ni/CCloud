import 'dart:async';

import 'package:ccloud_client/core/domain/enums/failure.dart';
import 'package:ccloud_client/core/domain/enums/media_kind.dart';
import 'package:ccloud_client/core/domain/models/media_summary.dart';
import 'package:ccloud_client/core/domain/result.dart';
import 'package:ccloud_client/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fixtures/catalog_source.dart';

void main() {
  test(
    'maps normalized records to an immutable batch of domain entities',
    () async {
      final source = FixtureCatalogSource(
        () async => [syntheticMovie, syntheticSeries],
      );
      final result = await CatalogRepositoryImpl(source).load();
      final items = (result as Success<List<MediaSummary>>).value;
      expect(items.map((item) => (item.id, item.title, item.kind)), [
        ('m1', 'Paper Moons', MediaKind.movie),
        ('s1', 'Orbit Nine', MediaKind.series),
      ]);
      expect(items.clear, throwsUnsupportedError);
    },
  );

  test('rejects the whole batch when a record is malformed', () async {
    for (final record in <Object?>[
      null,
      {'title': 'Missing fields'},
      {...syntheticMovie, 'id': 42},
      {...syntheticMovie, 'id': '  '},
      {...syntheticMovie, 'title': ''},
      {...syntheticMovie, 'kind': 'other'},
      {...syntheticMovie, 'id': 'a' * 257},
      {...syntheticMovie, 'title': 'b' * 513},
    ]) {
      final source = FixtureCatalogSource(() async => [syntheticMovie, record]);
      final result = await CatalogRepositoryImpl(source).load();
      expect((result as Failed).failure, Failure.invalidData);
    }
  });

  test('transport exceptions only expose the availability category', () async {
    final source = FixtureCatalogSource(
      () async => throw TimeoutException('sensitive input'),
    );
    final result = await CatalogRepositoryImpl(source).load();
    expect((result as Failed).failure, Failure.unavailable);
  });
}
