import 'dart:async';
import 'dart:io';

import 'gateway.dart';
import 'io_discovery.dart';
import 'io_drivers.dart';
import 'io_webui.dart';
import 'models.dart';
import 'speed.dart';

/// Merges the drivers that answered. A capability is only advertised when the driver that
/// answered actually supports it.
class MergedGateway implements RouterGateway {
  MergedGateway(this.igd, this.tr064, this.web, this.disc);

  final UpnpGateway? igd;
  final Tr064Gateway? tr064;
  final WebUiGateway? web;
  final DiscoveryResult disc;
  final List<String> log = <String>[];

  @override
  String get protocolName {
    final parts = <String>[];
    if (web != null) parts.add(web!.protocolName);
    if (tr064 != null) parts.add(tr064!.protocolName);
    if (igd != null) parts.add(igd!.protocolName);
    return parts.join(' + ');
  }

  @override
  Future<RouterInfo> info() async {
    final out = RouterInfo(
      name: disc.title,
      model: disc.model,
      vendor: disc.vendor,
      gateway: disc.gatewayIp,
    );
    final parts = <RouterInfo>[];
    if (web != null) parts.add(await web!.info());
    if (tr064 != null) parts.add(await tr064!.info());
    if (igd != null) parts.add(await igd!.info());
    for (final p in parts) {
      if (out.model.isEmpty) out.model = p.model;
      if (out.vendor.isEmpty) out.vendor = p.vendor;
      if (out.firmware.isEmpty) out.firmware = p.firmware;
      if (out.wanIp.isEmpty) out.wanIp = p.wanIp;
      if (out.wanStatus.isEmpty) out.wanStatus = p.wanStatus;
      if (out.uptimeSeconds < 0) out.uptimeSeconds = p.uptimeSeconds;
      for (final c in p.caps) {
        if (!out.caps.contains(c)) out.caps.add(c);
      }
      out.readable = out.readable || p.readable;
    }
    if (out.name.isEmpty) out.name = out.model;
    out.protocol = protocolName;
    return out;
  }

  @override
  Future<List<WifiNetwork>> wifi() async {
    if (tr064 != null) {
      final list = await tr064!.wifi();
      if (list.isNotEmpty) return list;
    }
    if (web != null) return web!.wifi();
    return <WifiNetwork>[];
  }

  @override
  Future<Op> applyWifi(int index, {String? ssid, String? key, int? channel}) async {
    if (tr064 != null) {
      final op = await tr064!.applyWifi(index, ssid: ssid, key: key, channel: channel);
      if (op.ok) return op;
    }
    if (web != null) return web!.applyWifi(index, ssid: ssid, key: key, channel: channel);
    return const Op(false, 'no driver can change Wi-Fi on this router');
  }

  @override
  Future<List<LanDevice>> devices() async {
    if (tr064 != null) {
      final list = await tr064!.devices();
      if (list.isNotEmpty) return list;
    }
    if (web != null) return web!.devices();
    return <LanDevice>[];
  }

  @override
  Future<Op> setBlocked(String mac, bool blocked) async {
    if (web != null) return web!.setBlocked(mac, blocked);
    if (tr064 != null) return tr064!.setBlocked(mac, blocked);
    return const Op(false, 'no driver can block devices on this router');
  }

  @override
  Future<Op> setQuota(String mac, int megabytes) async {
    if (web != null) return web!.setQuota(mac, megabytes);
    return const Op(false, 'no driver can set a data limit on this router');
  }

  @override
  Future<Op> setTimeLimit(String mac, int fromMinutes, int toMinutes) async {
    if (web != null) return web!.setTimeLimit(mac, fromMinutes, toMinutes);
    return const Op(false, 'no driver can set a time limit on this router');
  }

  @override
  Future<Op> setRateLimit(String mac, int kbps) async {
    if (web != null) return web!.setRateLimit(mac, kbps);
    return const Op(false, 'no driver can cap bandwidth on this router');
  }

  @override
  Future<void> close() async {
    await igd?.close();
    await tr064?.close();
    await web?.close();
  }
}

/// Entry points the UI uses. Same API on the browser build.
class SessionFactory {
  static Future<List<DiscoveryResult>> discover(String hintIp) => Discovery.scan(hintIp);

  static Future<MergedGateway?> open(DiscoveryResult d, String user, String pass) async {
    UpnpGateway? igd;
    Tr064Gateway? tr064;
    WebUiGateway? web;

    if (d.descriptionUrl.isNotEmpty) {
      final g = UpnpGateway(d.descriptionUrl, d.gatewayIp);
      if (await g.load()) {
        igd = g;
      } else {
        await g.close();
      }
    }
    if (d.tr064Desc.isNotEmpty) {
      final base = d.tr064Desc.contains(':49000')
          ? UpnpGateway.baseOf(d.tr064Desc)
          : 'http://${d.gatewayIp}';
      final g = Tr064Gateway(base, d.tr064Desc);
      if (await g.load()) {
        tr064 = g;
      } else {
        await g.close();
      }
    }
    if (user.isNotEmpty) {
      final vendor = WebUiGateway.detect(d.title, d.server, d.model);
      if (vendor != Vendor.unknown) {
        final g = WebUiGateway(d.baseUrl, vendor, user, pass);
        if (await g.login()) {
          web = g;
        } else {
          await g.close();
        }
      }
    }
    if (igd == null && tr064 == null && web == null) return null;
    return MergedGateway(igd, tr064, web, d);
  }

  /// Real measurement: bytes pulled from a public endpoint over the current connection.
  static Future<SpeedResult> runSpeedTest(SpeedTick onTick, {bool Function()? cancelled}) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    double ping = -1;
    try {
      for (var i = 0; i < 3; i++) {
        final sw = Stopwatch()..start();
        try {
          final req = await client
              .getUrl(Uri.parse('https://speed.cloudflare.com/__down?bytes=0'))
              .timeout(const Duration(seconds: 6));
          final res = await req.close().timeout(const Duration(seconds: 8));
          await res.drain<void>();
          sw.stop();
          final ms = sw.elapsedMilliseconds.toDouble();
          if (ping < 0 || ms < ping) ping = ms;
          onTick(0, ping, 0);
        } catch (_) {
          break;
        }
      }
      var bytes = 0;
      final sw = Stopwatch()..start();
      final req = await client
          .getUrl(Uri.parse('https://speed.cloudflare.com/__down?bytes=25000000'))
          .timeout(const Duration(seconds: 8));
      final res = await req.close();
      var lastTick = 0;
      await for (final chunk in res) {
        bytes += chunk.length;
        final ms = sw.elapsedMilliseconds;
        if (ms > 12000) break;
        if (ms - lastTick > 200) {
          lastTick = ms;
          final mbps = bytes * 8 / 1000000 / (ms / 1000);
          onTick(mbps, ping, (bytes / 25000000).clamp(0, 1).toDouble());
        }
        if (cancelled != null && cancelled()) break;
      }
      sw.stop();
      final mbps = bytes * 8 / 1000000 / (sw.elapsedMilliseconds / 1000);
      return SpeedResult(mbps, ping < 0 ? 0 : ping, bytes);
    } finally {
      client.close(force: true);
    }
  }

  static Future<String> localIp() async {
    try {
      final interfaces = await NetworkInterface.list(type: InternetAddressType.IPv4);
      for (final i in interfaces) {
        for (final a in i.addresses) {
          if (!a.isLoopback) return a.address;
        }
      }
    } catch (_) {}
    return '';
  }
}
