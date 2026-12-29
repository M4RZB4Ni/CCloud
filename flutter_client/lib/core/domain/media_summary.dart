enum MediaKind { movie, series }

/// The common identity and title used by both discovery and search.
final class MediaSummary {
  const MediaSummary({
    required this.id,
    required this.title,
    required this.kind,
  });

  final String id;
  final String title;
  final MediaKind kind;
}
