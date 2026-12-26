import 'package:flutter/material.dart';

import '../app.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/common.dart';

class SpeedScreen extends StatefulWidget {
  const SpeedScreen({super.key});

  @override
  State<SpeedScreen> createState() => _SpeedScreenState();
}

class _SpeedScreenState extends State<SpeedScreen> {
  double value = 0;
  double ping = -1;
  double fraction = 0;
  bool running = false;
  String? note;
  bool sample = false;

  @override
  Widget build(BuildContext context) {
    final l = app.l;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            GaTopBar(title: l.t('speed'), back: true),
            GaCard(
              gradient: const LinearGradient(
                colors: [Color(0xFF101B33), Color(0xFF4A2E8C)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: Gauge(
                  value: value,
                  max: 200,
                  unit: l.t('mbps'),
                  caption: running
                      ? l.t('test_running')
                      : value > 0
                          ? l.t('test_done')
                          : l.t('real_measure'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _stat(context, l.t('download'),
                      value > 0 ? value.toStringAsFixed(1) : '-'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _stat(context, l.t('ping'),
                      ping >= 0 ? ping.round().toString() : '-'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: dark ? GaColors.darkSurface : GaColors.lightSurface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(note ?? l.t('speed_note'),
                  style: TextStyle(
                      fontSize: 11,
                      color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
            ),
            const SizedBox(height: 12),
            GradientButton(
              label: running
                  ? l.t('test_running')
                  : value > 0
                      ? l.t('retest')
                      : l.t('run_test'),
              loading: running,
              onPressed: running ? null : _run,
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(BuildContext context, String label, String value) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return GaCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      radius: 18,
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 11,
                  color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
        ],
      ),
    );
  }

  Future<void> _run() async {
    setState(() {
      running = true;
      value = 0;
      ping = -1;
      note = null;
    });
    final res = await app.runSpeedTest((mbps, pingMs, frac) {
      if (!mounted) return;
      setState(() {
        value = mbps;
        if (pingMs >= 0) ping = pingMs;
        fraction = frac;
      });
    });
    if (!mounted) return;
    setState(() {
      running = false;
      value = res.mbps;
      ping = res.pingMs;
      sample = res.sample;
      note = res.sample
          ? '${app.l.t('demo_line')} (${res.mbps.toStringAsFixed(1)} ${app.l.t('mbps')})'
          : '${app.l.t('test_done')} · ${(res.bytes / 1048576).toStringAsFixed(1)} MB';
    });
  }
}
