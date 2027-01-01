import 'package:ccloud_client/core/domain/enums/media_kind.dart';
import 'package:ccloud_client/core/domain/models/media_summary.dart';

import '../dtos/catalog_item_dto.dart';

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
