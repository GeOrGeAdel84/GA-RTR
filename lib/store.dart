import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Everything is local. Settings live in a key/value file, cached router reads in one JSON
/// file. There is no database, no backend and nothing uploaded anywhere.
class Settings extends ChangeNotifier {
  Settings(this._sp);

  final SharedPreferences _sp;

  static Future<Settings> load() async => Settings(await SharedPreferences.getInstance());

  bool get arabic => _sp.getString('lang') != 'en';
  bool get dark => _sp.getBool('dark') ?? true;
  String get routerIp => _sp.getString('ip') ?? '';
  String get model => _sp.getString('model') ?? '';
  String get user => _sp.getString('user') ?? '';
  bool get saveCreds => _sp.getBool('save_creds') ?? false;
  String get pass => saveCreds ? (_sp.getString('pass') ?? '') : '';

  Future<void> setLang(bool arabic) async {
    await _sp.setString('lang', arabic ? 'ar' : 'en');
    notifyListeners();
  }

  Future<void> setDark(bool dark) async {
    await _sp.setBool('dark', dark);
    notifyListeners();
  }

  Future<void> saveRouter({
    required String ip,
    required String model,
    required String user,
    required String pass,
    required bool save,
  }) async {
    await _sp.setString('ip', ip);
    await _sp.setString('model', model);
    await _sp.setString('user', user);
    await _sp.setBool('save_creds', save);
    if (save) {
      await _sp.setString('pass', pass);
    } else {
      await _sp.remove('pass');
    }
    notifyListeners();
  }

  Future<void> clearRouter() async {
    for (final k in ['ip', 'model', 'user', 'pass']) {
      await _sp.remove(k);
    }
    notifyListeners();
  }
}

/// Small JSON cache for router reads and per-device rules. A plain file, not a database.
class LocalCache {
  LocalCache._();

  static File? _file;

  static Future<void> init() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      _file = File('${dir.path}/ga_rtr_cache.json');
    } catch (_) {}
  }

  static Future<Map<String, dynamic>> read() async {
    final f = _file;
    if (f == null || !await f.exists()) return <String, dynamic>{};
    try {
      final txt = await f.readAsString();
      if (txt.trim().isEmpty) return <String, dynamic>{};
      return jsonDecode(txt) as Map<String, dynamic>;
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  static Future<void> write(Map<String, dynamic> data) async {
    final f = _file;
    if (f == null) return;
    try {
      await f.writeAsString(jsonEncode(data), flush: true);
    } catch (_) {}
  }

  static Future<void> clear() async {
    final f = _file;
    if (f != null && await f.exists()) await f.delete();
  }
}
