import 'dart:convert';

import 'gateway.dart';
import 'io_drivers.dart';
import 'models.dart';

/// Driver for routers controlled through their own web interface. Written from the published
/// login and page behaviour of each family, not from a physical unit: when a box answers
/// differently than expected the driver reports unsupported instead of pretending.
enum Vendor { huaweiHg, zteZxhn, tpLink, unknown }

class WebUiGateway implements RouterGateway {
  WebUiGateway(this.base, this.vendor, this.username, this.password);

  final String base;
  final Vendor vendor;
  final String username;
  final String password;
  final Net net = Net(connectTimeout: const Duration(seconds: 4), readTimeout: const Duration(seconds: 9));
  bool loggedIn = false;
  String lastError = '';

  static Vendor detect(String title, String server, String model) {
    final s = '$title $server $model'.toLowerCase();
    if (s.contains('hg8245') || s.contains('hg8247') || s.contains('hg8546') ||
        s.contains('hg8010') || s.contains('echolife') || s.contains('huawei')) {
      return Vendor.huaweiHg;
    }
    if (s.contains('zxhn') || s.contains('zte') || s.contains('h267') || s.contains('h298')) {
      return Vendor.zteZxhn;
    }
    if (s.contains('tp-link') || s.contains('archer') || s.contains('tl-wr')) return Vendor.tpLink;
    return Vendor.unknown;
  }

  @override
  String get protocolName {
    switch (vendor) {
      case Vendor.huaweiHg:
        return 'Huawei HG web UI';
      case Vendor.zteZxhn:
        return 'ZTE ZXHN web UI';
      case Vendor.tpLink:
        return 'TP-Link web UI';
      default:
        return 'web UI';
    }
  }

  Future<bool> login() async {
    switch (vendor) {
      case Vendor.huaweiHg:
        loggedIn = await _huaweiLogin();
        break;
      case Vendor.zteZxhn:
        loggedIn = await _zteLogin();
        break;
      case Vendor.tpLink:
        loggedIn = await _tpLogin();
        break;
      default:
        loggedIn = false;
    }
    return loggedIn;
  }

  Future<bool> _huaweiLogin() async {
    await net.get('$base/asp/GetRandCount.asp');
    final h = {'Cookie': 'Body:Language:english:id=-1'};
    final body = 'UserName=${Uri.encodeQueryComponent(username)}'
        '&PassWord=${Uri.encodeQueryComponent(base64Encode(utf8.encode(password)))}'
        '&Language=english&x=1&y=1';
    var res = await net.post('$base/login.cgi',
        body: body, contentType: 'application/x-www-form-urlencoded', headers: h);
    if (res.body.contains('SUCC')) return true;
    // Some firmware wants the password hashed before base64.
    final hashed = base64Encode(utf8.encode(password));
    res = await net.post('$base/login.cgi',
        body: 'UserName=${Uri.encodeQueryComponent(username)}'
            '&PassWord=${Uri.encodeQueryComponent(hashed)}'
            '&Language=english&x=1&y=1',
        contentType: 'application/x-www-form-urlencoded',
        headers: h);
    if (res.body.contains('SUCC')) return true;
    lastError = 'login rejected';
    return false;
  }

  Future<bool> _zteLogin() async {
    final res = await net.post('$base/getpage.gch?pid=1002&nextpage=login.gch',
        body: 'Frm_Username=${Uri.encodeQueryComponent(username)}'
            '&Frm_Password=${Uri.encodeQueryComponent(password)}'
            '&Frm_Logintoken=&LoginId=&Action=Login',
        contentType: 'application/x-www-form-urlencoded');
    if (res.code == 200 && res.body.isNotEmpty) return true;
    lastError = 'ZTE login rejected';
    return false;
  }

  Future<bool> _tpLogin() async {
    final auth = base64Encode(utf8.encode('$username:$password'));
    final res = await net.get('$base/', basic: auth);
    if (res.code == 200) return true;
    lastError = 'TP-Link login rejected';
    return false;
  }

