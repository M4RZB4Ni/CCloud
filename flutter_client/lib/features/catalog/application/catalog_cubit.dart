import 'package:bloc/bloc.dart';
import 'package:ccloud_client/core/domain/media_summary.dart';
import 'package:ccloud_client/core/domain/result.dart';

import '../domain/catalog_repository.dart';

sealed class CatalogState {
  const CatalogState();
}

final class CatalogInitial extends CatalogState {
  const CatalogInitial();
}

final class CatalogLoading extends CatalogState {
  const CatalogLoading();
}

final class CatalogEmpty extends CatalogState {
  const CatalogEmpty();
}

final class CatalogReady extends CatalogState {
  const CatalogReady(this.items);
  final List<MediaSummary> items;
}

final class CatalogFailure extends CatalogState {
  const CatalogFailure(this.failure);
  final Failure failure;
}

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
