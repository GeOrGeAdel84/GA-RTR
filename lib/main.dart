import 'package:flutter/material.dart';

import 'app.dart';
import 'l10n.dart';
import 'screens/account.dart';
import 'screens/home.dart';
import 'screens/vip.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GaRtrApp());
}

class GaRtrApp extends StatefulWidget {
  const GaRtrApp({super.key});

  @override
  State<GaRtrApp> createState() => _GaRtrAppState();
}

class _GaRtrAppState extends State<GaRtrApp> {
  @override
  void initState() {
    super.initState();
    app.init();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: app,
      builder: (context, _) {
        final l = app.l;
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'GA-RTR',
          theme: GaTheme.build(false),
          darkTheme: GaTheme.build(true),
          themeMode: app.dark ? ThemeMode.dark : ThemeMode.light,
          locale: Locale(app.settings?.arabic == false ? 'en' : 'ar'),
          builder: (context, child) => Directionality(
            textDirection: l.dir,
            child: child ?? const SizedBox(),
          ),
          home: app.ready ? const Shell() : const SplashScreen(),
        );
      },
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = app.dark;
    return Scaffold(
      body: Center(
        child: Image.asset(
          dark ? 'assets/logo_dark.jpg' : 'assets/logo_light.jpg',
          width: 260,
        ),
      ),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final l = app.l;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final pages = <Widget>[
      const HomeScreen(),
      const VipScreen(),
      const AccountScreen(),
    ];
    return Scaffold(
      extendBody: true,
      body: SafeArea(child: IndexedStack(index: index, children: pages)),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF0D141F) : Colors.white,
            borderRadius: BorderRadius.circular(34),
            border: Border.all(color: dark ? GaColors.darkLine : GaColors.lightLine),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(dark ? 0.4 : 0.06),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              _navItem(l.t('tab_home'), Icons.home_rounded, 0, l),
              _navItem(l.t('tab_vip'), Icons.auto_awesome, 1, l, center: true),
              _navItem(l.t('tab_account'), Icons.person_outline, 2, l),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(String label, IconData icon, int i, L l, {bool center = false}) {
    final active = index == i;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = active
        ? (dark ? Colors.white : GaColors.navy)
        : (dark ? GaColors.darkMuted : GaColors.lightMuted);
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: () => setState(() => index = i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (center)
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  gradient: GaColors.gradient,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              )
            else
              Icon(icon, color: color, size: 22),
            const SizedBox(height: 3),
            Text(label,
                style: TextStyle(
                    fontSize: 10,
                    color: center ? GaColors.blue : color,
                    fontWeight: center ? FontWeight.w700 : FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
