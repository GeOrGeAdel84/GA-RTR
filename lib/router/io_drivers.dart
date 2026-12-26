import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'gateway.dart';
import 'models.dart';

/// Tiny HTTP layer used by every driver. Cookies kept per driver instance.
class Net {
  Net({this.connectTimeout = const Duration(seconds: 3), this.readTimeout = const Duration(seconds: 7)});

  final Duration connectTimeout;
  final Duration readTimeout;
  final Map<String, String> _cookies = <String, String>{};
  HttpClient? _client;

  HttpClient get _c {
    _client ??= HttpClient()..connectionTimeout = connectTimeout;
    return _client!;
  }

  String? get cookieHeader {
    if (_cookies.isEmpty) return null;
    return _cookies.entries.map((e) => '${e.key}=${e.value}').join('; ');
  }

  Future<HttpClientResponse> _open(String method, String url,
      {String? body, String? contentType, String? basic, Map<String, String>? headers}) async {
    final uri = Uri.parse(url);
    final req = await _c.openUrl(method, uri).timeout(connectTimeout);
    req.followRedirects = true;
    req.headers.set('User-Agent', 'GA-RTR/1.0');
    final ck = cookieHeader;
    if (ck != null) req.headers.set('Cookie', ck);
    if (basic != null) req.headers.set('Authorization', 'Basic $basic');
    headers?.forEach((k, v) => req.headers.set(k, v));
    if (body != null) {
      final bytes = utf8.encode(body);
      req.headers.contentType = ContentType.parse(contentType ?? 'text/plain; charset=utf-8');
      req.headers.contentLength = bytes.length;
      req.add(bytes);
    }
    final res = await req.close().timeout(readTimeout);
    for (final c in res.cookies) {
      _cookies[c.name] = c.value;
    }
    return res;
  }

  Future<HttpResult> get(String url, {String? basic, Map<String, String>? headers}) async {
    try {
      final res = await _open('GET', url, basic: basic, headers: headers);
      return HttpResult(res.statusCode, await _read(res), url);
    } catch (e) {
      return HttpResult(-1, '', url, error: e.toString());
    }
  }

  Future<HttpResult> post(String url,
      {String? body, String? contentType, String? basic, Map<String, String>? headers}) async {
    try {
      final res = await _open('POST', url,
          body: body, contentType: contentType, basic: basic, headers: headers);
      return HttpResult(res.statusCode, await _read(res), url);
    } catch (e) {
      return HttpResult(-1, '', url, error: e.toString());
    }
  }

  Future<String> _read(HttpClientResponse res) async {
    try {
      return await utf8.decoder.bind(res).join().timeout(readTimeout);
    } catch (_) {
      return '';
    }
  }

  void close() {
    _client?.close(force: true);
    _client = null;
  }
}

class HttpResult {
  final int code;
  final String body;
  final String url;
  final String? error;
  const HttpResult(this.code, this.body, this.url, {this.error});

  bool get ok => code >= 200 && code < 400;
}

/// SOAP for UPnP IGD and TR-064.
class Soap {
  static String envelope(String serviceType, String action, Map<String, String> args) {
    final sb = StringBuffer();
    sb.write('<?xml version="1.0" encoding="utf-8"?>');
    sb.write('<s:Envelope xmlns:s="http://schemas.xmlsoap.org/soap/envelope/" '
        's:encodingStyle="http://schemas.xmlsoap.org/soap/encoding/"><s:Body>');
    sb.write('<u:$action xmlns:u="$serviceType">');
    args.forEach((k, v) => sb.write('<$k>${esc(v)}</$k>'));
    sb.write('</u:$action></s:Body></s:Envelope>');
    return sb.toString();
  }

  static String esc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');

  static Future<Map<String, String>> call(
      Net net, String controlUrl, String serviceType, String action,
      [Map<String, String> args = const {}]) async {
    final res = await net.post(controlUrl,
        body: envelope(serviceType, action, args),
        contentType: 'text/xml; charset="utf-8"',
        headers: {'SOAPAction': '"$serviceType#$action"'});
    return parseArgs(res.body);
  }

