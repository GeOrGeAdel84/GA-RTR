import 'package:flutter/material.dart';

/// Arabic first, English one tap away. Plain maps: no server, no download.
class L {
  final bool ar;
  const L(this.ar);

  static const Map<String, List<String>> _s = {
    'security': ['الحماية', 'Security'],
    'bio_title': ['الدخول بالبصمة', 'Unlock with fingerprint / Face ID'],
    'bio_sub': [
      'تسجيل الدخول مرة واحدة، وبعدها تفتح التطبيق ببصمة إصبعك أو وجهك بدل كتابة كلمة السر.',
      'Sign in once; after that the app opens with your fingerprint or face instead of the password.'
    ],
    'bio_save': [
      'احفظ كلمة السر خلف بصمة الجهاز',
      'Save the password behind the phone lock'
    ],
    'bio_unlock': ['افتح بالبصمة', 'Unlock with biometrics'],
    'bio_or': ['أو اكتب كلمة السر', 'or type the password'],
    'bio_unsupported': [
      'البصمة تعمل في تطبيق الأندرويد أو الآيفون فقط، والصفحة هنا لتجربة الواجهة.',
      'Biometrics work in the Android or iPhone app; this page is for trying the interface.'
    ],
    'bio_none_enrolled': [
      'لا توجد بصمة مسجلة على هذا الجهاز. أضف بصمة أو بصمة الوجه من إعدادات الجهاز أولاً.',
      'No fingerprint or face is enrolled on this phone. Add one in the device settings first.'
    ],
    'bio_clear': ['امسح بيانات الدخول المحفوظة', 'Delete the saved login'],
    'bio_failed': [
      'لم تنجح البصمة. اكتب كلمة السر للمتابعة.',
      'Biometrics did not pass. Type the password to continue.'
    ],
    'bio_prompt': ['افتح GA-RTR', 'Unlock GA-RTR'],
    'bio_need_login': [
      'سجّل الدخول أولاً، وسيتم حفظ كلمة السر خلف البصمة.',
      'Sign in first and the password is saved behind biometrics.'
    ],
    'app_name': ['GA-RTR', 'GA-RTR'],
    'tagline': ['إدارة الراوتر ببساطة', 'Smart RTR management'],
    'tab_home': ['الرئيسية', 'Home'],
    'tab_vip': ['فيتا', 'VIP'],
    'tab_account': ['حسابي', 'Account'],
    'connected': ['متصل بالشبكة', 'Connected'],
    'not_connected': ['غير متصل', 'Not connected'],
    'scanning': ['جاري البحث عن الراوتر', 'Looking for your router'],
    'network_name': ['اسم الشبكة', 'Network name'],
    'model': ['الموديل', 'Model'],
    'unknown': ['غير معروف', 'Unknown'],
    'edit_router': ['تعديل بيانات الراوتر', 'Edit router details'],
    'devices': ['الأجهزة المتصلة', 'Connected devices'],
    'devices_hint': ['اضغط «الأجهزة المتصلة» لعرضها وحظر أي جهاز',
      'Tap Connected devices to see them and block any device'],
    'tools': ['أدوات التحكم', 'Control tools'],
    'rename': ['تغيير الاسم', 'Rename network'],
    'password': ['تغيير كلمة السر', 'Change password'],
    'speed': ['اختبار سرعة الإنترنت', 'Internet speed test'],
    'filter': ['حظر الأجهزة', 'Block devices'],
    'filter_title': ['حظر الأجهزة', 'Block devices'],
    'demo_badge': ['وضع تجربة', 'Demo mode'],
    'demo_line': ['بيانات هذه الشاشة تجريبية، وليست قراءة من راوترك.',
      'This screen shows sample data, not a reading from your router.'],
    'web_line': ['المتصفح لا يستطيع التحكم في الراوتر داخل شبكتك مثل التطبيق، فالصفحة لتجربة الواجهة والخطوات فقط.',
      'A browser cannot drive the router on your network the way the app does, so this page is for trying the interface and the flow.'],
    'choose_network': ['اختر الشبكة التي سيتم تعديلها', 'Choose the network to edit'],
    'choose_network_sub': [
      'هذه الشبكات الموجودة على الراوتر. اختر واحدة، والتعديل سيطبق عليها وحدها دون باقي الشبكات.',
      'These are the networks on your router. Pick one; the change applies to it only.'
    ],
    'visible': ['ظاهرة', 'Visible'],
    'hidden': ['مخفية', 'Hidden'],
    'current_name': ['الاسم الحالي', 'Current name'],
    'apply_note': ['التعديل سيطبق على', 'Change applies to'],
    'new_name': ['اسم الشبكة الجديد', 'New network name'],
    'new_name_hint': ['مثال: Home_WiFi', 'e.g. Home_WiFi'],
    'new_password': ['كلمة سر الشبكة (الزامية)', 'Network password (required)'],
    'new_password_hint': ['كلمة سر قوية لا تقل عن 8 خانات', 'A strong password, 8 characters or more'],
    'apply': ['تطبيق التعديل', 'Apply change'],
    'channel': ['القناة', 'Channel'],
    'change_channel': ['تغيير القناة', 'Change channel'],
    'saved_ok': ['تم تطبيق التعديل على الراوتر', 'Change applied on the router'],
    'save_failed': ['الراوتر لم يقبل التعديل', 'The router refused the change'],
    'download': ['التحميل', 'Download'],
    'ping': ['البينغ (مللي ثانية)', 'Ping (ms)'],
    'run_test': ['ابدأ الاختبار', 'Start test'],
    'retest': ['إعادة الاختبار', 'Test again'],
    'test_done': ['اكتمل الاختبار', 'Test complete'],
    'test_running': ['جاري القياس...', 'Measuring...'],
    'mbps': ['ميجابت / ثانية', 'Mbps'],
    'real_measure': ['قياس حقيقي من داخل التطبيق', 'Measured inside the app'],
    'speed_note': [
      'قياس حقيقي للتحميل من سيرفر قياس عام عبر اتصالك الحالي. يستهلك الاختبار بيانات من اتصالك.',
      'A real download measurement from a public test server over your connection. It uses data.'
    ],
    'speed_failed': ['القياس فشل. اتأكد من الاتصال بالإنترنت.', 'The test failed. Check the connection.'],
    'devices_sub': ['%d جهاز متصل بشبكتك الآن. اضغط «حظر» لمنع أي جهاز.',
      '%d devices on your network now. Tap Block to stop any device.'],
    'block': ['حظر', 'Block'],
    'unblock': ['إلغاء الحظر', 'Unblock'],
    'blocked': ['محظور', 'Blocked'],
    'cut': ['قطع الإنترنت', 'Cut internet'],
    'quota': ['حد الاستهلاك', 'Data limit'],
    'time_limit': ['حد الوقت', 'Time limit'],
    'refresh': ['تحديث', 'Refresh'],
    'no_devices': ['لم يتم العثور على أجهزة. اضغط تحديث.', 'No devices found. Tap refresh.'],
    'account': ['حسابي', 'Account'],
    'signed_in': ['مسجل الدخول باسم', 'Signed in as'],
    'login_router': ['تسجيل دخول راوتر جديد', 'Log in to a new router'],
    'login_router_sub': ['لإعداد راوتر آخر أو تغييره', 'To set up or switch another router'],
    'vip': ['VIP', 'VIP'],
    'vip_sub': ['مميزات احترافية – قريبًا', 'Pro features - coming soon'],
    'language': ['لغة التطبيق', 'App language'],
    'theme': ['المظهر', 'Theme'],
    'light': ['نهاري', 'Light'],
    'dark': ['ليلي', 'Dark'],
    'models': ['الموديلات المدعومة', 'Supported models'],
    'report': ['إبلاغ عن موديل غير مدعوم', 'Report an unsupported model'],
    'report_sub': ['أرسل اسم الموديل عبر واتساب', 'Send the model name on WhatsApp'],
    'privacy': ['سياسة الخصوصية', 'Privacy policy'],
    'logs': ['سجل التشخيص', 'Diagnostic log'],
    'about': ['عن التطبيق', 'About'],
    'version': ['الإصدار', 'Version'],
    'login_title': ['الدخول إلى الراوتر', 'Sign in to the router'],
    'router_ip': ['عنوان الراوتر', 'Router address'],
    'username': ['اسم المستخدم', 'Username'],
    'pass_label': ['كلمة السر', 'Password'],
    'connect': ['دخول', 'Sign in'],
    'cancel': ['إلغاء', 'Cancel'],
    'ok': ['حسناً', 'OK'],
    'close': ['إغلاق', 'Close'],
    'login_failed': ['تعذر الدخول. تأكد من اسم المستخدم وكلمة السر.', 'Sign-in failed. Check the username and password.'],
    'use_creds': ['استخدم بيانات الدخول المكتوبة على الراوتر نفسه. التطبيق لا يرسل كلمة السر لأي مكان.',
      'Use the login printed on the router itself. The app never sends the password anywhere.'],
    'save_creds': ['احفظ البيانات على الجهاز', 'Save these details on this device'],
    'unsupported': ['هذه الخاصية غير متاحة على هذا الراوتر', 'This feature is not available on this router'],
    'capabilities': ['ما يدعمه راوترك', 'What your router supports'],
    'gateway': ['البوابة', 'Gateway'],
    'protocols': ['البروتوكولات', 'Protocols'],
    'wan_ip': ['IP الخارجي', 'WAN IP'],
    'uptime': ['مدة التشغيل', 'Uptime'],
    'copy': ['نسخ', 'Copy'],
    'clear': ['مسح', 'Clear'],
    'copied': ['تم النسخ', 'Copied'],
    'block_ok': ['تم حظر الجهاز', 'Device blocked'],
    'block_unsupported': ['هذا الراوتر لا يسمح بالحظر من التطبيق', 'This router does not allow blocking from the app'],
    'quota_ok': ['تم ضبط حد الاستهلاك', 'Data limit set'],
    'time_ok': ['تم ضبط حد الوقت', 'Time limit set'],
    'no_router': ['لم يتم العثور على راوتر على الشبكة', 'No router found on this network'],
    'vip_f1': ['حماية متقدمة للشبكة', 'Advanced network protection'],
    'vip_f2': ['تقارير استخدام مفصلة', 'Detailed usage reports'],
    'vip_f3': ['جدولة قطع الإنترنت عن الأجهزة', 'Scheduled device cut-off'],
    'vip_f4': ['دعم أولوية في المساعدة', 'Priority support'],
    'soon': ['قريبًا', 'Soon'],
    'scenarios': ['سيناريوهات الاختبار', 'Test scenarios'],
    'per_device': ['حظر وتحكم الأجهزة', 'Block and control devices'],
    'gb': ['جيجابايت', 'GB'],
    'hours': ['ساعة', 'hours'],
    'set': ['ضبط', 'Set'],
    'quota_title': ['حد استهلاك الجهاز', 'Device data limit'],
    'time_title': ['حد وقت الجهاز', 'Device time limit'],
    'from': ['من', 'From'],
    'to': ['إلى', 'To'],
    'demo_switch': ['تبديل بيانات التجربة', 'Toggle sample data'],
    'available': ['متاح', 'Available'],
    'rate_limit': ['حد السرعة', 'Speed cap'],
    'rate_title': ['حد سرعة الجهاز', 'Device speed cap'],
    'rate_hint': ['بالكيلوبت في الثانية، مثال 4096', 'In kbps, e.g. 4096'],
    'rate_ok': ['تم ضبط حد السرعة', 'Speed cap set'],
    'quota_absent': [
      'الموديل ده مفيهوش حد استهلاك بالجيجا، بس فيه حد سرعة.',
      'This model has no byte quota, but it does have a speed cap.'
    ],
    'not_available': ['غير متاح', 'Not available'],
    'per_device_note': [
      'اللي مكتوب «غير متاح» ده مش موجود في الموديل ده نفسه، مش عيب في التطبيق.',
      'A row marked not available is missing on this model itself, not in the app.'
    ],
  };

  String t(String key) {
    final v = _s[key];
    if (v == null) return key;
    return ar ? v[0] : v[1];
  }

  TextDirection get dir => ar ? TextDirection.rtl : TextDirection.ltr;
}
