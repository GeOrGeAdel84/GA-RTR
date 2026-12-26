import 'models.dart';

/// One driver per protocol. Nothing here invents a result: work a router cannot do returns
/// an unsupported Op and the UI says so.
abstract class RouterGateway {
  String get protocolName;

  Future<RouterInfo> info();

  Future<List<WifiNetwork>> wifi();

  Future<Op> applyWifi(int index, {String? ssid, String? key, int? channel});

  Future<List<LanDevice>> devices();

  Future<Op> setBlocked(String mac, bool blocked);

  Future<Op> setQuota(String mac, int megabytes);

  Future<Op> setTimeLimit(String mac, int fromMinutes, int toMinutes);

  /// Per-device bandwidth cap in kbps, for boxes that carry a rate limit instead of a byte quota.
  Future<Op> setRateLimit(String mac, int kbps);

  Future<void> close();
}
