import 'package:ccloud_client/core/domain/media_summary.dart';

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

extension CatalogItemMapper on CatalogItemDto {
  MediaSummary toDomain() {
    final cleanedId = id.trim();
    final cleanedTitle = title.trim();
    if (cleanedId.isEmpty ||
        id.length > 256 ||
        cleanedTitle.isEmpty ||
        title.length > 512) {
      throw const FormatException('Invalid catalog identity or title');
    }
    return MediaSummary(
      id: cleanedId,
      title: cleanedTitle,
      kind: switch (kind) {
        'movie' => MediaKind.movie,
        'series' => MediaKind.series,
        _ => throw const FormatException('Unknown media kind'),
      },
    );
  }
}
