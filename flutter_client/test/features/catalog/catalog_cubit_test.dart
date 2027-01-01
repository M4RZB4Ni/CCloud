import 'dart:async';

import 'package:ccloud_client/core/domain/enums/failure.dart';
import 'package:ccloud_client/core/domain/models/media_summary.dart';
import 'package:ccloud_client/core/domain/result.dart';
import 'package:ccloud_client/features/catalog/presentation/cubits/catalog_cubit.dart';
import 'package:ccloud_client/features/catalog/presentation/cubits/catalog_state.dart';
import 'package:ccloud_client/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository implements CatalogRepository {
  final response = Completer<Result<List<MediaSummary>>>();
  int calls = 0;

  @override
  Future<Result<List<MediaSummary>>> load() {
    calls++;
    return response.future;
  }
}

void main() {
  late _Repository repository;
  late CatalogCubit cubit;
  setUp(() {
    repository = _Repository();
    cubit = CatalogCubit(repository);
  });
  tearDown(() async {
    if (!cubit.isClosed) await cubit.close();
  });

  test(
    'suppresses overlapping loads and distinguishes empty results',
    () async {
      expect(cubit.state, isA<CatalogInitial>());
      final first = cubit.load();
      expect(cubit.state, isA<CatalogLoading>());
      await cubit.load();
      expect(repository.calls, 1);
      repository.response.complete(const Success([]));
      await first;
      expect(cubit.state, isA<CatalogEmpty>());
    },
  );

  test('forwards a failure without treating it as an empty catalog', () async {
    repository.response.complete(const Failed(Failure.invalidData));
    await cubit.load();
    expect((cubit.state as CatalogFailure).failure, Failure.invalidData);
  });

  test('ignores a late response and further loads after disposal', () async {
    final pending = cubit.load();
    await cubit.close();
    repository.response.complete(const Success([]));
    await pending;
    await cubit.load();
    expect(cubit.state, isA<CatalogLoading>());
    expect(repository.calls, 1);
  });
}
