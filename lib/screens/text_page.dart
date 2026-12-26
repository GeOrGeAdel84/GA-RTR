import 'package:flutter/material.dart';

import '../widgets/common.dart';

class TextPage extends StatelessWidget {
  const TextPage({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          children: [
            GaTopBar(title: title, back: true),
            GaCard(
              child: Text(body,
                  style: const TextStyle(fontSize: 14, height: 1.7)),
            ),
          ],
        ),
      ),
    );
  }
}