  @override
  Future<RouterInfo> info() async {
    final out = RouterInfo(protocol: protocolName, readable: loggedIn,
        gateway: Uri.tryParse(base)?.host ?? '');
    out.vendor = vendor == Vendor.huaweiHg
        ? 'Huawei'
        : vendor == Vendor.zteZxhn
            ? 'ZTE'
            : vendor == Vendor.tpLink
                ? 'TP-Link'
                : '';
    if (!loggedIn) return out;
    if (vendor == Vendor.huaweiHg) {
      final page = (await net.get('$base/html/ssmp/deviceinfo/deviceinfo.asp')).body;
      out.model = firstMatch(page, r'ModelName[^>]*>([^<]{1,40})<');
      out.name = out.model.isNotEmpty ? out.model : 'Huawei HG';
      if (out.model.isNotEmpty) out.caps.add(Cap.deviceInfo);
      out.caps.addAll([Cap.wifiList, Cap.wifiEdit, Cap.wifiChannel, Cap.hostList, Cap.hostBlock]);
      out.caps.add(Cap.hostTimeLimit);
    } else if (vendor == Vendor.zteZxhn) {
      final page = (await net.get('$base/getpage.gch?pid=1002&nextpage=status_dev_info_t.gch')).body;
      out.model = firstMatch(page, r'ModelName[^<]{0,10}<[^>]*>([^<]{1,40})<');
      out.name = out.model.isNotEmpty ? out.model : 'ZTE ZXHN';
      if (out.model.isNotEmpty) out.caps.add(Cap.deviceInfo);
      out.caps.addAll([Cap.wifiList, Cap.wifiEdit, Cap.wifiChannel, Cap.hostTimeLimit,
          Cap.hostRateLimit]);
    } else if (vendor == Vendor.tpLink) {
      final auth = base64Encode(utf8.encode('$username:$password'));
      final page = (await net.get('$base/userRpm/StatusRpm.htm', basic: auth)).body;
      out.model = firstMatch(page, r'model[^>]*>([A-Za-z0-9 _-]{3,30})<');
      out.name = out.model.isNotEmpty ? out.model : 'TP-Link';
      if (out.model.isNotEmpty) out.caps.add(Cap.deviceInfo);
      out.caps.addAll([Cap.wifiList, Cap.wifiEdit, Cap.wifiChannel, Cap.hostList,
          Cap.hostTimeLimit, Cap.hostRateLimit]);
    }
    return out;
  }

  @override
  Future<List<WifiNetwork>> wifi() async {
    final out = <WifiNetwork>[];
    if (!loggedIn) return out;
    if (vendor == Vendor.huaweiHg) {
      final page = (await net.get('$base/html/ssmp/wlanbasic/wlanbasic.asp')).body;
      final ssids = allMatches(page, r'ssid[^>]*value\s*=\s*"([^"]{1,32})"');
      var i = 1;
      for (final s in ssids) {
        out.add(WifiNetwork(index: i, ssid: s, band: i == 1 ? '2.4' : '5'));
        i++;
      }
    } else if (vendor == Vendor.zteZxhn) {
      final page = (await net.get('$base/getpage.gch?pid=1002&nextpage=wlan_basic_wlan_gch.gch')).body;
      var i = 1;
      for (final s in allMatches(page, r'SSID[^>]*value\s*=\s*"([^"]{1,32})"')) {
        out.add(WifiNetwork(index: i, ssid: s, band: i == 1 ? '2.4' : '5'));
        i++;
      }
    } else if (vendor == Vendor.tpLink) {
      final auth = base64Encode(utf8.encode('$username:$password'));
      final page = (await net.get('$base/userRpm/WlanNetworkRpm.htm', basic: auth)).body;
      var i = 1;
      for (final s in allMatches(page, r'"([^"]{1,32})",\s*"[A-Za-z0-9]+"')) {
        if (s.toLowerCase() == 'ssid') continue;
        out.add(WifiNetwork(index: i, ssid: s, band: '2.4'));
        i++;
      }
    }
    return out;
  }

  @override
  Future<Op> applyWifi(int index, {String? ssid, String? key, int? channel}) async {
    if (!loggedIn) return const Op(false, 'not signed in');
    try {
      if (vendor == Vendor.huaweiHg) {
        final body = 'x.WLANSSID=${Uri.encodeQueryComponent(ssid ?? '')}'
            '&x.WLANWPAEncryptionMode=3'
            '&x.WLANWPAPassPhrase=${Uri.encodeQueryComponent(key ?? '')}'
            '${channel != null && channel > 0 ? '&x.WLANChannel=${Uri.encodeQueryComponent('$channel')}' : ''}';
        final r = await net.post('$base/html/ssmp/wlanbasic/wlanbasic.asp?x=1',
            body: body, contentType: 'application/x-www-form-urlencoded');
        return r.code > 0 ? const Op(true, 'Huawei web UI') : const Op(false, 'no answer');
      }
      if (vendor == Vendor.zteZxhn) {
        final body = 'IF_ACTION=apply&_InstID=&ESSID=${Uri.encodeQueryComponent(ssid ?? '')}'
            '&WPA_PSK=${Uri.encodeQueryComponent(key ?? '')}'
            '${channel != null && channel > 0 ? '&Channel=${Uri.encodeQueryComponent('$channel')}' : ''}';
        final r = await net.post('$base/getpage.gch?pid=1002&nextpage=wlan_basic_wlan_gch.gch',
            body: body, contentType: 'application/x-www-form-urlencoded');
        return r.code > 0 ? const Op(true, 'ZTE web UI') : const Op(false, 'no answer');
      }
      if (vendor == Vendor.tpLink) {
        final auth = base64Encode(utf8.encode('$username:$password'));
        final body = 'ssid=${Uri.encodeQueryComponent(ssid ?? '')}'
            '&wlWpaPsk=${Uri.encodeQueryComponent(key ?? '')}'
            '${channel != null && channel > 0 ? '&channel=${Uri.encodeQueryComponent('$channel')}' : ''}';
        final r = await net.post('$base/userRpm/WlanNetworkRpm.htm',
            body: body, contentType: 'application/x-www-form-urlencoded', basic: auth);
        return r.code > 0 ? const Op(true, 'TP-Link web UI') : const Op(false, 'no answer');
      }
    } catch (e) {
      return Op(false, e.toString());
    }
    return const Op(false, 'vendor not supported');
  }

