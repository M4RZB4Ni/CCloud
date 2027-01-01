import 'package:bloc/bloc.dart';
import 'package:ccloud_client/core/domain/result.dart';

import '../../domain/repositories/catalog_repository.dart';
import 'catalog_state.dart';

final class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit(this._repository) : super(const CatalogInitial());

  final CatalogRepository _repository;

  Future<void> load() async {
    if (isClosed || state is CatalogLoading) return;

    emit(const CatalogLoading());
    final result = await _repository.load();
    if (isClosed) return;

    emit(switch (result) {
      Success(value: final items) when items.isEmpty => const CatalogEmpty(),
      Success(value: final items) => CatalogReady(items),
      Failed(:final failure) => CatalogFailure(failure),
    });
  }
}