  static Map<String, String> parseArgs(String xml) {
    final out = <String, String>{};
    final re = RegExp(r'<([A-Za-z0-9_]+:)?([A-Za-z0-9_]+)[^>]*>([^<]*)</');
    for (final m in re.allMatches(xml)) {
      final name = m.group(2)!;
      final val = m.group(3)!.trim();
      if (val.isNotEmpty && !out.containsKey(name)) out[name] = val;
    }
    return out;
  }

  static String text(String xml, String tag) {
    final m = RegExp('<$tag[^>]*>([^<]*)</$tag>').firstMatch(xml);
    return m == null ? '' : m.group(1)!.trim();
  }

  static String attrText(String xml, String tag, String attr) {
    final m = RegExp('<$tag[^>]*$attr="([^"]*)"').firstMatch(xml);
    return m == null ? '' : m.group(1)!.trim();
  }
}

/// UPnP IGD: WAN address, status, counters, port mappings.
class UpnpGateway implements RouterGateway {
  UpnpGateway(this.descriptionUrl, this.gatewayIp);

  final String descriptionUrl;
  final String gatewayIp;
  final Net net = Net();
  String _control = '';
  String _serviceType = '';
  String _model = '';
  String _vendor = '';
  String _friendly = '';

  Future<bool> load() async {
    final res = await net.get(descriptionUrl);
    if (!res.ok || res.body.isEmpty) return false;
    _friendly = Soap.text(res.body, 'friendlyName');
    _model = Soap.text(res.body, 'modelName');
    if (_model.isEmpty) _model = Soap.text(res.body, 'modelNumber');
    _vendor = Soap.text(res.body, 'manufacturer');
    final base = baseOf(descriptionUrl);
    for (final want in ['WANIPConnection:1', 'WANPPPConnection:1', 'WANIPConnection:2']) {
      final services = RegExp(r'<service>(.*?)</service>', dotAll: true).allMatches(res.body);
      for (final s in services) {
        final block = s.group(1)!;
        final type = Soap.text(block, 'serviceType');
        if (!type.endsWith(want)) continue;
        final ctrl = Soap.text(block, 'controlURL');
        if (ctrl.isEmpty) continue;
        _control = resolve(base, ctrl);
        _serviceType = type;
        return true;
      }
    }
    return false;
  }

  @override
  String get protocolName => 'UPnP IGD';

  @override
  Future<RouterInfo> info() async {
    final out = RouterInfo(
      name: _friendly.isNotEmpty ? _friendly : _model,
      model: _model,
      vendor: _vendor,
      gateway: gatewayIp,
      protocol: 'UPnP IGD',
      readable: _model.isNotEmpty || _vendor.isNotEmpty,
    );
    if (_control.isNotEmpty) {
      final ip = await Soap.call(net, _control, _serviceType, 'GetExternalIPAddress');
      out.wanIp = ip['NewExternalIPAddress'] ?? '';
      final st = await Soap.call(net, _control, _serviceType, 'GetStatusInfo');
      out.wanStatus = st['NewConnectionStatus'] ?? '';
      final up = int.tryParse(st['NewUptime'] ?? '');
      if (up != null) out.uptimeSeconds = up;
      out.caps.addAll([Cap.wanStatus, Cap.portForward]);
    }
    if (out.readable) out.caps.add(Cap.deviceInfo);
    return out;
  }

  @override
  Future<List<WifiNetwork>> wifi() async => <WifiNetwork>[];

  @override
  Future<Op> applyWifi(int index, {String? ssid, String? key, int? channel}) async =>
      const Op(false, 'UPnP IGD cannot change Wi-Fi settings');

  @override
  Future<List<LanDevice>> devices() async => <LanDevice>[];

  @override
  Future<Op> setBlocked(String mac, bool blocked) async =>
      const Op(false, 'UPnP IGD has no device blocking');

  @override
  Future<Op> setQuota(String mac, int megabytes) async =>
      const Op(false, 'UPnP IGD has no quota control');

