import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass_v2/flutter_compass_v2.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/utils/locale_string.dart';
import '../../core/utils/qibla_bearing.dart';
import '../../l10n/app_localizations.dart';
import '../providers/location_provider.dart';
import '../screens/qibla_screen.dart';

/// Home-screen qibla badge.
///
/// Passive by design: the bearing comes from the saved location and only
/// the compass sensor is live. It never opens a location stream or asks
/// for permission, because on Android a Fused location request raises
/// the Google "Location Accuracy" dialog on every app start when that
/// setting is off. The full [QiblaScreen] (one tap away) is where the
/// user explicitly asks for a live fix.
class MiniQiblaCompass extends StatefulWidget {
  const MiniQiblaCompass({super.key});

  @override
  State<MiniQiblaCompass> createState() => _MiniQiblaCompassState();
}

class _MiniQiblaCompassState extends State<MiniQiblaCompass> {
  bool _sensorSupported = true;

  @override
  void initState() {
    super.initState();
    _checkSensor();
  }

  Future<void> _checkSensor() async {
    if (!_isSupportedMobilePlatform()) {
      return;
    }
    bool supported;
    try {
      supported = await FlutterQiblah.androidDeviceSensorSupport() ?? true;
    } on MissingPluginException {
      supported = false;
    } on PlatformException {
      supported = false;
    }
    if (!mounted) {
      return;
    }
    setState(() => _sensorSupported = supported);
  }

  bool _isSupportedMobilePlatform() {
    if (kIsWeb) {
      return false;
    }
    return Platform.isAndroid || Platform.isIOS;
  }

  void _openQiblaScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const QiblaScreen()),
    );
  }

  Widget _offBadge() {
    return GestureDetector(
      onTap: _openQiblaScreen,
      child: _badge(const Icon(Icons.explore_off, color: Colors.grey)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context)!.qibla;

    if (!_isSupportedMobilePlatform()) {
      return _withLabel(context, label, _offBadge());
    }

    final location = context.watch<LocationProvider>().location;
    final compass = FlutterCompass.events;
    if (!_sensorSupported || location == null || compass == null) {
      return _withLabel(context, label, _offBadge());
    }

    final bearing = qiblaBearingFromNorth(
      location.latitude,
      location.longitude,
    );

    return _withLabel(
      context,
      label,
      StreamBuilder<CompassEvent>(
        stream: compass,
        builder: (context, snapshot) {
          final heading = snapshot.data?.heading;
          if (snapshot.hasError) {
            return GestureDetector(
              onTap: _openQiblaScreen,
              child: _badge(
                const Icon(Icons.error_outline, color: Colors.redAccent),
              ),
            );
          }
          if (heading == null) {
            return GestureDetector(
              onTap: _openQiblaScreen,
              child: _badge(const Icon(Icons.explore, color: Colors.white54)),
            );
          }

          // Same convention flutter_qiblah used: rotate the arrow by
          // (bearing - heading) so it points at the Kaaba.
          final angle = (bearing - heading) * (math.pi / 180);
          return GestureDetector(
            onTap: _openQiblaScreen,
            child: Transform.rotate(
              angle: angle,
              child: _badge(
                const Icon(
                  Icons.navigation,
                  color: Colors.greenAccent,
                  size: 24,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Wraps the compass badge with a "QIBLA" caption so first-time users
  /// can tell what the icon is and that it's tappable. The label rotates
  /// with the Transform parent in the streaming branch — to avoid that
  /// we pass the *outer* GestureDetector child (not the inner badge) so
  /// the label stays upright.
  Widget _withLabel(BuildContext context, String label, Widget child) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        const SizedBox(height: 2),
        Text(
          label.toLocaleUpperCase(context),
          style: GoogleFonts.cinzel(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: Colors.white.withValues(alpha: 0.78),
          ),
        ),
      ],
    );
  }

  Widget _badge(Widget child) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.black.withValues(alpha: 0.32),
        border: Border.all(
          color: const Color(0xFFFFE6A8).withValues(alpha: 0.55),
          width: 1.2,
        ),
      ),
      child: Center(child: child),
    );
  }
}
