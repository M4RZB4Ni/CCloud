/// Normalized input, independent of any provider's wire format.
final class CatalogItemDto {
  const CatalogItemDto({
    required this.id,
    required this.title,
    required this.kind,
  });

  final String id;
  final String title;
  final String kind;

  factory CatalogItemDto.fromJson(Object? record) {
    if (record case {
      'id': String id,
      'title': String title,
      'kind': String kind,
    }) {
      return CatalogItemDto(id: id, title: title, kind: kind);
    }
    throw const FormatException('Invalid catalog record');
  }
}
