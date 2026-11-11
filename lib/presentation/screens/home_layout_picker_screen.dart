import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/enums/home_layout.dart';
import '../../core/utils/locale_string.dart';
import '../../l10n/app_localizations.dart';
import '../providers/settings_provider.dart';

/// Full-screen home layout chooser: one large preview card per layout,
/// swiped horizontally. Picking a card saves it and returns to Settings.
class HomeLayoutPickerScreen extends StatefulWidget {
  const HomeLayoutPickerScreen({super.key});

  /// Localized name of a layout, shared with the Settings tile.
  static String layoutName(BuildContext context, HomeLayout layout) {
    final l = AppLocalizations.of(context)!;
    switch (layout) {
      case HomeLayout.nextFocus:
        return l.homeLayoutNextFocus;
      case HomeLayout.currentFocus:
        return l.homeLayoutCurrentFocus;
      case HomeLayout.classic:
        return l.homeLayoutClassic;
      case HomeLayout.allTimes:
        return l.homeLayoutAllTimes;
    }
  }

  static String layoutDescription(BuildContext context, HomeLayout layout) {
    final l = AppLocalizations.of(context)!;
    switch (layout) {
      case HomeLayout.nextFocus:
        return l.homeLayoutNextFocusDesc;
      case HomeLayout.currentFocus:
        return l.homeLayoutCurrentFocusDesc;
      case HomeLayout.classic:
        return l.homeLayoutClassicDesc;
      case HomeLayout.allTimes:
        return l.homeLayoutAllTimesDesc;
    }
  }

  @override
  State<HomeLayoutPickerScreen> createState() => _HomeLayoutPickerScreenState();
}

const _gold = Color(0xFFFFD98F);
const _goldLight = Color(0xFFFFE6A8);
const _navyTop = Color(0xFF0B1A33);
const _navyBottom = Color(0xFF16305A);

