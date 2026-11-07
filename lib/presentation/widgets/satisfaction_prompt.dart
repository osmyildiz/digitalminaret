import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../l10n/app_localizations.dart';

/// What the user picked in [showSatisfactionPrompt].
enum SatisfactionChoice {
  /// Happy with the app, and confirmed they'd like to leave a store review.
  happyRateNow,

  /// Has a suggestion — should be routed to the feedback screen.
  hasFeedback,
}

const _gold = Color(0xFFFFD98F);
const _paleGold = Color(0xFFFFE6A8);
const _cardBg = Color(0xFF111623);

/// Shows a two-step "how are we doing?" dialog: first a simple happy /
/// has-a-suggestion choice, then — only if happy — a warm nudge to leave a
/// store review. Returns the final choice, or null if dismissed.
Future<SatisfactionChoice?> showSatisfactionPrompt(BuildContext context) {
  return showGeneralDialog<SatisfactionChoice>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.black.withValues(alpha: 0.65),
    transitionDuration: const Duration(milliseconds: 400),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      var showThankYou = false;
      return Center(
        child: Material(
          color: Colors.transparent,
          child: StatefulBuilder(
            builder: (context, setState) {
              return _SatisfactionCard(
                showThankYou: showThankYou,
                onHappy: () => setState(() => showThankYou = true),
                onFeedback: () => Navigator.of(
                  dialogContext,
                ).pop(SatisfactionChoice.hasFeedback),
                onRateNow: () => Navigator.of(
                  dialogContext,
                ).pop(SatisfactionChoice.happyRateNow),
                onDismiss: () => Navigator.of(dialogContext).pop(),
              );
            },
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

class _SatisfactionCard extends StatelessWidget {
  const _SatisfactionCard({
    required this.showThankYou,
    required this.onHappy,
    required this.onFeedback,
    required this.onRateNow,
    required this.onDismiss,
  });

  final bool showThankYou;
  final VoidCallback onHappy;
  final VoidCallback onFeedback;
  final VoidCallback onRateNow;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      decoration: BoxDecoration(
        color: _cardBg.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _gold.withValues(alpha: 0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: _gold.withValues(alpha: 0.15),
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
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: showThankYou
                  ? _ThankYouStep(
                      key: const ValueKey('thankYou'),
                      onRateNow: onRateNow,
                      onDismiss: onDismiss,
                    )
                  : _QuestionStep(
                      key: const ValueKey('question'),
                      l10n: l10n,
                      onHappy: onHappy,
                      onFeedback: onFeedback,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestionStep extends StatelessWidget {
  const _QuestionStep({
    super.key,
    required this.l10n,
    required this.onHappy,
    required this.onFeedback,
  });

  final AppLocalizations l10n;
  final VoidCallback onHappy;
  final VoidCallback onFeedback;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.favorite_border_rounded,
          color: _gold,
          size: 36,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.satisfactionTitle,
          style: GoogleFonts.cinzel(
            color: _paleGold,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.satisfactionMessage,
          style: GoogleFonts.manrope(
            color: Colors.white70,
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
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD98F), Color(0xFFD4AF37)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: _gold.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onHappy,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  child: Text(
                    l10n.satisfactionHappyButton,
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
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: onFeedback,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: BorderSide(color: _gold.withValues(alpha: 0.4)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              l10n.satisfactionFeedbackButton,
              style: GoogleFonts.manrope(
                color: _paleGold,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ThankYouStep extends StatelessWidget {
  const _ThankYouStep({
    super.key,
    required this.onRateNow,
    required this.onDismiss,
  });

  final VoidCallback onRateNow;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.auto_awesome_rounded, color: _gold, size: 36),
        const SizedBox(height: 16),
        Text(
          l10n.satisfactionThankYouTitle,
          style: GoogleFonts.cinzel(
            color: _paleGold,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.satisfactionThankYouMessage,
          style: GoogleFonts.manrope(
            color: Colors.white70,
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
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD98F), Color(0xFFD4AF37)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: _gold.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onRateNow,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  child: Text(
                    l10n.satisfactionRateNow,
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
        const SizedBox(height: 6),
        TextButton(
          onPressed: onDismiss,
          child: Text(
            l10n.notNow,
            style: GoogleFonts.manrope(
              color: Colors.white54,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
