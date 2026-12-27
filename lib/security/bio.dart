import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

/// One router login kept for the biometric unlock.
class SavedLogin {
  const SavedLogin({required this.ip, required this.user, required this.pass});

  final String ip;
  final String user;
  final String pass;
}

/// Router credentials behind the phone's own lock: fingerprint on Android,
/// Face ID / Touch ID on iOS.
///
/// The password never goes into shared_preferences. It is written to the
/// platform keystore (Android Keystore / iOS Keychain) and read back only after
/// the system prompt passes. Everything stays on the phone: no server, no
/// database, nothing uploaded.
class BioVault {
  BioVault._();

  static const FlutterSecureStorage _box = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const String _kOn = 'bio_on';
  static const String _kIp = 'bio_ip';
  static const String _kUser = 'bio_user';
  static const String _kPass = 'bio_pass';

  static final LocalAuthentication _auth = LocalAuthentication();

  /// Biometrics exist only in the phone builds. The web page shows the switch
  /// as unavailable instead of pretending.
  static bool get platformOk =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// True only when this phone really has a fingerprint or face enrolled.
  static Future<bool> available() async {
    if (!platformOk) return false;
    try {
      final supported =
          await _auth.isDeviceSupported() || await _auth.canCheckBiometrics;
      if (!supported) return false;
      final enrolled = await _auth.getAvailableBiometrics();
      return enrolled.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> isOn() async {
    if (!platformOk) return false;
    try {
      return (await _box.read(key: _kOn)) == '1';
    } catch (_) {
      return false;
    }
  }

  static Future<SavedLogin?> saved() async {
    if (!platformOk) return null;
    try {
      final ip = await _box.read(key: _kIp);
      final pass = await _box.read(key: _kPass);
      if (ip == null || pass == null || pass.isEmpty) return null;
      return SavedLogin(ip: ip, user: await _box.read(key: _kUser) ?? '', pass: pass);
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(SavedLogin login) async {
    if (!platformOk) return;
    try {
      await _box.write(key: _kIp, value: login.ip);
      await _box.write(key: _kUser, value: login.user);
      await _box.write(key: _kPass, value: login.pass);
      await _box.write(key: _kOn, value: '1');
    } catch (_) {}
  }

  static Future<void> wipe() async {
    if (!platformOk) return;
    try {
      for (final k in <String>[_kOn, _kIp, _kUser, _kPass]) {
        await _box.delete(key: k);
      }
    } catch (_) {}
  }

  /// Shows the system fingerprint / face prompt. True only when it passed.
  static Future<bool> prompt(String reason) async {
    if (!platformOk) return false;
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }
}
