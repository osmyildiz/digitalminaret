import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:upgrader/upgrader.dart';

/// [UpgradeAlert] wraps its dialog in the platform's stock [AlertDialog] /
/// [CupertinoAlertDialog], which reads as a jarring system sheet next to the
/// app's own glassmorphic dialogs (see [showSatisfactionPrompt],
/// [maybeShowPremiumPromoDialog]). `upgrader` deliberately leaves
/// [UpgradeAlertState.showTheDialog] overridable so hosts can swap in their
/// own presentation without reimplementing version-check plumbing — this
/// subclass does that, rendering the same blurred gold-on-navy / gold-on-cream
/// card used everywhere else, tinted for the current day/night prayer phase.
class ThemedUpgradeAlert extends UpgradeAlert {
  ThemedUpgradeAlert({
    super.key,
    required this.isDay,
    super.upgrader,
    super.showIgnore,
    super.showLater,
    super.showReleaseNotes,
    super.child,
  });

  final bool isDay;

  @override
  UpgradeAlertState createState() => _ThemedUpgradeAlertState();
}

class _ThemedUpgradeAlertState extends UpgradeAlertState {
  @override
  void showTheDialog({
    Key? key,
    required BuildContext context,
    required String? title,
    required String message,
    required String? releaseNotes,
    required bool barrierDismissible,
    required UpgraderMessages messages,
  }) {
    if (!context.mounted) {
      return;
    }

    final themedWidget = widget as ThemedUpgradeAlert;
    final isDay = themedWidget.isDay;
    final isBlocked = widget.upgrader.blocked();
    final showLater = isBlocked ? false : widget.showLater;
    final showIgnore = isBlocked ? false : widget.showIgnore;

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withValues(alpha: 0.65),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: UpgradeAlertCard(
              isDay: isDay,
              title: title ?? '',
              message: message,
              updateLabel:
                  messages.message(UpgraderMessage.buttonTitleUpdate) ?? '',
              laterLabel: messages.message(UpgraderMessage.buttonTitleLater),
              ignoreLabel:
                  messages.message(UpgraderMessage.buttonTitleIgnore),
              showLater: showLater,
              showIgnore: showIgnore,
              onUpdate: () => onUserUpdated(dialogContext, true),
              onLater: showLater
                  ? () => onUserLater(dialogContext, true)
                  : null,
              onIgnore: showIgnore
                  ? () => onUserIgnored(dialogContext, true)
                  : null,
            ),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: Curves.easeOutBack.transform(anim1.value),
          child: FadeTransition(opacity: anim1, child: child),
        );
      },
    );
  }
}

/// Exposed (not private) so preview/QA tooling can render both the day and
/// night variants without going through the full version-check flow.
class UpgradeAlertCard extends StatelessWidget {
  const UpgradeAlertCard({
    super.key,
    required this.isDay,
    required this.title,
    required this.message,
    required this.updateLabel,
    required this.laterLabel,
    required this.ignoreLabel,
    required this.showLater,
    required this.showIgnore,
    required this.onUpdate,
    required this.onLater,
    required this.onIgnore,
  });

  final bool isDay;
  final String title;
  final String message;
  final String updateLabel;
  final String? laterLabel;
  final String? ignoreLabel;
  final bool showLater;
  final bool showIgnore;
  final VoidCallback onUpdate;
  final VoidCallback? onLater;
  final VoidCallback? onIgnore;

  // Night palette matches the app's other dialogs (satisfaction prompt,
  // premium promo). Day palette mirrors the gold daytime prayer background,
  // with dark ink instead of white so text stays legible on cream.
  static const _nightBg = Color(0xFF111623);
  static const _nightGold = Color(0xFFFFD98F);
  static const _nightTitle = Color(0xFFFFE6A8);
  static const _nightBody = Colors.white70;
  static const _nightMuted = Colors.white54;

  static const _dayBg = Color(0xFFFFF7E8);
  static const _dayGold = Color(0xFFC9922A);
  static const _dayTitle = Color(0xFF1B2C49);
  static const _dayBody = Color(0xFF35425C);
  static const _dayMuted = Color(0xFF6B7690);

  @override
  Widget build(BuildContext context) {
    final bg = isDay ? _dayBg : _nightBg;
    final gold = isDay ? _dayGold : _nightGold;
    final titleColor = isDay ? _dayTitle : _nightTitle;
    final bodyColor = isDay ? _dayBody : _nightBody;
    final mutedColor = isDay ? _dayMuted : _nightMuted;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: isDay ? 0.92 : 0.65),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: gold.withValues(alpha: 0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: gold.withValues(alpha: 0.15),
            blurRadius: 30,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome_rounded, color: gold, size: 36),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: GoogleFonts.cinzel(
                    color: titleColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: GoogleFonts.manrope(
                    color: bodyColor,
                    fontSize: 14,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [gold, gold.withValues(alpha: 0.75)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: gold.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: onUpdate,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          child: Text(
                            updateLabel,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.manrope(
                              color: const Color(0xFF111623),
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (showLater || showIgnore) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (showLater && laterLabel != null)
                        TextButton(
                          onPressed: onLater,
                          child: Text(
                            laterLabel!,
                            style: GoogleFonts.manrope(
                              color: mutedColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      if (showIgnore && ignoreLabel != null)
                        TextButton(
                          onPressed: onIgnore,
                          child: Text(
                            ignoreLabel!,
                            style: GoogleFonts.manrope(
                              color: mutedColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
