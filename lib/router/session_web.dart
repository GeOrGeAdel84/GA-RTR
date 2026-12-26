import 'demo.dart';
import 'gateway.dart';
import 'models.dart';
import 'speed.dart';

/// Browser build: no raw sockets and no SOAP to the LAN, so the page runs on sample data.
/// The UI says so on every screen that shows a reading.
class SessionFactory {
  static Future<List<DiscoveryResult>> discover(String hintIp) async => <DiscoveryResult>[];

  static Future<RouterGateway?> open(DiscoveryResult d, String user, String pass) async =>
      DemoGateway();

  static Future<SpeedResult> runSpeedTest(SpeedTick onTick, {bool Function()? cancelled}) async {
    // A browser cannot open a socket to the router, and a sample number must never look like
    // a measurement, so the web build reports the sample run as a sample.
    const total = 12;
    for (var i = 1; i <= total; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final mbps = 85.4 * i / total;
      onTick(mbps, 12, i / total);
    }
    return const SpeedResult(85.4, 12, 0, sample: true);
  }

  static Future<String> localIp() async => '';
}
