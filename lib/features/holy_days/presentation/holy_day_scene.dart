import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Colours for one holy-day scene, taken from the Home phase palettes
/// (night / dusk / day) so the greeting looks like the rest of the app.
class HolyDayPalette {
  const HolyDayPalette({
    required this.background,
    required this.accent,
    required this.cone,
    required this.coneIntensity,
    required this.particle,
    required this.particleOpacity,
    this.isDay = false,
  });

  final List<Color> background;
  final Color accent;
  final Color cone;
  final double coneIntensity;
  final Color particle;
  final double particleOpacity;

  /// Day: drifting dust and the circle lattice instead of rising stars.
  final bool isDay;

  /// Home's night phase.
  static const night = HolyDayPalette(
    background: [Color(0xFF02030A), Color(0xFF071330), Color(0xFF02030A)],
    accent: Color(0xFFFFD98F),
    cone: Color(0xFFFFE6A8),
    coneIntensity: 1.0,
    particle: Color(0xFFFFFFFF),
    particleOpacity: 0.58,
  );

  /// Home's Maghrib dusk phase.
  static const dusk = HolyDayPalette(
    background: [Color(0xFF2B1028), Color(0xFF3D1E4A), Color(0xFF13213F)],
    accent: Color(0xFFFFC88B),
    cone: Color(0xFFFFBD72),
    coneIntensity: 0.95,
    particle: Color(0xFFFFE3BE),
    particleOpacity: 0.5,
  );

  /// Home's day phase (Eid mornings).
  static const day = HolyDayPalette(
    background: [Color(0xFFB9883D), Color(0xFFD1A75F), Color(0xFFE5BF7A)],
    accent: Color(0xFF14233D),
    cone: Color(0xFFFFF8E8),
    coneIntensity: 1.08,
    particle: Color(0xFFFFE6A0),
    particleOpacity: 0.24,
    isDay: true,
  );
}

/// The holy-day scene. The night's particles start scattered over the
/// screen, then drift together and settle into [emblem] (one of the app's
/// icon glyphs, sampled into points), as if the light of the night gathers
/// into the day's sign. When it is complete a wave of light runs outward and
/// the beam from the top settles over it. [intro] runs 0→1 once; the light
/// keeps twinkling afterwards.
class HolyDayScene extends StatefulWidget {
  const HolyDayScene({
    super.key,
    required this.intro,
    required this.palette,
    required this.emblem,
    required this.emblemCenter,
    this.emblemSize = 150,
  });

  final Animation<double> intro;
  final HolyDayPalette palette;
  final IconData emblem;

  /// Centre of the emblem as a fraction of the scene size.
  final Offset emblemCenter;
  final double emblemSize;

  @override
  State<HolyDayScene> createState() => _HolyDaySceneState();
}

class _HolyDaySceneState extends State<HolyDayScene>
    with SingleTickerProviderStateMixin {
  final _time = ValueNotifier<double>(0);
  final _targets = ValueNotifier<List<Offset>?>(null);
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((d) => _time.value = d.inMicroseconds / 1e6)
      ..start();
    _sample();
  }

  @override
  void didUpdateWidget(HolyDayScene old) {
    super.didUpdateWidget(old);
    if (old.emblem != widget.emblem || old.emblemSize != widget.emblemSize) {
      _sample();
    }
  }

  /// Renders the glyph off-screen and keeps a grid of points inside it,
  /// relative to the emblem centre.
  Future<void> _sample() async {
    final icon = widget.emblem;
    final side = widget.emblemSize;
    final px = side.ceil();
    final tp = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: side,
          height: 1,
          color: const Color(0xFFFFFFFF),
        ),
      ),
    )..layout();
    final rec = ui.PictureRecorder();
    tp.paint(
      Canvas(rec),
      Offset((side - tp.width) / 2, (side - tp.height) / 2),
    );
    tp.dispose();
    final image = await rec.endRecording().toImage(px, px);
    final data = await image.toByteData();
    image.dispose();
    if (data == null || !mounted) return;
    const step = 4;
    final pts = <Offset>[];
    final jitter = math.Random(7);
    for (var y = 0; y < px; y += step) {
      for (var x = (y ~/ step).isEven ? 0 : step ~/ 2; x < px; x += step) {
        if (data.getUint8((y * px + x) * 4 + 3) > 140) {
          pts.add(
            Offset(
              x - side / 2 + (jitter.nextDouble() - 0.5),
              y - side / 2 + (jitter.nextDouble() - 0.5),
            ),
          );
        }
      }
    }
    _targets.value = pts;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    _targets.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ScenePainter(
          intro: widget.intro,
          time: _time,
          targets: _targets,
          palette: widget.palette,
          emblemCenter: widget.emblemCenter,
        ),
      ),
    );
  }
}