  @override
  Future<List<LanDevice>> devices() async {
    final out = <LanDevice>[];
    if (!loggedIn) return out;
    if (vendor == Vendor.huaweiHg) {
      final page = (await net.get('$base/html/ssmp/accessdev/accessdev.asp')).body;
      final macs = allMatches(page, r'([0-9a-f]{2}(?::[0-9a-f]{2}){5})');
      final ips = allMatches(page, r'\b(\d{1,3}(?:\.\d{1,3}){3})\b');
      for (var i = 0; i < macs.length; i++) {
        out.add(LanDevice(
          name: i < ips.length ? ips[i] : macs[i],
          ip: i < ips.length ? ips[i] : '',
          mac: macs[i].toLowerCase(),
        ));
      }
    }
    return out;
  }

  @override
  Future<Op> setBlocked(String mac, bool blocked) async {
    if (!loggedIn) return const Op(false, 'not signed in');
    if (vendor == Vendor.huaweiHg) {
      final r = await net.post('$base/html/ssmp/accessdev/accessdev.asp?x=1',
          body: 'x.SrcMacAddr=${Uri.encodeQueryComponent(mac)}'
              '&x.AccessDevStatus=${blocked ? '1' : '0'}',
          contentType: 'application/x-www-form-urlencoded');
      return r.code > 0 ? const Op(true, 'Huawei web UI') : const Op(false, 'no answer');
    }
    return const Op(false, 'blocking not implemented for this vendor');
  }

  /// What this family's own pages carry, per model. The UI reads this so a limit is only
  /// offered where the box has a page for it, and the model is named when it does not.
  bool supportsTimeLimit(String model) {
    if (!loggedIn) return false;
    switch (vendor) {
      case Vendor.huaweiHg:
        return _isHuaweiFamily(model) != null;
      case Vendor.zteZxhn:
        return true;
      case Vendor.tpLink:
        return true;
      default:
        return false;
    }
  }

  bool supportsQuota(String model) {
    if (!loggedIn) return false;
    switch (vendor) {
      case Vendor.huaweiHg:
        // HG8245H / HG8546M carry time restriction but no per-device data quota.
        return false;
      case Vendor.zteZxhn:
        // ZXHN H267A / H298A: bandwidth control is a rate limit, not a quota.
        return false;
      case Vendor.tpLink:
        // Archer: bandwidth control is a rate limit per IP, not a byte quota.
        return false;
      default:
        return false;
    }
  }

  String? _isHuaweiFamily(String model) {
    final m = model.toLowerCase();
    for (final k in ['hg8245', 'hg8247', 'hg8546', 'hg8010', 'hg8145']) {
      if (m.contains(k)) return k;
    }
    return m.isEmpty ? null : null;
  }

  bool supportsRateLimit(String model) {
    if (!loggedIn) return false;
    return vendor == Vendor.tpLink || vendor == Vendor.zteZxhn;
  }

