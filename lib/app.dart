import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'l10n.dart';
import 'log.dart';
import 'router/demo.dart';
import 'router/gateway.dart';
import 'router/models.dart';
import 'router/session.dart';
import 'router/speed.dart';
import 'security/bio.dart';
import 'store.dart';

/// Holds the whole live state of the app. Nothing here is persisted except through
/// [Settings] and [LocalCache], both local to the phone.
class App extends ChangeNotifier {
  App();

  Settings? settings;
  bool ready = false;
  bool scanning = false;
  bool demo = false;
  String? message;
  String localIp = '';

  RouterGateway? gateway;
  RouterInfo? info;
  List<WifiNetwork> wifi = <WifiNetwork>[];
  List<LanDevice> devices = <LanDevice>[];

  /// Biometric unlock state. [bioReady] means this phone has a fingerprint or
  /// face enrolled; [bioOn] means a router login is stored behind it.
  bool bioReady = false;
  bool bioOn = false;
  bool bioBusy = false;

  bool get isWeb => kIsWeb;

  L get l => L(settings?.arabic ?? true);

  bool get dark => settings?.dark ?? true;

  Future<void> init() async {
    settings = await Settings.load();
    await LocalCache.init();
    if (!kIsWeb) {
      try {
        final dir = await getApplicationDocumentsDirectory();
        GaLog.attach(File('${dir.path}/ga_rtr_log.txt'));
      } catch (_) {}
    }
    GaLog.add('app', 'start demo=${kIsWeb}');
    bioReady = await BioVault.available();
    bioOn = await BioVault.isOn();
    GaLog.add('bio', 'ready=$bioReady on=$bioOn platform=${BioVault.platformOk}');
    ready = true;
    notifyListeners();
    await refresh();
  }

  Future<void> setLang(bool arabic) async {
    await settings?.setLang(arabic);
    notifyListeners();
  }

  Future<void> setDark(bool dark) async {
    await settings?.setDark(dark);
    notifyListeners();
  }

  Future<void> refresh() async {
    scanning = true;
    notifyListeners();
    localIp = await SessionFactory.localIp();
    GaLog.add('scan', 'start local=$localIp saved=${settings?.routerIp}');
    try {
      final hint = (settings?.routerIp.isNotEmpty ?? false)
          ? settings!.routerIp
          : (localIp.isNotEmpty ? localIp : '');
      final found = await SessionFactory.discover(hint);
      GaLog.add('scan', 'candidates=${found.length}');
      gateway = null;
      if (found.isNotEmpty) {
        final best = found.firstWhere((d) => d.tr064, orElse: () => found.first);
        gateway = await SessionFactory.open(
            best, settings?.user ?? '', settings?.pass ?? '');
      }
      if (gateway == null) {
        demo = true;
        gateway = DemoGateway();
        GaLog.add('scan', 'no router answered, sample data in use');
      } else {
        demo = false;
      }
      await _reload();
    } catch (e) {
      GaLog.add('scan', 'error $e');
      demo = true;
      gateway = DemoGateway();
      await _reload();
    }
    scanning = false;
    notifyListeners();
  }

  Future<void> _reload() async {
    final g = gateway;
    if (g == null) return;
    info = await g.info();
    wifi = await g.wifi();
    devices = await g.devices();
    if (info != null && settings != null && !demo) {
      await settings!.saveRouter(
        ip: info!.gateway,
        model: info!.model,
        user: settings!.user,
        pass: settings!.pass,
        save: settings!.saveCreds,
      );
    }
    GaLog.add('router', 'model=${info?.model} protocol=${info?.protocol} '
        'wifi=${wifi.length} devices=${devices.length}');
  }

  Future<void> signIn(String ip, String user, String pass, bool save) async {
    scanning = true;
    notifyListeners();
    GaLog.add('login', 'attempt ip=$ip user=$user');
    try {
      final d = DiscoveryResult(
        baseUrl: 'http://$ip',
        descriptionUrl: 'http://$ip/rootDesc.xml',
        tr064Desc: '',
        gatewayIp: ip,
      );
      final g = await SessionFactory.open(d, user, pass);
      if (g != null) {
        gateway = g;
        demo = false;
        info = await g.info();
        if (info?.readable == true) {
          await settings!.saveRouter(ip: ip, model: info!.model, user: user, pass: pass, save: save);
          if (bioOn) {
            await BioVault.save(SavedLogin(ip: ip, user: user, pass: pass));
            GaLog.add('bio', 'saved login refreshed after sign-in');
          }
          wifi = await g.wifi();
          devices = await g.devices();
          message = null;
        } else {
          message = l.t('login_failed');
        }
      } else {
        message = l.t('login_failed');
      }
    } catch (e) {
      GaLog.add('login', 'error $e');
      message = l.t('login_failed');
    }
    scanning = false;
    notifyListeners();
  }