  @override
  Future<Op> setTimeLimit(String mac, int fromMinutes, int toMinutes) async =>
      const Op(false, 'UPnP IGD has no time limits');

  @override
  Future<Op> setRateLimit(String mac, int kbps) async =>
      const Op(false, 'UPnP IGD has no bandwidth control');

  @override
  Future<void> close() async => net.close();

  static String baseOf(String url) {
    final u = Uri.tryParse(url);
    if (u == null) return url;
    return '${u.scheme}://${u.host}${u.hasPort ? ':${u.port}' : ''}';
  }

  static String resolve(String base, String ref) {
    if (ref.startsWith('http')) return ref;
    if (ref.startsWith('/')) return '$base$ref';
    return '$base/$ref';
  }
}

/// TR-064: device info, WLAN config, host list.
class Tr064Gateway implements RouterGateway {
  Tr064Gateway(this.base, this.descUrl);

  final String base;
  final String descUrl;
  final Net net = Net();
  final Map<String, String> _control = <String, String>{};

  Future<bool> load() async {
    if (descUrl.isEmpty) return false;
    final res = await net.get(descUrl);
    if (!res.ok || res.body.isEmpty) return false;
    for (final m in RegExp(r'<service>(.*?)</service>', dotAll: true).allMatches(res.body)) {
      final block = m.group(1)!;
      final type = Soap.text(block, 'serviceType');
      final ctrl = Soap.text(block, 'controlURL');
      if (type.isEmpty || ctrl.isEmpty) continue;
      _control[type.replaceFirst('urn:dslforum-org:service:', '')] = UpnpGateway.resolve(base, ctrl);
    }
    return _control.isNotEmpty;
  }

  String? _service(String prefix) {
    for (final k in _control.keys) {
      if (k == prefix || k.startsWith(prefix)) return k;
    }
    return null;
  }

  Future<Map<String, String>> _call(String short, String action,
      [Map<String, String> args = const {}]) async {
    final ctrl = _control[short];
    if (ctrl == null) return <String, String>{};
    return Soap.call(net, ctrl, 'urn:dslforum-org:service:$short', action, args);
  }

  @override
  String get protocolName => 'TR-064';

  @override
  Future<RouterInfo> info() async {
    final out = RouterInfo(protocol: 'TR-064', gateway: Uri.tryParse(base)?.host ?? '');
    final dev = _service('DeviceInfo');
    if (dev != null) {
      final m = await _call(dev, 'GetInfo');
      out.vendor = m['NewManufacturerName'] ?? '';
      out.model = m['NewModelName'] ?? '';
      out.firmware = m['NewSoftwareVersion'] ?? '';
      out.name = out.model.isNotEmpty ? out.model : out.vendor;
      out.uptimeSeconds = int.tryParse(m['NewUptime'] ?? '') ?? -1;
      out.readable = out.model.isNotEmpty || out.vendor.isNotEmpty;
      if (out.readable) out.caps.add(Cap.deviceInfo);
    }
    final wan = _service('WANIPConnection') ?? _service('WANPPPConnection');
    if (wan != null) {
      final ip = await _call(wan, 'GetExternalIPAddress');
      out.wanIp = ip['NewExternalIPAddress'] ?? '';
      final st = await _call(wan, 'GetStatusInfo');
      out.wanStatus = st['NewConnectionStatus'] ?? '';
      out.caps.addAll([Cap.wanStatus, Cap.portForward]);
    }
    if (_service('WLANConfiguration') != null) {
      out.caps.addAll([Cap.wifiList, Cap.wifiEdit, Cap.wifiChannel]);
    }
    if (_service('Hosts') != null) out.caps.add(Cap.hostList);
    if (_service('DeviceConfig') != null) out.caps.add(Cap.reboot);
    return out;
  }

