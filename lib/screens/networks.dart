import 'package:flutter/material.dart';

import '../app.dart';
import '../router/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class NetworksScreen extends StatefulWidget {
  const NetworksScreen({super.key});

  @override
  State<NetworksScreen> createState() => _NetworksScreenState();
}

class _NetworksScreenState extends State<NetworksScreen> {
  int selected = 1;
  final nameCtrl = TextEditingController();
  final keyCtrl = TextEditingController();
  final channelCtrl = TextEditingController();
  bool busy = false;

  @override
  void initState() {
    super.initState();
    if (app.wifi.isNotEmpty) {
      selected = app.wifi.first.index;
      channelCtrl.text = app.wifi.first.channel > 0 ? '${app.wifi.first.channel}' : '';
    }
  }

  WifiNetwork? get current {
    if (app.wifi.isEmpty) return null;
    for (final n in app.wifi) {
      if (n.index == selected) return n;
    }
    return app.wifi.first;
  }

  @override
  Widget build(BuildContext context) {
    final l = app.l;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final nets = app.wifi;
    final cur = current;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            GaTopBar(title: l.t('rename'), back: true),
            GaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.t('choose_network'),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(l.t('choose_network_sub'),
                      style: TextStyle(
                          fontSize: 11,
                          color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
                  const SizedBox(height: 12),
                  if (nets.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: dark ? GaColors.darkSurfaceAlt : GaColors.lightSurfaceAlt,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(l.t('unsupported'),
                          style: const TextStyle(fontSize: 13, color: GaColors.warn)),
                    )
                  else
                    for (final n in nets) _networkRow(context, n),
                  if (cur != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: GaColors.blue.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${l.t('apply_note')} ${cur.label} ${cur.ssid}',
                        style: const TextStyle(fontSize: 11, color: GaColors.blue),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (cur != null) ...[
              const SizedBox(height: 14),
              GaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${l.t('current_name')} · ${cur.label}',
                        style: TextStyle(
                            fontSize: 11,
                            color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
                    Text(cur.ssid,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 14),
                    Text(l.t('new_name'),
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nameCtrl,
                      decoration: InputDecoration(
                        hintText: l.t('new_name_hint'),
                        prefixIcon: const Icon(Icons.wifi_rounded, size: 18),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(l.t('new_password'),
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: keyCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        hintText: l.t('new_password_hint'),
                        prefixIcon: const Icon(Icons.lock_outline, size: 18),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(l.t('change_channel'),
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: channelCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: '1 - 13 / 36 - 165',
                        prefixIcon: Icon(Icons.tune, size: 18),
                      ),
                    ),
                    const SizedBox(height: 16),
                    GradientButton(
                      label: l.t('apply'),
                      loading: busy,
                      onPressed: busy ? null : () => _apply(cur),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _networkRow(BuildContext context, WifiNetwork n) {
    final l = app.l;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final sel = n.index == selected;
    return GestureDetector(
      onTap: () => setState(() {
        selected = n.index;
        channelCtrl.text = n.channel > 0 ? '${n.channel}' : '';
      }),
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: sel
              ? GaColors.blue.withOpacity(0.10)
              : (dark ? GaColors.darkSurfaceAlt : GaColors.lightSurfaceAlt),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: sel ? GaColors.blue : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: sel ? GaColors.blue : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                    color: sel
                        ? GaColors.blue
                        : (dark ? GaColors.darkLine : GaColors.lightLine)),
              ),
              child: sel
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(n.label,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 8),
                      if (n.band.isNotEmpty)
                        _tag('GHz ${n.band}',
                            dark ? GaColors.darkSurface : GaColors.lightSurfaceAlt),
                      const SizedBox(width: 6),
                      _tag(
                        n.hidden ? l.t('hidden') : l.t('visible'),
                        n.hidden
                            ? GaColors.warn.withOpacity(0.18)
                            : GaColors.success.withOpacity(0.18),
                        color: n.hidden ? GaColors.warn : GaColors.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text('${l.t('current_name')}: ${n.ssid}',
                      style: TextStyle(
                          fontSize: 11,
                          color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
                ],
              ),
            ),
            const Icon(Icons.wifi_rounded, size: 20, color: GaColors.blue),
          ],
        ),
      ),
    );
  }

  Widget _tag(String text, Color bg, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(text,
          style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: color ?? (app.dark ? GaColors.darkMuted : GaColors.lightMuted))),
    );
  }

  Future<void> _apply(WifiNetwork cur) async {
    final l = app.l;
    final name = nameCtrl.text.trim();
    final key = keyCtrl.text;
    final channel = int.tryParse(channelCtrl.text.trim()) ?? 0;
    if (name.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.t('new_name_hint'))));
      return;
    }
    if (key.isNotEmpty && key.length < 8) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.t('new_password_hint'))));
      return;
    }
    setState(() => busy = true);
    final op = await app.applyWifi(cur.index,
        ssid: name, key: key.isEmpty ? null : key, channel: channel > 0 ? channel : null);
    if (!mounted) return;
    setState(() => busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(op.ok ? l.t('saved_ok') : '${l.t('save_failed')} (${op.message})'),
    ));
  }
}
