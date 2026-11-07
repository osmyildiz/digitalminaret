import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EarthGlobe extends StatefulWidget {
  const EarthGlobe({
    super.key,
    required this.size,
    required this.rotation,
    this.glow = 0.0,
  });

  final double size;
  final double rotation; // radyan, y ekseni
  final double glow;     // 0..1, completion swell

  @override
  State<EarthGlobe> createState() => _EarthGlobeState();
}

class _EarthGlobeState extends State<EarthGlobe> {
  ui.FragmentShader? _shader;
  ui.Image? _earth;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final program = await ui.FragmentProgram.fromAsset('shaders/earth.frag');
    ui.Image image;
    try {
      final data = await rootBundle.load('assets/earth_2k.jpg');
      final codec =
          await ui.instantiateImageCodec(data.buffer.asUint8List());
      image = (await codec.getNextFrame()).image;
    } catch (_) {
      // asset henüz eklenmemişse düz koyu küre
      image = await _solidImage(const Color(0xFF0A2A4A));
    }
    if (!mounted) return;
    setState(() {
      _shader = program.fragmentShader();
      _earth = image;
    });
  }

  Future<ui.Image> _solidImage(Color c) {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(
      const Rect.fromLTWH(0, 0, 2, 2),
      Paint()..color = c,
    );
    return recorder.endRecording().toImage(2, 2);
  }

  @override
  Widget build(BuildContext context) {
    if (_shader == null || _earth == null) {
      return SizedBox.square(dimension: widget.size);
    }
    return SizedBox.square(
      dimension: widget.size,
      child: CustomPaint(
        painter: _GlobePainter(
          shader: _shader!,
          earth: _earth!,
          rotation: widget.rotation,
          glow: widget.glow,
        ),
      ),
    );
  }
}

class _GlobePainter extends CustomPainter {
  const _GlobePainter({
    required this.shader,
    required this.earth,
    required this.rotation,
    required this.glow,
  });

  final ui.FragmentShader shader;
  final ui.Image earth;
  final double rotation;
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    // uniform sırası earth.frag ile birebir eşleşmeli
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, rotation)
      ..setFloat(3, glow)
      ..setImageSampler(0, earth);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant _GlobePainter old) =>
      old.rotation != rotation || old.glow != glow;
}
