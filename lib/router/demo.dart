import 'gateway.dart';
import 'models.dart';

/// Sample data used by the browser build and whenever no router answered. Every screen that
/// shows it says so: the home card carries a demo badge and the router card is not presented
/// as a live reading.
class DemoGateway implements RouterGateway {
  DemoGateway();

  @override
  String get protocolName => 'sample';

  final List<WifiNetwork> _wifi = <WifiNetwork>[
    WifiNetwork(index: 1, ssid: 'HomeWiFi', band: '2.4', channel: 6),
    WifiNetwork(index: 2, ssid: 'HomeWiFi-5G', band: '5', channel: 44),
    WifiNetwork(index: 3, ssid: 'Guest', band: '2.4', hidden: true, guest: true, channel: 11),
  ];

  final List<LanDevice> _devices = <LanDevice>[
    LanDevice(name: 'هاتف', ip: '192.168.1.10', mac: 'AA:BB:CC:11:22:33', type: 'phone', ssid: 'SSID1'),
    LanDevice(name: 'حاسوب محمول', ip: '192.168.1.11', mac: 'AA:BB:CC:44:55:66', type: 'laptop', ssid: 'SSID1'),
    LanDevice(name: 'تلفاز ذكي', ip: '192.168.1.12', mac: 'AA:BB:CC:77:88:99', type: 'tv', ssid: 'SSID2'),
    LanDevice(name: 'جهاز لوحي', ip: '192.168.1.13', mac: 'AA:BB:CC:AA:BB:CC', type: 'tablet', ssid: 'SSID1'),
  ];

  @override
  Future<RouterInfo> info() async => RouterInfo(
        name: 'DN8245V-56',
        model: 'DN8245V-56',
        vendor: 'Huawei',
        firmware: 'V5R019C20S150 (sample)',
        gateway: '192.168.1.1',
        protocol: 'sample',
        wanIp: '197.44.18.23',
        wanStatus: 'Connected',
        uptimeSeconds: 93720,
        readable: true,
        demo: true,
        // A Vodafone/Orange Huawei ONT: device info, Wi-Fi, host list, cut and time limit.
        // It has no per-device byte quota and no rate cap, so the demo must not show them.
        caps: [
          Cap.deviceInfo,
          Cap.wanStatus,
          Cap.wifiList,
          Cap.wifiEdit,
          Cap.wifiChannel,
          Cap.hostList,
          Cap.hostBlock,
          Cap.hostTimeLimit,
          Cap.portForward,
          Cap.reboot,
        ],
      );

  @override
  Future<List<WifiNetwork>> wifi() async => _wifi.map((e) => e.copy()).toList();

  @override
  Future<Op> applyWifi(int index, {String? ssid, String? key, int? channel}) async {
    final n = _wifi.firstWhere((e) => e.index == index, orElse: () => _wifi.first);
    if (ssid != null && ssid.isNotEmpty) n.ssid = ssid;
    if (key != null && key.isNotEmpty) n.key = key;
    if (channel != null && channel > 0) n.channel = channel;
    return const Op(true, 'sample');
  }

  @override
  Future<List<LanDevice>> devices() async => _devices.map((e) => LanDevice(
        name: e.name,
        ip: e.ip,
        mac: e.mac,
        type: e.type,
        ssid: e.ssid,
        blocked: e.blocked,
        online: e.online,
        quotaMb: e.quotaMb,
        timeFromMinutes: e.timeFromMinutes,
        timeToMinutes: e.timeToMinutes,
      )).toList();

  LanDevice _find(String mac) =>
      _devices.firstWhere((e) => e.mac == mac, orElse: () => _devices.first);

  @override
  Future<Op> setBlocked(String mac, bool blocked) async {
    _find(mac).blocked = blocked;
    return const Op(true, 'sample');
  }

  @override
  Future<Op> setQuota(String mac, int megabytes) async =>
      const Op(false, 'this model has no per-device data quota page');

  @override
  Future<Op> setTimeLimit(String mac, int fromMinutes, int toMinutes) async {
    final d = _find(mac);
    d.timeFromMinutes = fromMinutes;
    d.timeToMinutes = toMinutes;
    return const Op(true, 'sample');
  }

  @override
  Future<Op> setRateLimit(String mac, int kbps) async =>
      const Op(false, 'this model has no bandwidth control page');

  @override
  Future<void> close() async {}
}