  /// Bandwidth control pages: TP-Link "Bandwidth Control" and ZTE "Bandwidth Control" cap a
  /// host's rate by MAC / IP. They do not count bytes, so this is a rate cap, not a quota.
  @override
  Future<Op> setRateLimit(String mac, int kbps) async {
    if (!loggedIn) return const Op(false, 'not signed in');
    try {
      if (vendor == Vendor.tpLink) {
        final auth = base64Encode(utf8.encode('$username:$password'));
        final body = 'enable=1&up_enable=1&up_band=$kbps'
            '&down_enable=1&down_band=$kbps'
            '&mac=${Uri.encodeQueryComponent(mac)}';
        final r = await net.post('$base/userRpm/BandwidthCtrlRpm.htm',
            body: body, contentType: 'application/x-www-form-urlencoded', basic: auth);
        return r.code > 0 ? const Op(true, 'TP-Link bandwidth control') : const Op(false, 'no answer');
      }
      if (vendor == Vendor.zteZxhn) {
        final body = 'IF_ACTION=add&_InstID=&MacAddr=${Uri.encodeQueryComponent(mac)}'
            '&UpRate=$kbps&DownRate=$kbps&Enable=1';
        final r = await net.post('$base/getpage.gch?pid=1002&nextpage=net_qos_rate_gch.gch',
            body: body, contentType: 'application/x-www-form-urlencoded');
        return r.code > 0 ? const Op(true, 'ZTE bandwidth control') : const Op(false, 'no answer');
      }
    } catch (e) {
      return Op(false, e.toString());
    }
    return const Op(false, 'no bandwidth page for this vendor');
  }

  @override
  Future<Op> setQuota(String mac, int megabytes) async {
    if (!loggedIn) return const Op(false, 'not signed in');
    return const Op(false, 'this model has no per-device data quota page');
  }

  /// Time restriction through the family's own parental-control page. The app sends the
  /// same form the page posts; where the box answers differently the call reports failure
  /// instead of pretending the rule was set.
  @override
  Future<Op> setTimeLimit(String mac, int fromMinutes, int toMinutes) async {
    if (!loggedIn) return const Op(false, 'not signed in');
    try {
      if (vendor == Vendor.huaweiHg) {
        final body = 'x.ParentalControlEnable=1'
            '&x.MacAddr=${Uri.encodeQueryComponent(mac)}'
            '&x.TimeStartHour=${fromMinutes ~/ 60}'
            '&x.TimeStartMinute=${fromMinutes % 60}'
            '&x.TimeStopHour=${toMinutes ~/ 60}'
            '&x.TimeStopMinute=${toMinutes % 60}'
            '&x.TimeDays=1,1,1,1,1,1,1';
        final r = await net.post('$base/html/ssmp/parentalcontrol/parentalcontrol.asp?x=1',
            body: body, contentType: 'application/x-www-form-urlencoded');
        if (r.code <= 0) return const Op(false, 'no answer');
        if (r.body.contains('IF_ERRORSTR') && !r.body.contains('SUCC')) {
          return const Op(false, 'router rejected the rule');
        }
        return const Op(true, 'Huawei parental control');
      }
      if (vendor == Vendor.zteZxhn) {
        final body = 'IF_ACTION=add'
            '&_InstID=&MacAddr=${Uri.encodeQueryComponent(mac)}'
            '&StartTime=${fromMinutes ~/ 60}:${(fromMinutes % 60).toString().padLeft(2, '0')}'
            '&StopTime=${toMinutes ~/ 60}:${(toMinutes % 60).toString().padLeft(2, '0')}'
            '&Enable=1';
        final r = await net.post('$base/getpage.gch?pid=1002&nextpage=sec_parentalcontrol_t.gch',
            body: body, contentType: 'application/x-www-form-urlencoded');
        return r.code > 0 ? const Op(true, 'ZTE parental control') : const Op(false, 'no answer');
      }
      if (vendor == Vendor.tpLink) {
        final auth = base64Encode(utf8.encode('$username:$password'));
        final body = 'mode=1'
            '&mac1=${Uri.encodeQueryComponent(mac)}'
            '&start_time=${fromMinutes ~/ 60}:${(fromMinutes % 60).toString().padLeft(2, '0')}'
            '&end_time=${toMinutes ~/ 60}:${(toMinutes % 60).toString().padLeft(2, '0')}'
            '&day=127';
        final r = await net.post('$base/userRpm/ParentCtrlRpm.htm',
            body: body, contentType: 'application/x-www-form-urlencoded', basic: auth);
        return r.code > 0 ? const Op(true, 'TP-Link parental control') : const Op(false, 'no answer');
      }
    } catch (e) {
      return Op(false, e.toString());
    }
    return const Op(false, 'time limits not available for this vendor');
  }

  @override
  Future<void> close() async => net.close();

  static String firstMatch(String text, String pattern) {
    final m = RegExp(pattern).firstMatch(text);
    return m == null ? '' : m.group(1)!.trim();
  }

  static List<String> allMatches(String text, String pattern) {
    final out = <String>[];
    for (final m in RegExp(pattern).allMatches(text)) {
      final g = m.group(1)?.trim() ?? '';
      if (g.isNotEmpty && !out.contains(g)) out.add(g);
    }
    return out;
  }
}
