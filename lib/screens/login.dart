import 'package:flutter/material.dart';

import '../app.dart';
import '../theme.dart';
import '../widgets/common.dart';

Future<void> showRouterLogin(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const RouterLoginSheet(),
  );
}

/// Router login. The biometric switch is off by default and only appears when
/// the phone really has a fingerprint or face enrolled.
class RouterLoginSheet extends StatefulWidget {
  const RouterLoginSheet({super.key});

  @override
  State<RouterLoginSheet> createState() => _RouterLoginSheetState();
}

class _RouterLoginSheetState extends State<RouterLoginSheet> {
  late final TextEditingController ipCtrl =
      TextEditingController(text: app.settings?.routerIp ?? '');
  late final TextEditingController userCtrl =
      TextEditingController(text: app.settings?.user ?? '');
  final TextEditingController passCtrl = TextEditingController();

  bool save = false;
  bool bio = false;
  bool wantBio = false;

  @override
  void initState() {
    super.initState();
    save = app.settings?.saveCreds ?? false;
    bio = app.bioOn;
  }

  @override
  void dispose() {
    ipCtrl.dispose();
    userCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    final l = app.l;
    Navigator.of(context).pop();
    await app.signIn(ipCtrl.text.trim(), userCtrl.text.trim(), passCtrl.text, save);
    if (app.message == null && wantBio) {
      await app.enableBio(ipCtrl.text.trim(), userCtrl.text.trim(), passCtrl.text);
    }
    if (mounted && app.message != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(app.message!)));
    }
    if (mounted && wantBio && app.message == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.t('bio_need_login'))));
    }
  }

  Future<void> _unlock() async {
    final ok = await app.unlockWithBiometrics();
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(app.l.t('bio_failed'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = app.l;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final muted = dark ? GaColors.darkMuted : GaColors.lightMuted;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: dark ? GaColors.darkSurface : GaColors.lightSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.t('login_title'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(l.t('use_creds'), style: TextStyle(fontSize: 12, color: muted)),
            if (app.bioOn) ...[
              const SizedBox(height: 14),
              GradientButton(
                label: app.bioBusy ? '...' : l.t('bio_unlock'),
                onPressed: app.bioBusy ? null : _unlock,
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(l.t('bio_or'), style: TextStyle(fontSize: 11, color: muted)),
              ),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: ipCtrl,
              decoration: InputDecoration(
                labelText: l.t('router_ip'),
                prefixIcon: const Icon(Icons.router_outlined, size: 18),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: userCtrl,
              decoration: InputDecoration(
                labelText: l.t('username'),
                prefixIcon: const Icon(Icons.person_outline, size: 18),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: l.t('pass_label'),
                prefixIcon: const Icon(Icons.lock_outline, size: 18),
              ),
            ),
            const SizedBox(height: 6),
            if (!bio)
              SwitchListTile(
                value: save,
                contentPadding: EdgeInsets.zero,
                title: Text(l.t('save_creds'), style: const TextStyle(fontSize: 13)),
                onChanged: (v) => setState(() => save = v),
              ),
            if (app.bioReady)
              SwitchListTile(
                value: bio,
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.fingerprint, size: 20),
                title: Text(l.t('bio_save'), style: const TextStyle(fontSize: 13)),
                subtitle: Text(l.t('bio_sub'),
                    style: TextStyle(fontSize: 11, color: muted)),
                onChanged: (v) => setState(() {
                  bio = v;
                  wantBio = v;
                  save = v || save;
                }),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(Icons.fingerprint,
                        size: 18, color: muted.withOpacity(0.7)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        app.isWeb ? l.t('bio_unsupported') : l.t('bio_none_enrolled'),
                        style: TextStyle(fontSize: 11, color: muted),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            GradientButton(label: l.t('connect'), onPressed: _connect),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l.t('cancel')),
            ),
          ],
        ),
      ),
    );
  }
}