  @override
  Future<List<WifiNetwork>> wifi() async {
    final out = <WifiNetwork>[];
    final names = _control.keys.where((k) => k.startsWith('WLANConfiguration:')).toList()..sort();
    for (final service in names) {
      final idx = int.tryParse(service.split(':').last) ?? (names.indexOf(service) + 1);
      final m = await _call(service, 'GetInfo');
      final ssid = m['NewSSID'] ?? '';
      if (ssid.isEmpty && (m['NewEnable'] ?? '').isEmpty) continue;
      final n = WifiNetwork(index: idx, ssid: ssid);
      n.enabled = (m['NewEnable'] ?? '1') == '1';
      n.hidden = (m['NewSSIDAdvertisementEnabled'] ?? '1') == '0';
      n.channel = int.tryParse(m['NewChannel'] ?? '') ?? 0;
      n.band = n.channel > 14 ? '5' : '2.4';
      n.guest = ssid.toLowerCase().contains('guest');
      final keys = await _call(service, 'GetSecurityKeys');
      n.key = keys['NewPreSharedKey'] ?? '';
      out.add(n);
    }
    return out;
  }

  @override
  Future<Op> applyWifi(int index, {String? ssid, String? key, int? channel}) async {
    final service = _service('WLANConfiguration:$index') ?? _service('WLANConfiguration');
    if (service == null) return const Op(false, 'WLAN service not advertised');
    if (ssid != null && ssid.trim().isNotEmpty) {
      final r = await _call(service, 'SetSSID', {'NewSSID': ssid.trim()});
      if (r.isEmpty) return const Op(false, 'SetSSID rejected');
    }
    if (key != null && key.isNotEmpty) {
      final r = await _call(service, 'SetSecurityKeys', {
        'NewWEPKey0': '',
        'NewWEPKey1': '',
        'NewWEPKey2': '',
        'NewWEPKey3': '',
        'NewPreSharedKey': key,
      });
      if (r.isEmpty) return const Op(false, 'SetSecurityKeys rejected');
    }
    if (channel != null && channel > 0) {
      final r = await _call(service, 'SetChannel', {'NewChannel': '$channel'});
      if (r.isEmpty) return const Op(false, 'SetChannel rejected');
    }
    return const Op(true, 'TR-064');
  }

  @override
  Future<List<LanDevice>> devices() async {
    final out = <LanDevice>[];
    final hosts = _service('Hosts');
    if (hosts == null) return out;
    final cnt = await _call(hosts, 'GetHostNumberOfEntries');
    final n = int.tryParse(cnt['NewHostNumberOfEntries'] ?? '') ?? 0;
    for (var i = 0; i < n && i < 128; i++) {
      final h = await _call(hosts, 'GetGenericHostEntry', {'NewIndex': '$i'});
      final ip = h['NewIPAddress'] ?? '';
      final mac = h['NewMACAddress'] ?? '';
      if (ip.isEmpty && mac.isEmpty) continue;
      out.add(LanDevice(
        name: (h['NewHostName'] ?? '').isNotEmpty ? h['NewHostName']! : ip,
        ip: ip,
        mac: mac,
        type: guessType(h['NewHostName'] ?? ''),
        online: (h['NewActive'] ?? '1') != '0',
      ));
    }
    return out;
  }

  @override
  Future<Op> setBlocked(String mac, bool blocked) async =>
      const Op(false, 'TR-064 has no standard block action');

  @override
  Future<Op> setQuota(String mac, int megabytes) async =>
      const Op(false, 'TR-064 has no quota action');

  @override
  Future<Op> setTimeLimit(String mac, int fromMinutes, int toMinutes) async =>
      const Op(false, 'TR-064 has no time limit action');

  @override
  Future<Op> setRateLimit(String mac, int kbps) async =>
      const Op(false, 'TR-064 has no bandwidth control action');

  @override
  Future<void> close() async => net.close();

  static String guessType(String name) {
    final n = name.toLowerCase();
    if (n.contains('phone') || n.contains('iphone') || n.contains('android') || n.contains('redmi')) {
      return 'phone';
    }
    if (n.contains('laptop') || n.contains('pc') || n.contains('thinkpad') || n.contains('macbook')) {
      return 'laptop';
    }
    if (n.contains('tv') || n.contains('roku') || n.contains('chromecast')) return 'tv';
    if (n.contains('tablet') || n.contains('ipad')) return 'tablet';
    return 'device';
  }
}
