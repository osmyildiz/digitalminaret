import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/sink_match.dart';

/// Why a sink step could not run.
enum SinkFailure { unsupported, cameraDenied, micDenied, failed }

class SinkException implements Exception {
  const SinkException(this.failure);
  final SinkFailure failure;
  @override
  String toString() => 'SinkException($failure)';
}

/// One classifier report: how much the sound is like running water (0–1)
/// and the top label (for the setup screen's test only).
class WaterReading {
  const WaterReading(this.water, this.top);
  final double water;
  final String top;
}

/// Camera, photo comparison and water listening for the sink mission
/// (iOS 17+, see `ios/Runner/SinkMission.swift`; Android 7+, see
/// `android/…/SinkMission.kt`), plus the saved reference photos and match
/// limit.
class SinkService {
  SinkService._();
  static final SinkService instance = SinkService._();

  static const _methods = MethodChannel('com.osmyildiz.digitalminaret/sink');
  static const _water =
      EventChannel('com.osmyildiz.digitalminaret/sink_water');
  static const _limitKey = 'prayer_alarm.sink_limit';

  bool? _supported;

  /// How this platform's photo distances are spread.
  SinkScale get scale =>
      !kIsWeb && Platform.isAndroid ? kEmbedderScale : kVisionScale;

  /// iPhone with iOS 17+, or Android 7+, with a camera.
  Future<bool> isSupported() async {
    if (_supported != null) return _supported!;
    if (kIsWeb || !(Platform.isIOS || Platform.isAndroid)) {
      return _supported = false;
    }
    try {
      _supported = await _methods.invokeMethod<bool>('isSupported') ?? false;
    } catch (_) {
      _supported = false;
    }
    return _supported!;
  }

  Future<Directory> _dir() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory('${docs.path}/sink');
  }

  /// Saved reference photo [i] (0-based), whether or not it exists yet.
  Future<File> referenceFile(int i) async =>
      File('${(await _dir()).path}/ref_$i.jpg');

  /// A scratch file for a photo that isn't a reference (yet).
  Future<File> scratchFile(String name) async =>
      File('${(await _dir()).path}/tmp_$name.jpg');

  /// The saved reference photos (empty until the setup is completed).
  Future<List<File>> references() async {
    final files = <File>[];
    for (var i = 0; i < kSinkReferenceCount; i++) {
      final f = await referenceFile(i);
      if (await f.exists()) files.add(f);
    }
    return files.length == kSinkReferenceCount ? files : const [];
  }

  Future<bool> hasReferences() async => (await references()).isNotEmpty;

  /// Open the live camera (no photo library) and save the picture to
  /// [target]. Returns false when the user cancels.
  Future<bool> capture(File target) async {
    try {
      return await _methods.invokeMethod<bool>(
            'capturePhoto',
            {'path': target.path},
          ) ??
          false;
    } on PlatformException catch (e) {
      throw SinkException(switch (e.code) {
        'CAMERA_DENIED' => SinkFailure.cameraDenied,
        'UNSUPPORTED' => SinkFailure.unsupported,
        _ => SinkFailure.failed,
      });
    }
  }

  /// Feature-print distance from [candidate] to each of [references].
  Future<List<double>> distances(File candidate, List<File> references) async {
    try {
      final out = await _methods.invokeListMethod<num>('distances', {
        'candidate': candidate.path,
        'references': [for (final r in references) r.path],
      });
      return [for (final d in out ?? const <num>[]) d.toDouble()];
    } on PlatformException {
      return const [];
    }
  }

  /// Ask for the microphone now (at setup) rather than when the alarm
  /// rings. True when it is allowed.
  Future<bool> requestMicrophone() async {
    try {
      if (Platform.isAndroid) {
        return (await Permission.microphone.request()).isGranted;
      }
      return await _methods.invokeMethod<bool>('requestMicrophone') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Save [photos] as the reference set and store their match limit.
  Future<double> saveReferences(List<File> photos) async {
    assert(photos.length == kSinkReferenceCount);
    final saved = <File>[];
    for (var i = 0; i < photos.length; i++) {
      final target = await referenceFile(i);
      if (photos[i].path != target.path) {
        await photos[i].copy(target.path);
      }
      saved.add(target);
    }
    final pairwise = <double>[];
    for (var i = 0; i < saved.length; i++) {
      pairwise.addAll(await distances(saved[i], saved.sublist(i + 1)));
    }
    final limit = sinkMatchLimit(pairwise, scale);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_limitKey, limit);
    return limit;
  }

  /// The stored match limit (the lower bound if none is stored), kept
  /// inside the current bounds so a limit saved under older bounds can't
  /// stay looser than them.
  Future<double> matchLimit() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getDouble(_limitKey) ?? scale.min;
      return stored.clamp(scale.min, scale.max).toDouble();
    } catch (_) {
      return scale.min;
    }
  }

  /// Microphone water scores while listened to; cancelling the
  /// subscription turns the microphone off.
  Stream<WaterReading> water() async* {
    // iOS asks for the microphone itself; Android needs it asked here.
    if (Platform.isAndroid && !await requestMicrophone()) {
      throw const SinkException(SinkFailure.micDenied);
    }
    yield* _waterEvents();
  }

  Stream<WaterReading> _waterEvents() =>
      _water.receiveBroadcastStream().map((e) {
        final m = Map<String, Object?>.from(e as Map);
        return WaterReading(
          (m['water'] as num?)?.toDouble() ?? 0,
          m['top'] as String? ?? '',
        );
      }).handleError(
        (Object e) {
          debugPrint('[Sink] water stream error: $e');
          throw SinkException(
          e is PlatformException && e.code == 'MIC_DENIED'
              ? SinkFailure.micDenied
              : SinkFailure.failed,
          );
        },
        test: (e) => e is PlatformException,
      );
}
