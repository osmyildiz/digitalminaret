import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass_v2/flutter_compass_v2.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/utils/locale_string.dart';
import '../../core/utils/qibla_bearing.dart';
import '../../l10n/app_localizations.dart';
import '../providers/location_provider.dart';
import '../screens/qibla_screen.dart';

/// Home-screen qibla badge.
///
/// On Android it is passive: the bearing comes from the saved location
/// and only the compass sensor is live. It never opens a location stream
/// or asks for permission, because there a Fused location request raises
/// the Google "Location Accuracy" dialog on every app start when that
/// setting is off.
///
/// On iOS that dialog doesn't exist, and the compass plugin reports
/// CLHeading.trueHeading, which stays -1 (a frozen arrow) unless the app
/// has a current location fix. So with location already allowed, iOS
/// keeps the live [FlutterQiblah.qiblahStream] it used before; it never
/// asks for permission here. The full [QiblaScreen] (one tap away) is
/// where the user explicitly asks for a live fix.
class MiniQiblaCompass extends StatefulWidget {
  const MiniQiblaCompass({super.key});

  @override
  State<MiniQiblaCompass> createState() => _MiniQiblaCompassState();
}

class _MiniQiblaCompassState extends State<MiniQiblaCompass> {
  bool _sensorSupported = true;

  /// iOS only: location is allowed, so the live qiblah stream can run.
  bool _iosLive = false;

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
    var iosLive = false;
    try {
      supported = await FlutterQiblah.androidDeviceSensorSupport() ?? true;
      if (Platform.isIOS) {
        // checkPermission never prompts.
        final status = await Geolocator.checkPermission();
        iosLive =
            status == LocationPermission.whileInUse ||
            status == LocationPermission.always;
      }
    } on MissingPluginException {
      supported = false;
    } on PlatformException {
      supported = false;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _sensorSupported = supported;
      _iosLive = iosLive;
    });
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

    if (_sensorSupported && _iosLive) {
      return _withLabel(context, label, _liveIosBadge());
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
          // iOS reports -1 when it has no true heading; a fixed arrow
          // would point somewhere wrong, so show the waiting icon.
          if (heading == null || heading < 0) {
            return _waitingBadge();
          }

          // Same convention flutter_qiblah used: rotate the arrow by
          // (bearing - heading) so it points at the Kaaba.
          return _arrow((bearing - heading) * (math.pi / 180));
        },
      ),
    );
  }

  /// iOS with location allowed: the live stream the badge always used
  /// there (one position fix keeps trueHeading valid).
  Widget _liveIosBadge() {
    return StreamBuilder<QiblahDirection>(
      stream: FlutterQiblah.qiblahStream,
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (snapshot.hasError) {
          return _offBadge();
        }
        if (data == null || data.direction < 0) {
          return _waitingBadge();
        }
        return _arrow(-data.qiblah * (math.pi / 180));
      },
    );
  }

  Widget _waitingBadge() {
    return GestureDetector(
      onTap: _openQiblaScreen,
      child: _badge(const Icon(Icons.explore, color: Colors.white54)),
    );
  }

  Widget _arrow(double angle) {
    return GestureDetector(
      onTap: _openQiblaScreen,
      child: Transform.rotate(
        angle: angle,
        child: _badge(
          const Icon(Icons.navigation, color: Colors.greenAccent, size: 24),
        ),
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
