import '../dev/store_shot.dart';

abstract class DateTimeProvider {
  DateTime now();
}

class SystemDateTimeProvider implements DateTimeProvider {
  const SystemDateTimeProvider();

  @override
  DateTime now() => appNow();
}

/// Dev-only: SHOT_NOW (see [StoreShot]) starts the app's clock at that
/// moment and lets it run, for store screenshots. Empty (and so plain
/// [DateTime.now]) in every release build.
final DateTime? _shotStart =
    StoreShot.now.isEmpty ? null : DateTime.tryParse(StoreShot.now);
final Stopwatch _shotWatch = Stopwatch()..start();

/// The app's "now": [DateTime.now], unless a screenshot build moved it.
DateTime appNow() {
  final start = _shotStart;
  return start == null ? DateTime.now() : start.add(_shotWatch.elapsed);
}
