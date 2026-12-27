import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../log.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'login.dart';
import 'logs.dart';
import 'text_page.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = app.l;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final user = (app.settings?.user.isNotEmpty ?? false) ? app.settings!.user : 'admin';
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 120),
      children: [
        GaTopBar(
          title: l.t('account'),
          actions: [
            IconButton(
              onPressed: () => app.setDark(!app.dark),
              icon: Icon(app.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  size: 20),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Center(
          child: Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              gradient: GaColors.gradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person_outline, color: Colors.white, size: 34),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text('${l.t('signed_in')} $user',
              style: TextStyle(
                  fontSize: 12,
                  color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
        ),
        const SizedBox(height: 16),
        GaCard(
          gradient: GaColors.gradient,
          radius: 20,
          onTap: () => showRouterLogin(context),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.t('login_router'),
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    const SizedBox(height: 3),
                    Text(l.t('login_router_sub'),
                        style: const TextStyle(fontSize: 11, color: Colors.white)),
                  ],
                ),
              ),
              const Icon(Icons.key_rounded, color: Colors.white, size: 22),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GaCard(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.fingerprint,
                      size: 22, color: dark ? GaColors.cyan : GaColors.blue),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.t('bio_title'),
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(l.t('bio_sub'),
                            style: TextStyle(
                                fontSize: 11,
                                color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
                      ],
                    ),
                  ),
                  Switch(
                    value: app.bioOn,
                    onChanged: !app.bioReady
                        ? null
                        : (v) async {
                            if (v) {
                              await showRouterLogin(context);
                            } else {
                              await app.disableBio();
                            }
                          },
                  ),
                ],
              ),
              if (!app.bioReady)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    app.isWeb ? l.t('bio_unsupported') : l.t('bio_none_enrolled'),
                    style: TextStyle(
                        fontSize: 11,
                        color: dark ? GaColors.darkMuted : GaColors.lightMuted),
                  ),
                ),
              if (app.bioOn)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: () => app.disableBio(),
                    child: Text(l.t('bio_clear'),
                        style: const TextStyle(fontSize: 12, color: GaColors.danger)),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GaCard(
          gradient: const LinearGradient(
            colors: [GaColors.violet, Color(0xFF3E2A7A)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          radius: 20,
          onTap: () {},
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.t('vip'),
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    const SizedBox(height: 3),
                    Text(l.t('vip_sub'),
                        style: const TextStyle(fontSize: 11, color: Colors.white)),
                  ],
                ),
              ),
              const Icon(Icons.auto_awesome, color: Colors.white, size: 22),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GaCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.t('language'),
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: dark ? GaColors.darkSurfaceAlt : GaColors.lightSurfaceAlt,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                        child: _segment(context, 'العربية', app.l.ar, () => app.setLang(true))),
                    Expanded(
                        child: _segment(context, 'English', !app.l.ar, () => app.setLang(false))),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(l.t('theme'),
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: dark ? GaColors.darkSurfaceAlt : GaColors.lightSurfaceAlt,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                        child: _segment(context, l.t('light'), !app.dark,
                            () => app.setDark(false))),
                    Expanded(
                        child: _segment(context, l.t('dark'), app.dark, () => app.setDark(true))),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SurfaceRow(
          icon: Icons.router_outlined,
          iconColor: GaColors.blue,
          title: l.t('models'),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => TextPage(title: l.t('models'), body: _modelsBody(l.ar)))),
        ),
        const SizedBox(height: 8),
        SurfaceRow(
          icon: Icons.send_outlined,
          iconColor: GaColors.warn,
          title: l.t('report'),
          subtitle: l.t('report_sub'),
          onTap: () {
            final model = app.info?.model ?? '';
            Clipboard.setData(ClipboardData(text: model));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${l.t('report')}: $model')),
            );
          },
        ),
        const SizedBox(height: 8),
        SurfaceRow(
          icon: Icons.shield_outlined,
          iconColor: GaColors.success,
          title: l.t('privacy'),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => TextPage(title: l.t('privacy'), body: _privacyBody(l.ar)))),
        ),
        const SizedBox(height: 8),
        SurfaceRow(
          icon: Icons.receipt_long_outlined,
          iconColor: GaColors.violet,
          title: l.t('logs'),
          subtitle: '${GaLog.snapshot().length}',
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const LogsScreen())),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text('GA-RTR 1.0.0',
              style: TextStyle(
                  fontSize: 11,
                  color: dark ? GaColors.darkMuted : GaColors.lightMuted)),
        ),
      ],
    );
  }

  Widget _segment(BuildContext context, String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: active ? GaColors.gradient : null,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: active
                    ? Colors.white
                    : (Theme.of(context).brightness == Brightness.dark
                        ? GaColors.darkMuted
                        : GaColors.lightMuted))),
      ),
    );
  }

  static String _privacyBody(bool ar) => ar
      ? 'GA-RTR تطبيق لإدارة الراوتر من الموبايل.\n\n'
          '• التطبيق يتكلم مع الراوتر داخل شبكتك المحلية فقط. مفيش سيرفر بتاعنا ومفيش رفع بيانات.\n'
          '• مفيش قاعدة بيانات: الإعدادات في ملف إعدادات صغير على الجهاز، والقراءات في ملف JSON على الجهاز.\n'
          '• اسم مستخدم وكلمة سر الراوتر تستخدم للاتصال بالراوتر نفسه، وتتخزن على الجهاز فقط لو فعّلت الحفظ.\n'
          '• اختبار السرعة بيحمّل بيانات من سيرفر قياس عام (Cloudflare) عشان يقيس سرعتك، ومش بيرفع أي بيانات عنك.\n'
          '• مفيش تحليلات ومفيش إعلانات.'
      : 'GA-RTR manages your router from your phone.\n\n'
          '• The app talks only to the router on your local network. No server of ours, no upload.\n'
          '• No database: settings live in a small settings file on the device, reads in a JSON file on the device.\n'
          '• The router username and password are used against that router, stored on the device only if you turn saving on.\n'
          '• The speed test downloads from a public measurement server (Cloudflare) to measure your line, and uploads nothing about you.\n'
          '• No analytics, no ads.';

  static String _modelsBody(bool ar) => ar
      ? 'المسارات المدعومة:\n\n'
          '• UPnP / IGD: بيانات الراوتر وحالة الاتصال والـ IP الخارجي.\n'
          '• TR-064: معلومات الجهاز، شبكات الواي فاي، تغيير الاسم وكلمة السر والقناة، قائمة الأجهزة.\n'
          '• واجهة الويب: هواوي HG8245 / HG8247 / HG8546 (فودافون وأورنج)، ZTE ZXHN H267A / H298A، TP-Link.\n\n'
          'الموديلات اللي مش بتتعرف عليها أو مش بتسمح بالتحكم من التطبيق بتظهر «غير متاحة».'
      : 'Supported routes:\n\n'
          '• UPnP / IGD: router details, WAN status and external IP.\n'
          '• TR-064: device info, Wi-Fi networks, name/key/channel changes, host list.\n'
          '• Web interface: Huawei HG8245 / HG8247 / HG8546 (Vodafone and Orange), ZTE ZXHN H267A / H298A, TP-Link.\n\n'
          'Models the app cannot identify, or that refuse control, show as not available.';
}