class _HomeLayoutPickerScreenState extends State<HomeLayoutPickerScreen>
    with SingleTickerProviderStateMixin {
  late final PageController _pages;
  late final AnimationController _pulse;
  late int _index;
  bool _saving = false;
  // Preview palette; starts on whatever the sky is doing right now.
  bool _night = DateTime.now().hour < 6 || DateTime.now().hour >= 18;

  @override
  void initState() {
    super.initState();
    final current = context.read<SettingsProvider>().settings.homeLayout;
    _index = HomeLayout.values.indexOf(current);
    _pages = PageController(initialPage: _index, viewportFraction: 0.72);
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pages.dispose();
    _pulse.dispose();
    super.dispose();
  }

  void _go(int delta) {
    final target = (_index + delta).clamp(0, HomeLayout.values.length - 1);
    _pages.animateToPage(
      target,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _choose(HomeLayout layout) async {
    if (_saving) return;
    setState(() => _saving = true);
    HapticFeedback.mediumImpact();
    final provider = context.read<SettingsProvider>();
    await provider.saveSettings(provider.settings.copyWith(homeLayout: layout));
    // Brief beat so the check mark registers, then back to Settings.
    await Future<void>.delayed(const Duration(milliseconds: 380));
    if (mounted) Navigator.of(context).pop(layout);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final selected = context.watch<SettingsProvider>().settings.homeLayout;
    final layouts = HomeLayout.values;
    final focused = layouts[_index];
    final isFocusedSelected = focused == selected;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _navyTop,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_navyTop, _navyBottom],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back, color: _goldLight),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          l.homeLayoutPickerTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cinzel(
                            color: _goldLight,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                _DayNightToggle(
                  night: _night,
                  dayLabel: l.homeLayoutDay,
                  nightLabel: l.homeLayoutNight,
                  onChanged: (v) {
                    HapticFeedback.selectionClick();
                    setState(() => _night = v);
                  },
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: layouts.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (context, i) {
                      final layout = layouts[i];
                      return AnimatedBuilder(
                        animation: _pages,
                        builder: (context, child) {
                          var page = _index.toDouble();
                          if (_pages.hasClients &&
                              _pages.position.haveDimensions) {
                            page = _pages.page ?? page;
                          }
                          final dist = (page - i).abs().clamp(0.0, 1.0);
                          return Transform.scale(
                            scale: 1 - dist * 0.08,
                            child: Opacity(
                              opacity: 1 - dist * 0.45,
                              child: child,
                            ),
                          );
                        },
                        child: _LayoutCard(
                          layout: layout,
                          selected: layout == selected,
                          night: _night,
                          onTap: () => _choose(layout),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                // Arrows + page dots.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      _ArrowButton(
                        icon: Icons.arrow_back_rounded,
                        enabled: _index > 0,
                        emphasized: false,
                        pulse: _pulse,
                        onTap: () => _go(-1),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < layouts.length; i++)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                width: i == _index ? 22 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: i == _index
                                      ? _gold
                                      : Colors.white.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                          ],
                        ),
                      ),
                      _ArrowButton(
                        icon: Icons.arrow_forward_rounded,
                        enabled: _index < layouts.length - 1,
                        emphasized: true,
                        pulse: _pulse,
                        onTap: () => _go(1),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.homeLayoutSwipeHint,
                  style: GoogleFonts.manrope(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 12,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: () => _choose(focused),
                      style: FilledButton.styleFrom(
                        backgroundColor: isFocusedSelected
                            ? Colors.white.withValues(alpha: 0.10)
                            : _gold,
                        foregroundColor: isFocusedSelected
                            ? _goldLight
                            : _navyTop,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: isFocusedSelected
                              ? BorderSide(color: _gold.withValues(alpha: 0.6))
                              : BorderSide.none,
                        ),
                      ),
                      icon: Icon(
                        isFocusedSelected
                            ? Icons.check_circle_rounded
                            : Icons.check_rounded,
                      ),
                      label: Text(
                        isFocusedSelected
                            ? l.homeLayoutSelected
                            : l.homeLayoutUse,
                        style: GoogleFonts.manrope(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({
    required this.icon,
    required this.enabled,
    required this.emphasized,
    required this.pulse,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final bool emphasized;
  final Animation<double> pulse;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strong = enabled && emphasized;
    return AnimatedBuilder(
      animation: pulse,
      builder: (context, _) {
        final glow = strong ? 0.25 + pulse.value * 0.35 : 0.0;
        return AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: enabled ? 1 : 0.25,
          child: GestureDetector(
            onTap: enabled ? onTap : null,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: strong ? _gold : Colors.white.withValues(alpha: 0.08),
                border: Border.all(
                  color: _gold.withValues(alpha: strong ? 1 : 0.5),
                  width: 1.4,
                ),
                boxShadow: [
                  if (strong)
                    BoxShadow(
                      color: _gold.withValues(alpha: glow),
                      blurRadius: 18,
                      spreadRadius: 2,
                    ),
                ],
              ),
              child: Icon(
                icon,
                size: 28,
                color: strong ? _navyTop : _goldLight,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LayoutCard extends StatelessWidget {
  const _LayoutCard({
    required this.layout,
    required this.selected,
    required this.night,
    required this.onTap,
  });

  final HomeLayout layout;
  final bool selected;
  final bool night;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          children: [
            Expanded(
              child: AspectRatio(
                aspectRatio: 0.5,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: selected
                          ? _gold
                          : Colors.white.withValues(alpha: 0.18),
                      width: selected ? 3 : 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: selected
                            ? _gold.withValues(alpha: 0.35)
                            : Colors.black.withValues(alpha: 0.35),
                        blurRadius: selected ? 26 : 18,
                        spreadRadius: selected ? 1 : 0,
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(27),
                          child: _LayoutMock(layout: layout, night: night),
                        ),
                      ),
                      if (selected)
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _navyTop,
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: _gold),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_rounded,
                                  color: _gold,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  l.homeLayoutSelected,
                                  style: GoogleFonts.manrope(
                                    color: _gold,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              HomeLayoutPickerScreen.layoutName(context, layout),
              textAlign: TextAlign.center,
              style: GoogleFonts.cinzel(
                color: selected ? _gold : _goldLight,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 38,
              child: Text(
                HomeLayoutPickerScreen.layoutDescription(context, layout),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A miniature, hand-drawn home screen in the day palette. Not a
/// screenshot: it uses sample times so every layout reads the same.
class _LayoutMock extends StatelessWidget {
  const _LayoutMock({required this.layout, required this.night});

  final HomeLayout layout;
  final bool night;

  // Day and night palettes mirror the home screen's own phases.
  Color get _bgTop => night ? const Color(0xFF02030A) : const Color(0xFFC99A4E);
  Color get _bgMid => night ? const Color(0xFF071330) : const Color(0xFFD6AC62);
  Color get _bgBottom =>
      night ? const Color(0xFF02030A) : const Color(0xFFE6C07E);
  Color get _accent =>
      night ? const Color(0xFFFFD98F) : const Color(0xFF9A5A1C);
  Color get _ink => night ? const Color(0xFFEFF3FF) : const Color(0xFF15264A);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final current = l.prayerDhuhr.toLocaleUpperCase(context);
    final next = l.prayerAsr.toLocaleUpperCase(context);
    final now = l.nowLabel.toLocaleUpperCase(context);
    final upNext = l.upNext.toLocaleUpperCase(context);

    Widget label(String t) => Text(
      t,
      style: GoogleFonts.manrope(
        color: _ink.withValues(alpha: 0.65),
        fontSize: 8,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
      ),
    );

    Widget big(String ar, String name, String time) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          ar,
          style: GoogleFonts.amiri(fontSize: 40, height: 1.1, color: _accent),
        ),
        Text(
          name,
          style: GoogleFonts.cinzel(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: _accent,
            letterSpacing: 1.2,
          ),
        ),
        Text(
          time,
          style: GoogleFonts.manrope(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            color: _ink,
          ),
        ),
      ],
    );

    Widget small(String ar, String name, String time) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          ar,
          style: GoogleFonts.amiri(fontSize: 18, height: 1.1, color: _accent),
        ),
        Text(
          name,
          style: GoogleFonts.cinzel(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: _accent,
          ),
        ),
        Text(time, style: GoogleFonts.manrope(fontSize: 11, color: _ink)),
      ],
    );

    Widget countdown() => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '01:52:08',
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _accent,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 70,
          height: 3,
          decoration: BoxDecoration(
            color: _ink.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.centerLeft,
          child: Container(
            width: 30,
            decoration: BoxDecoration(
              color: _accent,
              borderRadius: BorderRadius.circular(9),
            ),
          ),
        ),
      ],
    );

    Widget arrow() => Icon(
      Icons.south_rounded,
      color: _accent.withValues(alpha: 0.7),
      size: 18,
    );

    late final Widget body;
    switch (layout) {
      case HomeLayout.nextFocus:
        body = Column(
          children: [
            const Spacer(flex: 3),
            label('— $now —'),
            small('ظهر', current, '12:14'),
            const Spacer(flex: 2),
            label(upNext),
            big('عصر', next, '14:39'),
            const SizedBox(height: 6),
            countdown(),
            const Spacer(flex: 3),
            arrow(),
            const Spacer(),
          ],
        );
      case HomeLayout.currentFocus:
        body = Column(
          children: [
            const Spacer(flex: 3),
            big('ظهر', current, '12:14'),
            const SizedBox(height: 6),
            countdown(),
            const Spacer(flex: 2),
            label('— $upNext —'),
            small('عصر', next, '14:39'),
            const Spacer(flex: 3),
            arrow(),
            const Spacer(),
          ],
        );
      case HomeLayout.classic:
        body = Column(
          children: [
            const Spacer(flex: 3),
            big('ظهر', current, '12:14'),
            const SizedBox(height: 6),
            countdown(),
            const SizedBox(height: 8),
            Text(
              '$next  14:39',
              style: GoogleFonts.cinzel(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: _ink,
              ),
            ),
            const Spacer(flex: 5),
            arrow(),
            const Spacer(),
          ],
        );
      case HomeLayout.allTimes:
        final rows = <(String, String, bool, bool)>[
          (l.prayerFajr, '05:48', false, false),
          (l.prayerSunrise, '07:12', false, false),
          (l.prayerDhuhr, '12:14', true, false),
          (l.prayerAsr, '14:39', false, true),
          (l.prayerMaghrib, '16:58', false, false),
          (l.prayerIsha, '18:21', false, false),
        ];
        body = Column(
          children: [
            const Spacer(flex: 2),
            label(now),
            Text(
              'ظهر',
              style: GoogleFonts.amiri(
                fontSize: 26,
                height: 1.1,
                color: _accent,
              ),
            ),
            Text(
              current,
              style: GoogleFonts.cinzel(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _accent,
              ),
            ),
            const SizedBox(height: 4),
            countdown(),
            const Spacer(),
            for (final r in rows)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: r.$4
                    ? BoxDecoration(
                        color: night
                            ? const Color(0xA0111623)
                            : Colors.white.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _accent, width: 1),
                      )
                    : null,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        r.$1.toLocaleUpperCase(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cinzel(
                          fontSize: r.$4 ? 11 : 10,
                          fontWeight: r.$3 || r.$4
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: r.$3 || r.$4 ? _accent : _ink,
                        ),
                      ),
                    ),
                    Text(
                      r.$2,
                      style: GoogleFonts.manrope(
                        fontSize: r.$4 ? 12 : 11,
                        fontWeight: r.$4 ? FontWeight.w600 : FontWeight.w400,
                        color: _ink,
                      ),
                    ),
                  ],
                ),
              ),
            const Spacer(flex: 2),
          ],
        );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_bgTop, _bgMid, _bgBottom],
        ),
      ),
      child: Stack(
        children: [
          // Faux status/top bar so the mock reads as a phone screen.
          Positioned(
            top: 14,
            left: 14,
            right: 14,
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 5,
                  decoration: BoxDecoration(
                    color: _ink.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                const Spacer(),
                Container(
                  width: 34,
                  height: 14,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: _ink.withValues(alpha: 0.35)),
                  ),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: 200,
                height: 400,
                child: Stack(
                  children: [
                    // Same light shaft that falls from the top of the
                    // real home screen, scaled to the mock.
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _MockLightPainter(night: night),
                      ),
                    ),
                    Positioned.fill(child: body),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayNightToggle extends StatelessWidget {
  const _DayNightToggle({
    required this.night,
    required this.dayLabel,
    required this.nightLabel,
    required this.onChanged,
  });

  final bool night;
  final String dayLabel;
  final String nightLabel;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget seg(bool isNight, IconData icon, String text) {
      final on = night == isNight;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(isNight),
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            height: 40,
            decoration: BoxDecoration(
              color: on ? _gold : Colors.transparent,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: on ? _navyTop : _goldLight),
                const SizedBox(width: 6),
                Text(
                  text,
                  style: GoogleFonts.manrope(
                    color: on ? _navyTop : _goldLight,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      width: 240,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: _gold.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          seg(false, Icons.wb_sunny_rounded, dayLabel),
          seg(true, Icons.nightlight_round, nightLabel),
        ],
      ),
    );
  }
}

/// Scaled-down copy of the home screen's light shaft (and, at night, a
/// sprinkle of stars) for the 200x400 mock canvas.
class _MockLightPainter extends CustomPainter {
  const _MockLightPainter({required this.night});

  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    const cone = Color(0xFFFFE6A8);
    if (night) {
      final rnd = math.Random(7);
      final star = Paint();
      for (var i = 0; i < 40; i++) {
        star.color = Colors.white.withValues(
          alpha: 0.2 + rnd.nextDouble() * 0.4,
        );
        canvas.drawCircle(
          Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height),
          0.3 + rnd.nextDouble() * 0.8,
          star,
        );
      }
    }
    final cx = size.width / 2;
    final bottomY = size.height * 1.4;
    void beam(
      Offset top,
      Offset bottom,
      double tw,
      double bw,
      double a,
      double blur,
    ) {
      final path = Path()
        ..moveTo(top.dx - tw / 2, top.dy)
        ..lineTo(top.dx + tw / 2, top.dy)
        ..lineTo(bottom.dx + bw / 2, bottom.dy)
        ..lineTo(bottom.dx - bw / 2, bottom.dy)
        ..close();
      final base = night
          ? cone.withValues(alpha: a)
          : Colors.white.withValues(alpha: a * 1.4);
      final paint = Paint()
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur)
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            base,
            base.withValues(alpha: base.a * 0.3),
            Colors.transparent,
          ],
          stops: const [0.0, 0.7, 1.0],
        ).createShader(path.getBounds());
      canvas.drawPath(path, paint);
    }

    beam(Offset(cx, -10), Offset(cx, bottomY), 30, 190, 0.25, 10);
    beam(Offset(cx - 8, -10), Offset(cx - 40, bottomY * 0.8), 10, 30, 0.10, 10);
    beam(
      Offset(cx + 8, -10),
      Offset(cx + 40, bottomY * 0.85),
      12,
      35,
      0.12,
      10,
    );
    beam(
      Offset(cx, -25),
      Offset(cx, size.height * 0.6),
      size.width * 0.4,
      size.width * 0.8,
      0.05,
      30,
    );
  }

  @override
  bool shouldRepaint(covariant _MockLightPainter old) => old.night != night;
}
