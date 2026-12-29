import 'package:ccloud_client/core/domain/result.dart';

/// Success means the platform accepted the request, not that a file was saved.
abstract interface class DownloadAdapter {
  Future<Result<void>> request(Uri authorizedSource);
}
