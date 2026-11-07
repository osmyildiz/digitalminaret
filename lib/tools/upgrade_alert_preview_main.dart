import 'package:flutter/material.dart';

import '../presentation/widgets/themed_upgrade_alert.dart';

/// Renders the ThemedUpgradeAlert card in both day and night variants,
/// stacked, without going through the real version-check flow:
///   flutter run -t lib/tools/upgrade_alert_preview_main.dart
void main() {
  runApp(const _UpgradeAlertPreviewApp());
}

class _UpgradeAlertPreviewApp extends StatelessWidget {
  const _UpgradeAlertPreviewApp();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: _PreviewScreen(),
    );
  }
}

class _PreviewScreen extends StatelessWidget {
  const _PreviewScreen();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            color: const Color(0xFFE8C883),
            alignment: Alignment.center,
            child: UpgradeAlertCard(
              isDay: true,
              title: 'Update Available',
              message:
                  'A new version of Digital Minaret is available with the '
                  'latest fixes and improvements.',
              updateLabel: 'Update Now',
              laterLabel: 'Later',
              ignoreLabel: 'Ignore',
              showLater: true,
              showIgnore: false,
              onUpdate: () {},
              onLater: () {},
              onIgnore: () {},
            ),
          ),
        ),
        Expanded(
          child: Container(
            color: const Color(0xFF071330),
            alignment: Alignment.center,
            child: UpgradeAlertCard(
              isDay: false,
              title: 'Update Available',
              message:
                  'A new version of Digital Minaret is available with the '
                  'latest fixes and improvements.',
              updateLabel: 'Update Now',
              laterLabel: 'Later',
              ignoreLabel: 'Ignore',
              showLater: true,
              showIgnore: false,
              onUpdate: () {},
              onLater: () {},
              onIgnore: () {},
            ),
          ),
        ),
      ],
    );
  }
}
