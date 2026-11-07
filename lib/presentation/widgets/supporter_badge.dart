import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../l10n/app_localizations.dart';

/// Gold "Supporter" pill shown to active Premium subscribers.
class SupporterBadge extends StatelessWidget {
  const SupporterBadge({super.key, this.compact = false});

  /// Compact variant for list tiles (smaller padding, icon and font).
  final bool compact;

  static const Color _gold = Color(0xFFFFD98F);

  @override
  Widget build(BuildContext context) {
    final shieldSize = compact ? 20.0 : 28.0;
    final fontSize = compact ? 12.0 : 14.0;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 3 : 6,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: _gold.withValues(alpha: 0.15),
        border: Border.all(color: _gold.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/supporter_shield.png',
            height: shieldSize,
          ),
          const SizedBox(width: 5),
          Text(
            AppLocalizations.of(context)!.supporterBadge,
            style: GoogleFonts.manrope(
              color: _gold,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
