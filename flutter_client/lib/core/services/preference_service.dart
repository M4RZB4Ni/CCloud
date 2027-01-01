import 'package:ccloud_client/core/domain/result.dart';

/// Device-local, account-free settings. A missing key is a successful null read.
abstract interface class PreferenceService {
  Future<Result<String?>> read(String key);
  Future<Result<void>> write(String key, String value);
  Future<Result<void>> remove(String key);
}
