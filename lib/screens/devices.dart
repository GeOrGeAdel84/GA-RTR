import 'package:flutter/material.dart';

import '../app.dart';
import '../router/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'limits.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  bool busy = false;

  @override
  Widget build(BuildContext context) {
    final l = app.l;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final devices = app.devices;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            GaTopBar(
              title: l.t('devices'),
              back: true,
              actions: [
                IconButton(
                  onPressed: busy ? null : _refresh,
                  icon: const Icon(Icons.refresh, size: 20),
                ),
              ],
            ),
            Text(l.t('devices_sub').replaceFirst('%d', '${devices.length}'),
                style: TextStyle(
                    fontSize: 12,
                    color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
            const SizedBox(height: 10),
            GaCard(
              padding: const EdgeInsets.all(14),
              radius: 16,
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const LimitsScreen())),
              child: Row(
                children: [
                  IconTile(
                      icon: Icons.tune,
                      color: GaColors.violet,
                      size: 34,
                      iconSize: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(l.t('per_device'),
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700)),
                  ),
                  const Icon(Icons.chevron_left, size: 18),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (devices.isEmpty)
              GaCard(
                child: Text(l.t('no_devices'),
                    style: TextStyle(
                        fontSize: 13,
                        color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
              )
            else
              for (final d in devices) _deviceCard(context, d),
            if (app.demo) ...[
              const SizedBox(height: 10),
              Text(l.t('demo_line'),
                  style: const TextStyle(fontSize: 11, color: GaColors.warn)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _deviceCard(BuildContext context, LanDevice d) {
    final l = app.l;
    final dark = Theme.of(context).brightness == Brightness.dark;
    IconData icon = Icons.devices_other;
    if (d.type == 'phone') icon = Icons.smartphone;
    if (d.type == 'laptop') icon = Icons.laptop_mac;
    if (d.type == 'tv') icon = Icons.tv;
    if (d.type == 'tablet') icon = Icons.tablet_mac;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GaCard(
        padding: const EdgeInsets.all(12),
        radius: 18,
        onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => LimitsScreen(focusMac: d.mac))),
        child: Column(
          children: [
            Row(
              children: [
                IconTile(icon: icon, color: GaColors.blue, size: 42, iconSize: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(d.name,
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w700)),
                          ),
                          if (d.blocked) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: GaColors.danger.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(l.t('blocked'),
                                  style: const TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: GaColors.danger)),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${d.ssid.isNotEmpty ? '${d.ssid} • ' : ''}${d.ip}',
                        style: TextStyle(
                            fontSize: 11,
                            color: dark ? GaColors.darkMuted : GaColors.lightMuted),
                      ),
                      if (d.mac.isNotEmpty)
                        Text('MAC: ${d.mac}',
                            style: TextStyle(
                                fontSize: 10,
                                color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
                      if (d.quotaMb > 0)
                        Text('${l.t('quota')}: ${d.quotaMb} MB',
                            style: const TextStyle(
                                fontSize: 10, color: GaColors.violet)),
                      if (d.timeFromMinutes >= 0)
                        Text(
                            '${l.t('time_limit')}: ${_hhmm(d.timeFromMinutes)} - ${_hhmm(d.timeToMinutes)}',
                            style: const TextStyle(
                                fontSize: 10, color: GaColors.warn)),
                    ],
                  ),
                ),
                _smallButton(
                  label: d.blocked ? l.t('unblock') : l.t('block'),
                  color: d.blocked ? GaColors.success : GaColors.danger,
                  onTap: () => _toggleBlock(d),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _smallButton(
                    label: l.t('quota'),
                    color: GaColors.violet,
                    expanded: true,
                    onTap: () => _quotaDialog(d),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _smallButton(
                    label: l.t('time_limit'),
                    color: GaColors.warn,
                    expanded: true,
                    onTap: () => _timeDialog(d),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _smallButton({
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool expanded = false,
  }) {
    final child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
    );
    return GestureDetector(onTap: onTap, child: child);
  }

  static String _hhmm(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _refresh() async {
    setState(() => busy = true);
    await app.refresh();
    if (mounted) setState(() => busy = false);
  }

  Future<void> _toggleBlock(LanDevice d) async {
    final l = app.l;
    final op = await app.setBlocked(d, !d.blocked);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(op.ok ? l.t('block_ok') : l.t('block_unsupported')),
    ));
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
          decoration: InputDecoration(hintText: 'MB'),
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
              decoration: InputDecoration(labelText: l.t('from'), hintText: '22:00'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: toCtrl,
              decoration: InputDecoration(labelText: l.t('to'), hintText: '06:00'),
            ),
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
            },
            child: Text(l.t('set')),
          ),
        ],
      ),
    );
  }

  static int _parse(String s) {
    final parts = s.split(':');
    if (parts.length != 2) return -1;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    return h * 60 + m;
  }
}
