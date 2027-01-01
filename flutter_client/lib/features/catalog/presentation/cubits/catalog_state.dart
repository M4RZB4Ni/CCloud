import 'package:ccloud_client/core/domain/enums/failure.dart';
import 'package:ccloud_client/core/domain/models/media_summary.dart';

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
