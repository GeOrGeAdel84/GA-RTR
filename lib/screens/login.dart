import 'package:flutter/material.dart';

import '../app.dart';
import '../theme.dart';
import '../widgets/common.dart';

Future<void> showRouterLogin(BuildContext context) async {
  final l = app.l;
  final ipCtrl = TextEditingController(text: app.settings?.routerIp ?? '');
  final userCtrl = TextEditingController(text: app.settings?.user ?? '');
  final passCtrl = TextEditingController();
  var save = app.settings?.saveCreds ?? false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return StatefulBuilder(builder: (ctx, setLocal) {
        final dark = Theme.of(ctx).brightness == Brightness.dark;
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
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
                Text(l.t('use_creds'),
                    style: TextStyle(
                        fontSize: 12,
                        color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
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
                SwitchListTile(
                  value: save,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.t('save_creds'), style: const TextStyle(fontSize: 13)),
                  onChanged: (v) => setLocal(() => save = v),
                ),
                const SizedBox(height: 6),
                GradientButton(
                  label: l.t('connect'),
                  onPressed: () async {
                    Navigator.of(ctx).pop();
                    await app.signIn(ipCtrl.text.trim(), userCtrl.text.trim(),
                        passCtrl.text, save);
                    if (context.mounted && app.message != null) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(app.message!)));
                    }
                  },
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(l.t('cancel')),
                ),
              ],
            ),
          ),
        );
      });
    },
  );
}