/// 0→1 over [a, b] of [t], eased.
double span(double t, double a, double b) {
  if (t <= a) return 0;
  if (t >= b) return 1;
  return Curves.easeInOut.transform((t - a) / (b - a));
}

class _ScenePainter extends CustomPainter {
  _ScenePainter({
    required this.intro,
    required this.time,
    required this.targets,
    required this.palette,
    required this.emblemCenter,
  }) : super(repaint: Listenable.merge([intro, time, targets]));

  final Animation<double> intro;
  final ValueNotifier<double> time;
  final ValueNotifier<List<Offset>?> targets;
  final HolyDayPalette palette;
  final Offset emblemCenter;

  @override
  void paint(Canvas canvas, Size size) {
    final t = intro.value;
    final now = time.value;
    final h = size.height;

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, h),
          palette.background,
          const [0.0, 0.5, 1.0],
        ),
    );

    if (palette.isDay) _lattice(canvas, size, span(t, 0.0, 0.3));
    _particles(canvas, size, now, span(t, 0.0, 0.15));
    _cone(canvas, size, span(t, 0.5, 0.75));
    _gather(canvas, size, t, now);
  }

  /// The light that gathers into the emblem.
  void _gather(Canvas canvas, Size size, double t, double now) {
    final pts = targets.value;
    if (pts == null || pts.isEmpty) return;
    final c = Offset(
      size.width * emblemCenter.dx,
      size.height * emblemCenter.dy,
    );
    final light = palette.isDay ? const Color(0xFFFFF8E8) : palette.accent;
    // By day the sign is set in Home's navy ink so it reads on gold.
    final core = palette.isDay
        ? const Color(0xFF14233D)
        : Color.lerp(light, Colors.white, 0.55)!;

    // Soft halo once most of the light has arrived.
    final halo = span(t, 0.42, 0.62);
    if (halo > 0) {
      final pulse = 0.88 + 0.12 * math.sin(now * 1.3);
      canvas.drawCircle(
        c,
        95,
        Paint()
          ..color = light.withValues(
            alpha: (palette.isDay ? 0.55 : 0.22) * halo * pulse,
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60),
      );
    }

    // One wave of light outward when the sign is complete.
    final wave = span(t, 0.56, 0.86);
    if (wave > 0 && wave < 1) {
      for (var i = 0; i < 2; i++) {
        final w = (wave - i * 0.18).clamp(0.0, 1.0);
        if (w == 0) continue;
        canvas.drawCircle(
          c,
          60 + w * size.width * 0.75,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2 * (1 - w) + 0.3
            ..color = light.withValues(alpha: 0.5 * (1 - w)),
        );
      }
    }

    final rnd = math.Random(11);
    final dot = Paint();
    final glow = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    for (var i = 0; i < pts.length; i++) {
      // Each mote starts as a scattered star, waits, then travels on a
      // gentle curve to its place in the sign.
      final start = Offset(
        rnd.nextDouble() * size.width,
        rnd.nextDouble() * size.height,
      );
      final delay = rnd.nextDouble() * 0.16;
      final bend = (rnd.nextDouble() - 0.5) * 220;
      final r = 0.7 + rnd.nextDouble() * 0.9;
      final phase = rnd.nextDouble() * 6.28;
      final appear = span(t, delay * 0.6, delay * 0.6 + 0.1);
      if (appear == 0) continue;
      final raw = ((t - 0.14 - delay) / 0.3).clamp(0.0, 1.0);
      final k = Curves.easeInOutCubic.transform(raw);
      final end = c + pts[i];
      final d = end - start;
      final mid =
          Offset.lerp(start, end, 0.5)! +
          Offset(-d.dy, d.dx) / (d.distance + 1) * bend;
      // Quadratic Bézier start → mid → end.
      final p =
          start * ((1 - k) * (1 - k)) + mid * (2 * (1 - k) * k) + end * (k * k);
      final twinkle = 0.65 + 0.35 * math.sin(now * 2.2 + phase);
      final alpha = appear * (0.35 + 0.65 * k) * twinkle;
      final radius = r * (1.0 + 0.5 * (1 - k));
      glow.color = light.withValues(alpha: 0.35 * alpha);
      canvas.drawCircle(p, radius * 2.6, glow);
      dot.color = Color.lerp(
        palette.particle,
        core,
        k,
      )!.withValues(alpha: alpha.clamp(0.0, 1.0));
      canvas.drawCircle(p, radius, dot);
    }
  }

  void _particles(Canvas canvas, Size size, double now, double k) {
    if (k <= 0) return;
    final random = math.Random(42);
    final paint = Paint();
    final count = palette.isDay ? 40 : 55;
    for (var i = 0; i < count; i++) {
      final x = random.nextDouble() * size.width;
      final seed = random.nextDouble();
      final speed = palette.isDay
          ? 0.002 + random.nextDouble() * 0.005
          : 0.004 + random.nextDouble() * 0.01;
      final radius = 0.4 + random.nextDouble() * 1.5;
      final base = 0.12 + random.nextDouble() * palette.particleOpacity;
      final twinkle =
          0.6 + 0.4 * math.sin(now * (0.8 + random.nextDouble()) + i);
      var y = palette.isDay
          ? (seed + now * speed) % 1.0
          : (seed - now * speed) % 1.0;
      if (y < 0) y += 1;
      final dx = palette.isDay ? math.sin(now * 0.6 + i) * 8 : 0.0;
      paint.color = palette.particle.withValues(alpha: base * twinkle * k);
      canvas.drawCircle(Offset(x + dx, y * size.height), radius, paint);
    }
  }

  /// Home's daytime circle lattice.
  void _lattice(Canvas canvas, Size size, double k) {
    if (k <= 0) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const gap = 72.0;
    const r = 22.0;
    for (double y = -gap; y < size.height + gap; y += gap) {
      for (double x = -gap; x < size.width + gap; x += gap) {
        paint.color = const Color(0xFFF7E18D).withValues(alpha: 0.18 * k);
        canvas.drawCircle(Offset(x, y), r, paint);
        paint.color = const Color(0xFFF7E18D).withValues(alpha: 0.08 * k);
        canvas.drawCircle(Offset(x, y), r * 2, paint);
      }
    }
  }

  /// Home's light beam from the top centre.
  void _cone(Canvas canvas, Size size, double k) {
    if (k <= 0) return;
    final cx = size.width / 2;
    final bottom = size.height * 0.95;
    final i = palette.coneIntensity * k;
    void beam(
      double topX,
      double topW,
      double botX,
      double botW,
      double y1,
      double a,
      double blur,
    ) {
      final path = Path()
        ..moveTo(topX - topW / 2, -20)
        ..lineTo(topX + topW / 2, -20)
        ..lineTo(botX + botW / 2, y1)
        ..lineTo(botX - botW / 2, y1)
        ..close();
      final c = palette.cone.withValues(alpha: a * i);
      canvas.drawPath(
        path,
        Paint()
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur)
          ..shader = ui.Gradient.linear(
            const Offset(0, -20),
            Offset(0, y1),
            [c, c.withValues(alpha: c.a * 0.25), Colors.transparent],
            const [0.0, 0.7, 1.0],
          ),
      );
    }

    beam(cx, 60, cx, 360, bottom, 0.25, 20);
    beam(cx - 15, 20, cx - 80, 60, bottom * 0.8, 0.10, 20);
    beam(cx + 15, 25, cx + 80, 70, bottom * 0.85, 0.12, 20);
    beam(
      cx,
      size.width * 0.4,
      cx,
      size.width * 0.8,
      size.height * 0.6,
      0.05,
      60,
    );
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) =>
      old.palette != palette || old.emblemCenter != emblemCenter;
}
