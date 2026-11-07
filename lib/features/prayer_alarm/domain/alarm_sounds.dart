/// The bundled alarm tones the user can choose from. Each tone ships three
/// ways so it can play in every context with the same id:
///   - Flutter asset  (`assets/audio/<id>.wav`) — the in-app ring screen loop
///   - Android raw     (`res/raw/<id>.wav`)      — the notification channel sound
///   - iOS Library/Sounds (`<id>.wav`)           — the notification sound
///
/// System ringtones aren't usable here: iOS sandboxes them entirely, and a
/// cross-platform picker over them isn't feasible — so we curate our own.
class AlarmSound {
  const AlarmSound({required this.id, required this.label});

  final String id;
  final String label;

  String get assetPath => 'assets/audio/$id.wav';

  /// Android raw resource name (no extension).
  String get androidRaw => id;

  /// iOS sound filename under Library/Sounds.
  String get iosFileName => '$id.wav';
}

const List<AlarmSound> kAlarmSounds = [
  AlarmSound(id: 'alarm_classic', label: 'Klasik'),
  AlarmSound(id: 'alarm_chime', label: 'Çan'),
  AlarmSound(id: 'alarm_pulse', label: 'Nabız'),
  AlarmSound(id: 'alarm_marimba', label: 'Marimba'),
];

const String kDefaultAlarmSoundId = 'alarm_classic';

AlarmSound alarmSoundById(String? id) => kAlarmSounds.firstWhere(
      (s) => s.id == id,
      orElse: () => kAlarmSounds.first,
    );
