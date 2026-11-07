import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shared visual language for the prayer-alarm screens, tuned to match the
/// app's premium night aesthetic (glassmorphism panels, gold Cinzel display
/// type, a deep night-sky gradient with a faint star field).

const Color kAlarmGold = Color(0xFFFFD98F);
const Color kAlarmGoldBright = Color(0xFFFFE6A8);
const Color kAlarmMint = Color(0xFF4EDAA1);
const Color kAlarmText = Color(0xFFEFF3FF);
const Color kAlarmTextDim = Color(0xB3D2DAF3);
const Color kAlarmTextFaint = Color(0x80D2DAF3);

const List<Color> kAlarmNightGradient = [
  Color(0xFF0C1B33),
  Color(0xFF0A1526),
  Color(0xFF04070F),
];

/// Full-page night background: vertical gradient + soft gold glow near the top
/// + a faint static star field. Use as the body of an alarm screen.
class AlarmNightBackground extends StatelessWidget {
  const AlarmNightBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: kAlarmNightGradient,
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _StarFieldPainter()),
          ),
          Positioned(
            top: -120,
            left: -40,
            right: -40,
            child: Container(
              height: 320,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 0.9,
                  colors: [
                    kAlarmGold.withValues(alpha: 0.10),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Scaffold with the night background and a Cinzel gold header row (back arrow
/// + title + optional trailing actions).
class AlarmScaffold extends StatelessWidget {
  const AlarmScaffold({
    super.key,
    required this.title,
    required this.child,
    this.actions,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAlarmNightGradient.last,
      body: AlarmNightBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 12, 4),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back, color: kAlarmGold),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.cinzel(
                          color: kAlarmGoldBright,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          shadows: [
                            Shadow(
                              color: kAlarmGold.withValues(alpha: 0.35),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (actions != null) ...actions!,
                  ],
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// Glassmorphism panel matching PremiumSettingsCard, with a configurable glow.
class AlarmGlassCard extends StatelessWidget {
  const AlarmGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.glow = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF111623).withValues(alpha: 0.60),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: kAlarmGold.withValues(alpha: glow ? 0.45 : 0.28),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: glow
                ? kAlarmGold.withValues(alpha: 0.12)
                : Colors.black.withValues(alpha: 0.20),
            blurRadius: glow ? 24 : 16,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// A dark, gold-bordered SnackBar that reads correctly over the night theme.
/// The app's default SnackBar styling renders white-on-white here, so alarm
/// screens use this for all toasts/notices.
SnackBar alarmSnackBar(String message) {
  return SnackBar(
    backgroundColor: const Color(0xFF0E1B30),
    behavior: SnackBarBehavior.floating,
    elevation: 6,
    margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
    duration: const Duration(seconds: 3),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: kAlarmGold.withValues(alpha: 0.45)),
    ),
    content: Row(
      children: [
        const Icon(Icons.info_outline_rounded, color: kAlarmGold, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: GoogleFonts.manrope(
              color: kAlarmText,
              fontSize: 13.5,
              height: 1.35,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Small uppercase gold chip used for badges / citations.
class AlarmChip extends StatelessWidget {
  const AlarmChip(this.text, {super.key, this.color = kAlarmGold});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: GoogleFonts.manrope(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/// A faint, deterministic star field — no randomness at runtime so it never
/// flickers across rebuilds.
class _StarFieldPainter extends CustomPainter {
  const _StarFieldPainter();

  // (xFraction, yFraction, radius, opacity)
  static const List<List<double>> _stars = [
    [0.08, 0.10, 1.1, 0.5], [0.22, 0.06, 0.8, 0.35], [0.35, 0.14, 1.4, 0.6],
    [0.48, 0.05, 0.9, 0.4], [0.61, 0.11, 1.0, 0.45], [0.74, 0.07, 1.3, 0.55],
    [0.88, 0.13, 0.8, 0.3], [0.14, 0.20, 1.0, 0.4], [0.42, 0.23, 0.7, 0.3],
    [0.67, 0.19, 1.1, 0.45], [0.83, 0.24, 0.9, 0.35], [0.05, 0.31, 1.2, 0.5],
    [0.29, 0.33, 0.8, 0.3], [0.55, 0.30, 1.0, 0.4], [0.78, 0.34, 0.7, 0.3],
    [0.93, 0.30, 1.1, 0.4], [0.18, 0.42, 0.9, 0.35], [0.46, 0.40, 1.3, 0.5],
    [0.70, 0.44, 0.8, 0.3], [0.36, 0.52, 1.0, 0.35], [0.62, 0.55, 0.9, 0.3],
    [0.86, 0.50, 1.2, 0.4], [0.11, 0.58, 0.8, 0.3], [0.50, 0.63, 0.7, 0.25],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    for (final s in _stars) {
      paint.color = Colors.white.withValues(alpha: s[3]);
      canvas.drawCircle(
        Offset(s[0] * size.width, s[1] * size.height),
        s[2],
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StarFieldPainter oldDelegate) => false;
}
