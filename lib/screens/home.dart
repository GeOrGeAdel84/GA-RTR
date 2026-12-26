import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../app.dart';
import '../router/models.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/common.dart';
import 'devices.dart';
import 'limits.dart';
import 'login.dart';
import 'networks.dart';
import 'speed.dart';
import 'text_page.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = app.l;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final info = app.info;
    final readable = info?.readable ?? false;
    final ssid = (info != null && info.name.isNotEmpty)
        ? info.name
        : (app.localIp.isNotEmpty ? app.localIp : l.t('unknown'));
    final model = (info != null && info.model.isNotEmpty) ? info.model : l.t('unknown');

    return RefreshIndicator(
      onRefresh: app.refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 120),
        children: [
          GaTopBar(
            title: l.t('tab_home'),
            actions: [
              IconButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => TextPage(
                        title: l.t('models'), body: _modelsBody(l.ar)))),
                icon: const Icon(Icons.menu_book_outlined, size: 20),
              ),
              IconButton(
                onPressed: app.scanning ? null : app.refresh,
                icon: app.scanning
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.refresh, size: 20),
              ),
            ],
          ),
          GaCard(
            padding: const EdgeInsets.all(16),
            gradient: const LinearGradient(
              colors: [Color(0xFF101B33), Color(0xFF4A2E8C)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GaPill(
                      text: readable
                          ? l.t('connected')
                          : app.scanning
                              ? l.t('scanning')
                              : l.t('not_connected'),
                      color: Colors.white,
                      dot: readable ? GaColors.success : GaColors.warn,
                    ),
                    if (app.demo) ...[
                      const SizedBox(width: 8),
                      GaPill(
                        text: l.t('demo_badge'),
                        color: const Color(0xFF1A1408),
                        background: GaColors.warn,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                const RouterArt(height: 128),
                Row(
                  children: [
                    Expanded(child: _chip('${l.t('network_name')}: $ssid')),
                    const SizedBox(width: 8),
                    Expanded(child: _chip('${l.t('model')}: $model')),
                  ],
                ),
                const SizedBox(height: 10),
                _heroRow(
                  icon: Icons.edit_outlined,
                  label: l.t('edit_router'),
                  onTap: () => showRouterLogin(context),
                ),
                const SizedBox(height: 6),
                _heroRow(
                  icon: Icons.devices_other,
                  label: l.t('devices'),
                  trailing: app.devices.isEmpty ? '' : '${app.devices.length}',
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const DevicesScreen())),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(l.t('devices_hint'),
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFFA9BBD6))),
                ),
                if (app.demo) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(l.t('demo_line'),
                        style: const TextStyle(fontSize: 11, color: GaColors.warn)),
                  ),
                ],
                if (kIsWeb) ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(l.t('web_line'),
                        style: const TextStyle(fontSize: 11, color: Color(0xFFA9BBD6))),
                  ),
                ],
              ],
            ),
          ),
          SectionTitle(l.t('tools')),
          Row(
            children: [
              Expanded(
                child: _tool(
                  context,
                  Icons.wifi_rounded,
                  GaColors.blue,
                  l.t('rename'),
                  () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const NetworksScreen())),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _tool(
                  context,
                  Icons.key_rounded,
                  GaColors.violet,
                  l.t('password'),
                  () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const NetworksScreen())),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _tool(
                  context,
                  Icons.speed_rounded,
                  GaColors.cyan,
                  l.t('speed'),
                  () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SpeedScreen())),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _tool(
                  context,
                  Icons.shield_outlined,
                  GaColors.success,
                  l.t('filter'),
                  () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LimitsScreen())),
                ),
              ),
            ],
          ),
          if (info != null && info.caps.isNotEmpty) ...[
            SectionTitle(l.t('capabilities')),
            GaCard(
              child: Column(
                children: [
                  for (final c in Cap.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Icon(
                            info.has(c) ? Icons.check_circle : Icons.remove_circle_outline,
                            size: 16,
                            color: info.has(c)
                                ? GaColors.success
                                : (dark ? GaColors.darkMuted : GaColors.lightMuted),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(_capLabel(c, l.ar),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: info.has(c)
                                      ? null
                                      : (dark ? GaColors.darkMuted : GaColors.lightMuted),
                                )),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _capLabel(Cap c, bool ar) {
    switch (c) {
      case Cap.deviceInfo:
        return ar ? 'معلومات الراوتر' : 'Router details';
      case Cap.wanStatus:
        return ar ? 'حالة الاتصال' : 'Connection status';
      case Cap.wifiList:
        return ar ? 'قراءة شبكات الواي فاي' : 'Read Wi-Fi networks';
      case Cap.wifiEdit:
        return ar ? 'تغيير الاسم وكلمة السر' : 'Rename and change key';
      case Cap.wifiChannel:
        return ar ? 'تغيير القناة' : 'Change channel';
      case Cap.hostList:
        return ar ? 'قائمة الأجهزة المتصلة' : 'Connected device list';
      case Cap.hostBlock:
        return ar ? 'حظر جهاز' : 'Block a device';
      case Cap.hostQuota:
        return ar ? 'حد استهلاك للجهاز' : 'Per-device data limit';
      case Cap.hostTimeLimit:
        return ar ? 'حد وقت للجهاز' : 'Per-device time limit';
      case Cap.hostRateLimit:
        return ar ? 'حد سرعة للجهاز' : 'Per-device speed cap';
      case Cap.portForward:
        return ar ? 'تحويل المنافذ' : 'Port forwarding';
      case Cap.reboot:
        return ar ? 'إعادة تشغيل الراوتر' : 'Reboot the router';
    }
  }

  static Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: const TextStyle(
            fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600),
      ),
    );
  }

  static Widget _heroRow({
    required IconData icon,
    required String label,
    VoidCallback? onTap,
    String? trailing,
  }) {
    return Material(
      color: Colors.white.withOpacity(0.12),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Icon(icon, size: 16, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white,
                        fontWeight: FontWeight.w600)),
              ),
              if (trailing != null && trailing.isNotEmpty)
                Text(trailing,
                    style: const TextStyle(fontSize: 12, color: Color(0xFFC9D6EA))),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_left, size: 16, color: Color(0xFFC9D6EA)),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _tool(BuildContext context, IconData icon, Color color, String label,
      VoidCallback onTap) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return GaCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        children: [
          IconTile(icon: icon, color: color, size: 46, iconSize: 24),
          const SizedBox(height: 10),
          Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: dark ? GaColors.darkText : GaColors.lightText,
              )),
        ],
      ),
    );
  }

  static String _modelsBody(bool ar) => ar
      ? 'التطبيق يجرب ثلاث طرق بالترتيب ويقول لك النتيجة الحقيقية:\n\n'
          '• UPnP / IGD: قراءة بيانات الراوتر وحالة الاتصال الخارجي. موجود في أغلب راوترات البيت.\n'
          '• TR-064: معلومات الجهاز، تغيير اسم الشبكة وكلمة السر والقناة، وقائمة الأجهزة المتصلة. موجود في موديلات كثيرة.\n'
          '• واجهة الويب الخاصة بالموديل: هواوي HG8245 / HG8247 / HG8546 (فودافون وأورنج مصر)، ZTE ZXHN H267A / H298A، وTP-Link Archer.\n\n'
          'أي خاصية مش مدعومة على راوترك بتظهر «غير متاحة» بدل ما تدّعي إنها شغالة.'
      : 'The app tries three routes in order and reports what actually answered:\n\n'
          '• UPnP / IGD: router details and WAN status. Most home routers.\n'
          '• TR-064: device info, Wi-Fi name, key and channel, connected hosts. Many models.\n'
          '• The model web interface: Huawei HG8245 / HG8247 / HG8546 (Vodafone and Orange Egypt), ZTE ZXHN H267A / H298A, TP-Link Archer.\n\n'
          'Anything your router does not expose shows as not available instead of pretending.';
}
