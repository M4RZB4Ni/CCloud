import 'package:ccloud_client/core/domain/result.dart';

abstract interface class PlaybackAdapter {
  Future<Result<PlaybackSession>> open(Uri authorizedSource);
}

/// One player lifetime. The owner must dispose it when leaving playback.
abstract interface class PlaybackSession {
  Future<Result<void>> play();
  Future<Result<void>> pause();
  Future<Result<void>> seek(Duration position);
  Future<void> dispose();
}
