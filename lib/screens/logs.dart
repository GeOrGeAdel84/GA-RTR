import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../log.dart';
import '../theme.dart';
import '../widgets/common.dart';

class LogsScreen extends StatefulWidget {
  const LogsScreen({super.key});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  @override
  Widget build(BuildContext context) {
    final l = app.l;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final text = GaLog.asText();
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            GaTopBar(title: l.t('logs'), back: true),
            GaCard(
              child: Text(
                text.isEmpty ? '-' : text,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.5,
                  color: dark ? GaColors.darkMuted : GaColors.lightMuted,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: text));
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l.t('copied'))));
                    },
                    child: Text(l.t('copy')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      await GaLog.clear();
                      setState(() {});
                    },
                    child: Text(l.t('clear'),
                        style: const TextStyle(color: GaColors.danger)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
