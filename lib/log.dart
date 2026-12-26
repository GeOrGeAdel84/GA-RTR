import 'dart:io';

import 'package:flutter/foundation.dart';

/// Diagnostic log, same idea as his TV remote: read it, copy it, clear it.
class GaLog {
  GaLog._();

  static final List<String> _lines = <String>[];
  static const int _max = 500;
  static File? _file;

  static void attach(File file) => _file = file;

  static void add(String tag, String message) {
    final now = DateTime.now();
    final stamp = '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}';
    final line = '$stamp  $tag  $message';
    _lines.add(line);
    while (_lines.length > _max) {
      _lines.removeAt(0);
    }
    if (kDebugMode) debugPrint(line);
  }

  static List<String> snapshot() => List<String>.unmodifiable(_lines);

  static String asText() => _lines.join('\n');

  static Future<void> clear() async {
    _lines.clear();
    final f = _file;
    if (f != null && await f.exists()) await f.delete();
  }

  static Future<void> flush() async {
    final f = _file;
    if (f == null) return;
    try {
      await f.writeAsString(asText(), flush: true);
    } catch (_) {}
  }
}
