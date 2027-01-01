import 'package:ccloud_client/core/domain/models/media_summary.dart';
import 'package:ccloud_client/core/domain/result.dart';

abstract interface class CatalogRepository {
  Future<Result<List<MediaSummary>>> load();
}
