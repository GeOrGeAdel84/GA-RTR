import 'package:flutter/material.dart';

import '../app.dart';
import '../router/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Per-device control: internet cut, data limit, time limit. Every row states what the
/// detected router can actually do, and names the model when it cannot.
class LimitsScreen extends StatefulWidget {
  const LimitsScreen({super.key, this.focusMac});

  final String? focusMac;

  @override
  State<LimitsScreen> createState() => _LimitsScreenState();
}

class _LimitsScreenState extends State<LimitsScreen> {
  @override
  Widget build(BuildContext context) {
    final l = app.l;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final info = app.info;
    final model = (info != null && info.model.isNotEmpty) ? info.model : l.t('unknown');
    final canBlock = info?.has(Cap.hostBlock) ?? false;
    final canTime = info?.has(Cap.hostTimeLimit) ?? false;
    final canQuota = info?.has(Cap.hostQuota) ?? false;
    final canRate = info?.has(Cap.hostRateLimit) ?? false;
    final devices = app.devices;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            GaTopBar(title: l.t('per_device'), back: true),
            GaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${l.t('model')}: $model',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  _capLine(context, l.t('cut'), canBlock, model),
                  _capLine(context, l.t('quota'), canQuota, model),
                  _capLine(context, l.t('rate_limit'), canRate, model),
                  _capLine(context, l.t('time_limit'), canTime, model),
                  if (!canQuota && canRate)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(l.t('quota_absent'),
                          style: TextStyle(
                              fontSize: 11,
                              color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
                    ),
                  if (!canQuota || !canTime) ...[
                    const SizedBox(height: 8),
                    Text(
                      l.t('per_device_note'),
                      style: TextStyle(
                          fontSize: 11,
                          color: dark ? GaColors.darkMuted : GaColors.lightMuted),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            for (final d in devices) _deviceLimits(context, d, canBlock, canQuota, canTime, canRate),
            if (app.demo) ...[
              const SizedBox(height: 8),
              Text(l.t('demo_line'),
                  style: const TextStyle(fontSize: 11, color: GaColors.warn)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _capLine(BuildContext context, String label, bool supported, String model) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(supported ? Icons.check_circle : Icons.remove_circle_outline,
              size: 16, color: supported ? GaColors.success : GaColors.warn),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
          Text(supported
                  ? app.l.t('available')
                  : '${app.l.t('not_available')} · $model',
              style: TextStyle(
                  fontSize: 10, color: supported ? GaColors.success : GaColors.warn)),
        ],
      ),
    );
  }

  Widget _deviceLimits(BuildContext context, LanDevice d, bool canBlock, bool canQuota,
      bool canTime, bool canRate) {
    final l = app.l;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GaCard(
        padding: const EdgeInsets.all(14),
        radius: 18,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconTile(
                  icon: d.type == 'phone'
                      ? Icons.smartphone
                      : d.type == 'laptop'
                          ? Icons.laptop_mac
                          : d.type == 'tv'
                              ? Icons.tv
                              : Icons.devices_other,
                  color: GaColors.blue,
                  size: 36,
                  iconSize: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d.name,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                      Text('${d.ip} · ${d.mac}',
                          style: TextStyle(
                              fontSize: 10,
                              color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _action(
                    label: d.blocked ? l.t('unblock') : l.t('cut'),
                    color: d.blocked ? GaColors.success : GaColors.danger,
                    enabled: canBlock,
                    onTap: () async {
                      final op = await app.setBlocked(d, !d.blocked);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(op.ok ? l.t('block_ok') : l.t('block_unsupported')),
                      ));
                      setState(() {});
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _action(
                    label: d.quotaMb > 0 ? '${l.t('quota')} · ${d.quotaMb} MB' : l.t('quota'),
                    color: GaColors.violet,
                    enabled: canQuota,
                    onTap: () => _quotaDialog(d),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _action(
                    label: d.timeFromMinutes >= 0
                        ? '${_hhmm(d.timeFromMinutes)}-${_hhmm(d.timeToMinutes)}'
                        : l.t('time_limit'),
                    color: GaColors.warn,
                    enabled: canTime,
                    onTap: () => _timeDialog(d),
                  ),
                ),
                if (canRate) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: _action(
                      label: l.t('rate_limit'),
                      color: GaColors.blue,
                      enabled: true,
                      onTap: () => _rateDialog(d),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _action({
    required String label,
    required Color color,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withOpacity(0.16),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700, color: color)),
        ),
      ),
    );
  }

  static String _hhmm(int minutes) {
    if (minutes < 0) return '';
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  static int _parse(String s) {
    final parts = s.split(':');
    if (parts.length != 2) return -1;
    return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
  }

  Future<void> _quotaDialog(LanDevice d) async {
    final l = app.l;
    final ctrl = TextEditingController(text: d.quotaMb > 0 ? '${d.quotaMb}' : '');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.t('quota_title')),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: 'MB'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.t('cancel'))),
          TextButton(
            onPressed: () async {
              final mb = int.tryParse(ctrl.text.trim()) ?? 0;
              Navigator.pop(ctx);
              final op = await app.setQuota(d, mb);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(op.ok ? l.t('quota_ok') : l.t('unsupported')),
              ));
              setState(() {});
            },
            child: Text(l.t('set')),
          ),
        ],
      ),
    );
  }

  Future<void> _rateDialog(LanDevice d) async {
    final l = app.l;
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.t('rate_title')),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(hintText: l.t('rate_hint')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.t('cancel'))),
          TextButton(
            onPressed: () async {
              final kbps = int.tryParse(ctrl.text.trim()) ?? 0;
              Navigator.pop(ctx);
              final op = await app.setRateLimit(d, kbps);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(op.ok ? l.t('rate_ok') : l.t('unsupported')),
              ));
              setState(() {});
            },
            child: Text(l.t('set')),
          ),
        ],
      ),
    );
  }

  Future<void> _timeDialog(LanDevice d) async {
    final l = app.l;
    final fromCtrl = TextEditingController(
        text: d.timeFromMinutes >= 0 ? _hhmm(d.timeFromMinutes) : '22:00');
    final toCtrl = TextEditingController(
        text: d.timeToMinutes >= 0 ? _hhmm(d.timeToMinutes) : '06:00');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.t('time_title')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: fromCtrl,
                decoration: InputDecoration(labelText: l.t('from'), hintText: '22:00')),
            const SizedBox(height: 8),
            TextField(
                controller: toCtrl,
                decoration: InputDecoration(labelText: l.t('to'), hintText: '06:00')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.t('cancel'))),
          TextButton(
            onPressed: () async {
              final from = _parse(fromCtrl.text);
              final to = _parse(toCtrl.text);
              Navigator.pop(ctx);
              final op = await app.setTimeLimit(d, from, to);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(op.ok ? l.t('time_ok') : l.t('unsupported')),
              ));
              setState(() {});
            },
            child: Text(l.t('set')),
          ),
        ],
      ),
    );
  }
}
