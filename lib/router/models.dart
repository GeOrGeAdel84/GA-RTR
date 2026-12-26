/// Shared model types. Pure Dart so they work on Android and in the browser.
enum Cap {
  deviceInfo,
  wanStatus,
  wifiList,
  wifiEdit,
  wifiChannel,
  hostList,
  hostBlock,
  hostQuota,
  hostTimeLimit,
  hostRateLimit,
  portForward,
  reboot,
}

class RouterInfo {
  String name;
  String model;
  String vendor;
  String firmware;
  String gateway;
  String protocol;
  String wanIp;
  String wanStatus;
  int uptimeSeconds;
  bool readable;
  bool demo;
  List<Cap> caps;

  RouterInfo({
    this.name = '',
    this.model = '',
    this.vendor = '',
    this.firmware = '',
    this.gateway = '',
    this.protocol = '',
    this.wanIp = '',
    this.wanStatus = '',
    this.uptimeSeconds = -1,
    this.readable = false,
    this.demo = false,
    List<Cap>? caps,
  }) : caps = caps ?? <Cap>[];

  bool has(Cap c) => caps.contains(c);

  RouterInfo copy() => RouterInfo(
        name: name,
        model: model,
        vendor: vendor,
        firmware: firmware,
        gateway: gateway,
        protocol: protocol,
        wanIp: wanIp,
        wanStatus: wanStatus,
        uptimeSeconds: uptimeSeconds,
        readable: readable,
        demo: demo,
        caps: List<Cap>.from(caps),
      );
}

class WifiNetwork {
  final int index;
  String ssid;
  String band;
  bool hidden;
  bool guest;
  bool enabled;
  String key;
  int channel;

  WifiNetwork({
    required this.index,
    required this.ssid,
    this.band = '',
    this.hidden = false,
    this.guest = false,
    this.enabled = true,
    this.key = '',
    this.channel = 0,
  });

  String get label => 'SSID$index';

  WifiNetwork copy() => WifiNetwork(
        index: index,
        ssid: ssid,
        band: band,
        hidden: hidden,
        guest: guest,
        enabled: enabled,
        key: key,
        channel: channel,
      );
}

class LanDevice {
  String name;
  String type;
  String ip;
  String mac;
  String ssid;
  bool blocked;
  bool online;
  int quotaMb;
  int timeFromMinutes;
  int timeToMinutes;

  LanDevice({
    required this.name,
    required this.ip,
    required this.mac,
    this.type = 'device',
    this.ssid = '',
    this.blocked = false,
    this.online = true,
    this.quotaMb = 0,
    this.timeFromMinutes = -1,
    this.timeToMinutes = -1,
  });
}

class Op {
  final bool ok;
  final String message;
  const Op(this.ok, this.message);

  static const Op unsupported = Op(false, 'unsupported');
}

class DiscoveryResult {
  String baseUrl;
  String descriptionUrl;
  String tr064Desc;
  String gatewayIp;
  String title;
  String model;
  String vendor;
  String server;
  bool igd;
  bool tr064;

  DiscoveryResult({
    this.baseUrl = '',
    this.descriptionUrl = '',
    this.tr064Desc = '',
    this.gatewayIp = '',
    this.title = '',
    this.model = '',
    this.vendor = '',
    this.server = '',
    this.igd = false,
    this.tr064 = false,
  });

  bool get found => baseUrl.isNotEmpty;
}