  /// Saves the router login behind the phone's biometrics. Called only after a
  /// sign-in that already succeeded, so the password is known to be good.
  Future<void> enableBio(String ip, String user, String pass) async {
    if (!bioReady) return;
    await BioVault.save(SavedLogin(ip: ip, user: user, pass: pass));
    bioOn = true;
    GaLog.add('bio', 'saved behind biometrics ip=$ip');
    notifyListeners();
  }

  Future<void> disableBio() async {
    await BioVault.wipe();
    bioOn = false;
    GaLog.add('bio', 'saved login deleted');
    notifyListeners();
  }

  /// Fingerprint / face first, then the stored login. Returns false when the
  /// prompt is refused or the router refuses the stored password, and the
  /// caller keeps the password form open.
  Future<bool> unlockWithBiometrics() async {
    if (bioBusy) return false;
    final saved = await BioVault.saved();
    if (saved == null) {
      bioOn = false;
      notifyListeners();
      return false;
    }
    bioBusy = true;
    notifyListeners();
    final passed = await BioVault.prompt(l.t('bio_prompt'));
    GaLog.add('bio', 'prompt passed=$passed');
    var ok = false;
    if (passed) {
      await signIn(saved.ip, saved.user, saved.pass, true);
      ok = message == null && !demo;
      GaLog.add('bio', 'unlock ok=$ok');
    }
    bioBusy = false;
    notifyListeners();
    return ok;
  }

  Future<Op> applyWifi(int index, {String? ssid, String? key, int? channel}) async {
    final op = await gateway!.applyWifi(index, ssid: ssid, key: key, channel: channel);
    GaLog.add('wifi', 'apply $index ok=${op.ok} ${op.message}');
    if (op.ok) {
      wifi = await gateway!.wifi();
      notifyListeners();
    }
    return op;
  }

  Future<Op> setBlocked(LanDevice d, bool blocked) async {
    final op = await gateway!.setBlocked(d.mac, blocked);
    GaLog.add('block', '${d.mac} $blocked ok=${op.ok}');
    if (op.ok) {
      devices = await gateway!.devices();
      notifyListeners();
    }
    return op;
  }

  Future<Op> setQuota(LanDevice d, int mb) async {
    final op = await gateway!.setQuota(d.mac, mb);
    GaLog.add('quota', '${d.mac} $mb ok=${op.ok}');
    if (op.ok) {
      await LocalCache.write({
        'quota_${d.mac}': mb,
      });
      d.quotaMb = mb;
      notifyListeners();
    }
    return op;
  }

  Future<Op> setTimeLimit(LanDevice d, int from, int to) async {
    final op = await gateway!.setTimeLimit(d.mac, from, to);
    GaLog.add('time', '${d.mac} $from-$to ok=${op.ok}');
    if (op.ok) {
      d.timeFromMinutes = from;
      d.timeToMinutes = to;
      notifyListeners();
    }
    return op;
  }

  Future<Op> setRateLimit(LanDevice d, int kbps) async {
    final op = await gateway!.setRateLimit(d.mac, kbps);
    GaLog.add('rate', '${d.mac} $kbps ok=${op.ok}');
    return op;
  }

  Future<SpeedResult> runSpeedTest(SpeedTick onTick) async {
    final res = await SessionFactory.runSpeedTest(onTick);
    GaLog.add('speed', 'mbps=${res.mbps.toStringAsFixed(1)} ping=${res.pingMs} '
        'bytes=${res.bytes} sample=${res.sample}');
    return res;
  }

  Future<void> signOutRouter() async {
    await settings?.clearRouter();
    await gateway?.close();
    gateway = null;
    info = null;
    notifyListeners();
    await refresh();
  }

  @override
  void dispose() {
    gateway?.close();
    super.dispose();
  }
}

final App app = App();
