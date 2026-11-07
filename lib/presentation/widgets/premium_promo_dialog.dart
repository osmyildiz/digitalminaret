import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_constants.dart';
import '../../data/services/premium_service.dart';
import '../../data/services/storage_service.dart';
import '../../l10n/app_localizations.dart';
import '../screens/premium_screen.dart';

const _gold = Color(0xFFFFD98F);
const _paleGold = Color(0xFFFFE6A8);
const _cardBg = Color(0xFF111623);

/// Checks whether it's time to gently introduce Premium, and if so shows the
/// dialog and navigates to [PremiumScreen] on acceptance. Safe to call on
/// every Home launch — it no-ops for subscribers and respects its own
/// cooldown between prompts.
Future<void> maybeShowPremiumPromoDialog(
  BuildContext context, {
  required StorageService storageService,
  required PremiumService premiumService,
}) async {
  final appOpenCount = await storageService.getAppOpenCount();
  final lastShownAt = await storageService.getLastPremiumPromptOpenCount();
  if (!AppConstants.shouldShowPremiumPrompt(
    appOpenCount: appOpenCount,
    lastShownAtOpenCount: lastShownAt,
  )) {
    return;
  }

  if (await premiumService.isPremium()) {
    return;
  }
  if (!context.mounted) {
    return;
  }

  await storageService.setLastPremiumPromptOpenCount(appOpenCount);
  if (!context.mounted) {
    return;
  }

  final wantsToSeePremium = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.black.withValues(alpha: 0.65),
    transitionDuration: const Duration(milliseconds: 400),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return Center(
        child: Material(
          color: Colors.transparent,
          child: _PremiumPromoCard(
            onSeePremium: () => Navigator.of(dialogContext).pop(true),
            onDismiss: () => Navigator.of(dialogContext).pop(false),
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

  if (wantsToSeePremium == true && context.mounted) {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PremiumScreen()),
    );
  }
}

class _PremiumPromoCard extends StatelessWidget {
  const _PremiumPromoCard({
    required this.onSeePremium,
    required this.onDismiss,
  });

  final VoidCallback onSeePremium;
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.06),
                    border: Border.all(color: _gold.withValues(alpha: 0.35)),
                  ),
                  child: const Icon(
                    Icons.workspace_premium_rounded,
                    color: _gold,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.premium,
                  style: GoogleFonts.cinzel(
                    color: _paleGold,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.premiumPromptBody,
                  style: GoogleFonts.manrope(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.5,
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
                        onTap: onSeePremium,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          child: Text(
                            l10n.premiumPromptCta,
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
            ),
          ),
        ),
      ),
    );
  }
}
