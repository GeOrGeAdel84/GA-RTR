import 'dart:async';
import 'dart:io';

import 'io_drivers.dart';
import 'models.dart';

/// Finds the router on the local network: SSDP first, then the usual gateway addresses.
class Discovery {
  static const commonGateways = <String>[
    '192.168.1.1',
    '192.168.0.1',
    '192.168.1.254',
    '192.168.100.1',
    '192.168.8.1',
    '192.168.2.1',
    '192.168.1.20',
    '10.0.0.1',
  ];

  static const descPaths = <String>[
    '/rootDesc.xml',
    '/description.xml',
    '/upnp/description.xml',
    '/tr64desc.xml',
    '/tr064/tr64desc.xml',
  ];

  static const ssdpTargets = <String>[
    'urn:schemas-upnp-org:device:InternetGatewayDevice:1',
    'urn:schemas-upnp-org:device:InternetGatewayDevice:2',
    'urn:dslforum-org:device:InternetGatewayDevice:1',
  ];

  static Future<List<String>> ssdp({int timeoutMs = 1600}) async {
    final found = <String>{};
    RawDatagramSocket? socket;
    try {
      socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      socket.broadcastEnabled = true;
      final group = InternetAddress('239.255.255.250');
      for (final target in ssdpTargets) {
        final msg = 'M-SEARCH * HTTP/1.1\r\nHOST: 239.255.255.250:1900\r\n'
            'MAN: "ssdp:discover"\r\nMX: 2\r\nST: $target\r\n\r\n';
        socket.send(msg.codeUnits, group, 1900);
      }
      final done = Completer<void>();
      final sub = socket.listen((event) {
        if (event != RawSocketEvent.read) return;
        final dg = socket!.receive();
        if (dg == null) return;
        final text = String.fromCharCodes(dg.data);
        for (final line in text.split('\r\n')) {
          final i = line.indexOf(':');
          if (i > 0 && line.substring(0, i).trim().toLowerCase() == 'location') {
            found.add(line.substring(i + 1).trim());
          }
        }
      });
      Timer(Duration(milliseconds: timeoutMs), () {
        if (!done.isCompleted) done.complete();
      });
      await done.future;
      await sub.cancel();
    } catch (_) {
      // No multicast on this network: the address probes below still run.
    } finally {
      socket?.close();
    }
    return found.toList();
  }

  static Future<DiscoveryResult> identify(String url) async {
    final r = DiscoveryResult();
    if (url.isEmpty) return r;
    final net = Net(connectTimeout: const Duration(milliseconds: 900),
        readTimeout: const Duration(milliseconds: 1800));
    final res = await net.get(url);
    net.close();
    if (!res.ok || res.body.isEmpty) return r;
    r.descriptionUrl = url;
    r.baseUrl = UpnpGateway.baseOf(url);
    r.gatewayIp = Uri.tryParse(url)?.host ?? '';
    final body = res.body;
    r.title = Soap.text(body, 'friendlyName');
    r.model = Soap.text(body, 'modelName');
    if (r.model.isEmpty) r.model = Soap.text(body, 'modelNumber');
    r.vendor = Soap.text(body, 'manufacturer');
    r.igd = Soap.text(body, 'deviceType').contains('InternetGatewayDevice');
    r.tr064 = body.contains('dslforum-org');
    if (r.title.isEmpty) r.title = r.model.isNotEmpty ? r.model : r.gatewayIp;
    if (!r.tr064) {
      final probe = Net(connectTimeout: const Duration(milliseconds: 900),
          readTimeout: const Duration(milliseconds: 1800));
      for (final base in ['http://${r.gatewayIp}:49000', 'http://${r.gatewayIp}']) {
        for (final p in ['/tr64desc.xml', '/tr064/tr64desc.xml']) {
          final d = await probe.get('$base$p');
          if (d.ok && d.body.contains('dslforum-org')) {
            r.tr064 = true;
            r.tr064Desc = '$base$p';
            if (r.model.isEmpty) r.model = Soap.text(d.body, 'modelName');
            break;
          }
        }
        if (r.tr064) break;
      }
      probe.close();
    }
    return r;
  }

  /// Scan: the hint address first, then SSDP answers, then the usual gateways.
  static Future<List<DiscoveryResult>> scan(String hintIp) async {
    final urls = <String>{};
    if (hintIp.isNotEmpty) urls.add('http://$hintIp/rootDesc.xml');
    for (final loc in await ssdp()) {
      urls.add(loc);
    }
    for (final gw in commonGateways) {
      urls.add('http://$gw/rootDesc.xml');
      urls.add('http://$gw/');
    }
    final results = await Future.wait(urls.map(identify));
    final out = <DiscoveryResult>[];
    final hosts = <String>{};
    for (final r in results) {
      if (!r.found) continue;
      if (!hosts.add(r.gatewayIp)) continue;
      out.add(r);
    }
    return out;
  }
}
