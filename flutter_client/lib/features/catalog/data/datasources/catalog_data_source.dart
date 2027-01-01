import '../dtos/catalog_item_dto.dart';

/// Sources decode their own transport format before returning a batch.
/// Report malformed records with FormatException. Other source exceptions
/// are mapped to a sanitized availability failure by the repository.
abstract interface class CatalogDataSource {
  Future<List<CatalogItemDto>> load();
}
