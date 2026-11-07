import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../l10n/app_localizations.dart';
import 'alarm_theme.dart';

/// "Alarm Rehberi" — a visual guide to how the prayer alarm works (SPEC §9).
///
/// Centerpiece is a painted "night journey" infographic (Maghrib → night →
/// Tahajjud zone → Fajr → Shuruq). Below it, three tappable topic cards
/// (Tehecüd / Sabah / Alarm) each open a rich detail sheet. No network, all
/// static — matched to the app's premium night aesthetic.
class HowItWorksScreen extends StatelessWidget {
  const HowItWorksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlarmScaffold(
      title: l10n.paGuideTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(
            l10n.paGuideIntro,
            style: GoogleFonts.manrope(
              color: kAlarmTextDim,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          const _NightJourneyCard(),
          const SizedBox(height: 18),
          _TopicCard(
            icon: Icons.directions_walk_rounded,
            title: l10n.paHowItWorks,
            teaser: l10n.paGuideAlarmTeaser,
            onTap: () => _openSheet(context, _alarmDetail(l10n)),
          ),
        ],
      ),
    );
  }

  void _openSheet(BuildContext context, _TopicDetail detail) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _DetailSheet(detail: detail),
    );
  }

  // --- detail content ------------------------------------------------------

  _TopicDetail _alarmDetail(AppLocalizations l10n) => _TopicDetail(
        icon: Icons.directions_walk_rounded,
        title: l10n.paHowItWorks,
        blocks: [
          _DetailBlock(
            heading: l10n.paAlarmBlock1Heading,
            body: l10n.paAlarmBlock1Body,
          ),
          _DetailBlock(
            heading: l10n.paAlarmBlock2Heading,
            body: l10n.paAlarmBlock2Body,
          ),
          _DetailBlock(
            heading: l10n.paAlarmBlock3Heading,
            body: l10n.paAlarmBlock3Body,
          ),
          _DetailBlock(
            heading: l10n.paAlarmBlock4Heading,
            body: l10n.paAlarmBlock4Body,
          ),
        ],
      );
}

// --- night journey infographic --------------------------------------------

class _NightJourneyCard extends StatelessWidget {
  const _NightJourneyCard();

  @override
  Widget build(BuildContext context) {
    return AlarmGlassCard(
      glow: true,
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.paNightJourney,
            style: GoogleFonts.cinzel(
              color: kAlarmGoldBright,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 92,
            child: LayoutBuilder(
              builder: (context, c) => _NightJourney(width: c.maxWidth),
            ),
          ),
        ],
      ),
    );
  }
}

class _NightJourney extends StatelessWidget {
  const _NightJourney({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Marker positions as fractions across the night track.
    const trackTop = 30.0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // The night track with a dawn gradient toward the right.
        Positioned(
          left: 0,
          right: 0,
          top: trackTop,
          child: Container(
            height: 10,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF1B2C4A),
                  Color(0xFF24304F),
                  Color(0xFF3A3A66),
                  Color(0xFF7A5A8A),
                  Color(0xFFE0A85C),
                ],
                stops: [0.0, 0.45, 0.66, 0.83, 1.0],
              ),
            ),
          ),
        ),
        // Third / sixth division ticks.
        for (final f in const [0.66, 0.83])
          Positioned(
            left: width * f - 1,
            top: trackTop - 4,
            child: Container(
              width: 2,
              height: 18,
              color: kAlarmGold.withValues(alpha: 0.5),
            ),
          ),
        // Markers (icon + label), centered on their fraction.
        _marker(0.0, Icons.nightlight_round, l10n.paMarkerEvening,
            kAlarmTextDim, width,
            above: true),
        _marker(0.66, FlutterIslamicIcons.crescentMoon, '⅓', kAlarmGold, width,
            above: true, big: true),
        _marker(0.83, FlutterIslamicIcons.crescentMoon, '⅙',
            kAlarmGold.withValues(alpha: 0.8), width,
            above: false),
        _marker(1.0, Icons.wb_twilight_rounded, l10n.paMarkerFajr,
            kAlarmGoldBright, width,
            above: true),
      ],
    );
  }

  Widget _marker(
    double f,
    IconData icon,
    String label,
    Color color,
    double w, {
    required bool above,
    bool big = false,
  }) {
    const iconW = 30.0;
    final left = (w * f - iconW / 2).clamp(0.0, w - iconW);
    return Positioned(
      left: left,
      top: above ? -2 : 46,
      child: SizedBox(
        width: iconW,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (above) ...[
              Icon(icon, color: color, size: big ? 22 : 16),
              const SizedBox(height: 2),
              _label(label, color),
            ] else ...[
              _label(label, color),
              const SizedBox(height: 2),
              Icon(icon, color: color, size: 16),
            ],
          ],
        ),
      ),
    );
  }

  Widget _label(String t, Color color) => Text(
        t,
        textAlign: TextAlign.center,
        style: GoogleFonts.manrope(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      );
}

// --- topic card + detail sheet ---------------------------------------------

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.icon,
    required this.title,
    required this.teaser,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String teaser;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AlarmGlassCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: kAlarmGold.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                  border:
                      Border.all(color: kAlarmGold.withValues(alpha: 0.30)),
                ),
                child: Icon(icon, color: kAlarmGold, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.manrope(
                        color: kAlarmText,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      teaser,
                      style: GoogleFonts.manrope(
                        color: kAlarmTextFaint,
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0x66FFD98F)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicDetail {
  const _TopicDetail({
    required this.icon,
    required this.title,
    required this.blocks,
  });

  final IconData icon;
  final String title;
  final List<_DetailBlock> blocks;
}

class _DetailBlock {
  const _DetailBlock({required this.heading, required this.body});

  final String heading;
  final String body;
}

class _DetailSheet extends StatelessWidget {
  const _DetailSheet({required this.detail});

  final _TopicDetail detail;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.62,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, controller) => Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0E1B30), Color(0xFF060A14)],
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: kAlarmGold.withValues(alpha: 0.25)),
        ),
        child: ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: kAlarmGold.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Icon(detail.icon, color: kAlarmGold, size: 26),
                const SizedBox(width: 12),
                Text(
                  detail.title,
                  style: GoogleFonts.cinzel(
                    color: kAlarmGoldBright,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final block in detail.blocks) ...[
              const SizedBox(height: 18),
              Text(
                block.heading,
                style: GoogleFonts.manrope(
                  color: kAlarmText,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                block.body,
                style: GoogleFonts.manrope(
                  color: kAlarmTextDim,
                  fontSize: 14.5,
                  height: 1.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
