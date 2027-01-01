import 'package:ccloud_client/core/domain/result.dart';

import 'playback_session.dart';

abstract interface class PlaybackAdapter {
  Future<Result<PlaybackSession>> open(Uri authorizedSource);
}
