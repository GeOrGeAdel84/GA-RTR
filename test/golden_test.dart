import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ga_rtr/app.dart';
import 'package:ga_rtr/router/demo.dart';
import 'package:ga_rtr/screens/account.dart';
import 'package:ga_rtr/screens/devices.dart';
import 'package:ga_rtr/screens/home.dart';
import 'package:ga_rtr/log.dart';
import 'package:ga_rtr/screens/limits.dart';
import 'package:ga_rtr/screens/login.dart';
import 'package:ga_rtr/screens/logs.dart';
import 'package:ga_rtr/screens/networks.dart';
import 'package:ga_rtr/screens/speed.dart';
import 'package:ga_rtr/store.dart';
import 'package:ga_rtr/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> loadFonts() async {
  for (final entry in {
    'NotoSans': ['fonts/NotoSans-Regular.ttf'],
    'NotoNaskh': ['fonts/NotoNaskhArabic-Regular.ttf'],
    'MaterialIcons': [
      '/tmp/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ],
  }.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      final file = File(path);
      if (!file.existsSync()) continue;
      loader.addFont(Future.value(ByteData.sublistView(await file.readAsBytes())));
    }
    await loader.load();
  }
}

Future<void> prime({bool arabic = true, bool dark = true}) async {
  SharedPreferences.setMockInitialValues({
    'lang': arabic ? 'ar' : 'en',
    'dark': dark,
    'user': 'admin',
    'ip': '192.168.1.1',
    'model': 'DN8245V-56',
  });
  app.settings = await Settings.load();
  final demo = DemoGateway();
  app.gateway = demo;
  app.demo = true;
  app.info = await demo.info();
  app.wifi = await demo.wifi();
  app.devices = await demo.devices();
  app.ready = true;
  app.scanning = false;
  app.localIp = '192.168.1.24';
  GaLog.clear();
  GaLog.add('app', 'start demo=true');
  GaLog.add('scan', 'start local=192.168.1.24 saved=192.168.1.1');
  GaLog.add('scan', 'candidates=1');
  GaLog.add('router', 'model=DN8245V-56 protocol=sample wifi=3 devices=4');
  GaLog.add('speed', 'done mbps=85.4 ping=12 bytes=24800000');
  GaLog.add('wifi', 'apply 1 ok=true sample');
  GaLog.add('block', 'AA:BB:CC:11:22:33 true ok=true');
}

Widget wrap(Widget child, {bool dark = true}) {
  final base = GaTheme.build(dark);
  final themed = base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: 'NotoSans',
      fontFamilyFallback: const ['NotoNaskh'],
    ),
  );
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: themed,
    darkTheme: themed,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: Directionality(
      textDirection: app.l.dir,
      child: Scaffold(body: SafeArea(child: child)),
    ),
  );
}

void main() {
  setUpAll(() async {
    await loadFonts();
  });

  testWidgets('home dark ar', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    await prime();
    await tester.pumpWidget(wrap(const HomeScreen()));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(HomeScreen), matchesGoldenFile('goldens/home_dark_ar.png'));
  });

  testWidgets('home light ar', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    await prime(dark: false);
    await tester.pumpWidget(wrap(const HomeScreen(), dark: false));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(HomeScreen), matchesGoldenFile('goldens/home_light_ar.png'));
  });

  testWidgets('devices dark ar', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    await prime();
    await tester.pumpWidget(wrap(const DevicesScreen()));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
        find.byType(DevicesScreen), matchesGoldenFile('goldens/devices_dark_ar.png'));
  });

  testWidgets('networks dark ar', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    await prime();
    await tester.pumpWidget(wrap(const NetworksScreen()));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
        find.byType(NetworksScreen), matchesGoldenFile('goldens/networks_dark_ar.png'));
  });

  testWidgets('speed dark ar', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    await prime();
    await tester.pumpWidget(wrap(const SpeedScreen()));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(SpeedScreen), matchesGoldenFile('goldens/speed_dark_ar.png'));
  });

  testWidgets('account light en', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    await prime(arabic: false, dark: false);
    await tester.pumpWidget(wrap(const AccountScreen(), dark: false));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
        find.byType(AccountScreen), matchesGoldenFile('goldens/account_light_en.png'));
  });

  testWidgets('limits dark ar', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    await prime();
    await tester.pumpWidget(wrap(const LimitsScreen()));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
        find.byType(LimitsScreen), matchesGoldenFile('goldens/limits_dark_ar.png'));
  });

  testWidgets('logs dark ar', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    await prime();
    await tester.pumpWidget(wrap(const LogsScreen()));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(LogsScreen), matchesGoldenFile('goldens/logs_dark_ar.png'));
  });

  testWidgets('login biometric dark ar', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    await prime();
    app.bioReady = true;
    app.bioOn = true;
    await tester.pumpWidget(wrap(const RouterLoginSheet()));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
        find.byType(RouterLoginSheet), matchesGoldenFile('goldens/login_bio_dark_ar.png'));
  });

  testWidgets('login biometric light en', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    await prime(arabic: false, dark: false);
    app.bioReady = true;
    app.bioOn = false;
    await tester.pumpWidget(wrap(const RouterLoginSheet(), dark: false));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
        find.byType(RouterLoginSheet), matchesGoldenFile('goldens/login_bio_light_en.png'));
  });

  testWidgets('account biometric dark ar', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    await prime();
    app.bioReady = true;
    app.bioOn = true;
    await tester.pumpWidget(wrap(const AccountScreen()));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
        find.byType(AccountScreen), matchesGoldenFile('goldens/account_bio_dark_ar.png'));
  });

  testWidgets('account biometric light en', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    await prime(arabic: false, dark: false);
    app.bioReady = true;
    app.bioOn = true;
    await tester.pumpWidget(wrap(const AccountScreen(), dark: false));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
        find.byType(AccountScreen), matchesGoldenFile('goldens/account_bio_light_en.png'));
  });
}
