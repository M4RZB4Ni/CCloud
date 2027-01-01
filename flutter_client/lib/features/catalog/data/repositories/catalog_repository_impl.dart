import 'package:ccloud_client/core/domain/enums/failure.dart';
import 'package:ccloud_client/core/domain/models/media_summary.dart';
import 'package:ccloud_client/core/domain/result.dart';

import '../../domain/repositories/catalog_repository.dart';
import '../datasources/catalog_data_source.dart';
import '../mappers/catalog_item_mapper.dart';

final class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(this._source);
  final CatalogDataSource _source;

  @override
  Future<Result<List<MediaSummary>>> load() async {
    try {
      final records = await _source.load();
      return Success(
        List.unmodifiable(records.map((record) => record.toDomain())),
      );
    } on FormatException {
      return const Failed(Failure.invalidData);
    } on Exception {
      return const Failed(Failure.unavailable);
    }
  }
}
