import 'package:flutter/material.dart';

import '../app.dart';
import '../theme.dart';
import '../widgets/common.dart';

class VipScreen extends StatelessWidget {
  const VipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = app.l;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 120),
      children: [
        GaTopBar(title: l.t('vip')),
        GaCard(
          gradient: const LinearGradient(
            colors: [Color(0xFF101B33), GaColors.violet],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: const Icon(Icons.auto_awesome, color: Colors.white, size: 30),
              ),
              const SizedBox(height: 12),
              Text(l.t('vip_sub'),
                  style: const TextStyle(fontSize: 13, color: Color(0xFFA9BBD6))),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final f in [l.t('vip_f1'), l.t('vip_f2'), l.t('vip_f3'), l.t('vip_f4')])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GaCard(
              padding: const EdgeInsets.all(14),
              radius: 18,
              child: Row(
                children: [
                  IconTile(
                      icon: Icons.check, color: GaColors.violet, size: 34, iconSize: 18),
                  const SizedBox(width: 12),
                  Expanded(child: Text(f, style: const TextStyle(fontSize: 14))),
                  Text(l.t('soon'),
                      style: const TextStyle(fontSize: 10, color: GaColors.warn)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
