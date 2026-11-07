import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/services/premium_service.dart';
import '../l10n/app_localizations.dart';
import '../presentation/screens/home_screen.dart' show PremiumMedallion;
import '../presentation/screens/premium_screen.dart';

/// Entrypoint used to capture App Review screenshots of the Premium screen
/// without contacting the store:
///   flutter run -t lib/tools/premium_screenshot_main.dart
/// Pass --dart-define=SUPPORTER=true to capture the active-subscriber state.
void main() {
  runApp(const _PremiumScreenshotApp());
}

const bool _supporter = bool.fromEnvironment('SUPPORTER');

/// `--dart-define=BADGE_PREVIEW=true`: renders the home-corner medallion in
/// both states over day/night home backdrops for quick design review.
const bool _badgePreview = bool.fromEnvironment('BADGE_PREVIEW');

class _BadgePreviewScreen extends StatelessWidget {
  const _BadgePreviewScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: _panel(
              label: 'Day — normal / supporter',
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFE8C883), Color(0xFFD9AE5F)],
              ),
              labelColor: const Color(0xFF6B4E1D),
            ),
          ),
          Expanded(
            child: _panel(
              label: 'Night — normal / supporter',
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF071330), Color(0xFF02030A)],
              ),
              labelColor: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _panel({
    required String label,
    required Gradient gradient,
    required Color labelColor,
  }) {
    return Container(
      decoration: BoxDecoration(gradient: gradient),
      child: SafeArea(
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Builder(
                  builder: (context) => Text(
                    label,
                    style: GoogleFonts.manrope(
                      color: labelColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const Positioned(
              left: 16,
              bottom: 14,
              child: PremiumMedallion(isSupporter: false, isDay: false),
            ),
            const Positioned(
              left: 120,
              bottom: 14,
              child: PremiumMedallion(isSupporter: true, isDay: false),
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumScreenshotApp extends StatelessWidget {
  const _PremiumScreenshotApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      theme: ThemeData.dark(),
      home: _badgePreview
          ? const _BadgePreviewScreen()
          : _supporter
              ? const PremiumScreen(debugIsPremium: true)
              : const PremiumScreen(
                  debugOffer: PremiumOffer(priceLabel: r'$14.99'),
                ),
    );
  }
}
